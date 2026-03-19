from __future__ import annotations

import asyncio
from datetime import UTC, datetime
from urllib.parse import urlparse

import httpx

from app.core.config import get_settings
from app.models.schemas import ScanResponse
from app.services.cache import url_cache
from app.services.groq_service import explain_scan
from app.services.risk_engine import classify_risk, score_url


def _normalize_url(raw_url: str) -> str:
    url = raw_url.strip()
    if not url.startswith(("http://", "https://")):
        url = f"https://{url}"
    parsed = urlparse(url)
    if not parsed.netloc:
        raise ValueError("Please enter a valid URL.")
    return url


def _url_heuristics(url: str) -> int:
    parsed = urlparse(url)
    host = parsed.netloc.lower()
    path = parsed.path.lower()
    score = 0

    if len(url) > 75:
        score += 12
    if host.count(".") >= 3:
        score += 12
    if host.startswith("xn--"):
        score += 25
    if parsed.scheme != "https":
        score += 10
    keywords = ["login", "verify", "wallet", "gift", "update", "secure", "bank", "signin", "reset"]
    score += sum(6 for word in keywords if word in host or word in path)
    return min(90, score)


async def _virustotal_scan(url: str) -> dict[str, int] | None:
    settings = get_settings()
    if not settings.vt_api_key:
        return None
    headers = {"x-apikey": settings.vt_api_key}
    try:
        async with httpx.AsyncClient(timeout=25) as client:
            submit = await client.post(
                "https://www.virustotal.com/api/v3/urls",
                headers=headers,
                data={"url": url},
            )
            submit.raise_for_status()
            analysis_id = submit.json()["data"]["id"]
            report = await client.get(
                f"https://www.virustotal.com/api/v3/analyses/{analysis_id}",
                headers=headers,
            )
            report.raise_for_status()
            stats = report.json()["data"]["attributes"]["stats"]
            return {key: int(value) for key, value in stats.items()}
    except (httpx.HTTPError, KeyError, ValueError, TypeError):
        return None


async def _safe_browsing_scan(url: str) -> bool:
    settings = get_settings()
    if not settings.google_safe_api_key:
        return False
    payload = {
        "client": {"clientId": "safenet-ai", "clientVersion": "1.0.0"},
        "threatInfo": {
            "threatTypes": [
                "MALWARE",
                "SOCIAL_ENGINEERING",
                "UNWANTED_SOFTWARE",
                "POTENTIALLY_HARMFUL_APPLICATION",
            ],
            "platformTypes": ["ANY_PLATFORM"],
            "threatEntryTypes": ["URL"],
            "threatEntries": [{"url": url}],
        },
    }
    api_url = (
        "https://safebrowsing.googleapis.com/v4/threatMatches:find"
        f"?key={settings.google_safe_api_key}"
    )
    try:
        async with httpx.AsyncClient(timeout=20) as client:
            response = await client.post(api_url, json=payload)
            response.raise_for_status()
            data = response.json()
            return bool(data.get("matches"))
    except (httpx.HTTPError, ValueError, TypeError):
        return False


async def scan_url(raw_url: str) -> ScanResponse:
    url = _normalize_url(raw_url)
    cached = url_cache.get(url)
    if cached:
        return cached

    heuristic_score = _url_heuristics(url)
    vt_stats, gsb_match = await _gather_signals(url)
    score, sources, metadata = score_url(vt_stats, gsb_match, heuristic_score)
    risk_level = classify_risk(score)
    summary = (
        f"Risk level is {risk_level} with score {score}/100. "
        f"VirusTotal stats: {vt_stats or {'status': 'unavailable'}}. "
        f"Google Safe Browsing matched: {gsb_match}. "
        f"Heuristic score: {heuristic_score}."
    )
    explanation = await explain_scan("link", summary)
    response = ScanResponse(
        scan_type="link",
        input_value=url,
        risk_level=risk_level,
        score=score,
        explanation=explanation,
        created_at=datetime.now(UTC),
        sources=sources,
        metadata=metadata,
    )
    url_cache.set(url, response)
    return response


async def _gather_signals(url: str) -> tuple[dict[str, int] | None, bool]:
    vt_result, gsb_result = await asyncio.gather(
        _virustotal_scan(url),
        _safe_browsing_scan(url),
    )
    return vt_result, gsb_result
