from __future__ import annotations

from datetime import UTC, datetime

import httpx

from app.core.config import get_settings
from app.models.schemas import ScanResponse
from app.services.groq_service import explain_scan
from app.services.risk_engine import classify_risk, score_message


def _message_heuristics(text: str) -> tuple[int, list[str]]:
    lower = text.lower()
    flags: list[str] = []
    score = 0
    keywords = [
        "urgent",
        "verify",
        "bank",
        "otp",
        "password",
        "gift",
        "prize",
        "suspended",
        "click here",
        "limited time",
        "confirm now",
        "login",
        "crypto",
    ]
    for keyword in keywords:
        if keyword in lower:
            score += 8
            flags.append(keyword)
    if "http://" in lower or "https://" in lower:
        score += 10
        flags.append("embedded_link")
    if "!" in text and text.count("!") >= 2:
        score += 6
        flags.append("aggressive_punctuation")
    if any(char.isdigit() for char in text) and "otp" in lower:
        score += 8
    return min(95, score), flags


async def _hf_classify(text: str) -> tuple[str, float]:
    settings = get_settings()
    if not settings.hf_api_key:
        return "unknown", 0.0

    headers = {"Authorization": f"Bearer {settings.hf_api_key}"}
    payload = {"inputs": text}
    url = f"https://api-inference.huggingface.co/models/{settings.hf_model_id}"
    try:
        async with httpx.AsyncClient(timeout=25) as client:
            response = await client.post(url, headers=headers, json=payload)
            response.raise_for_status()
            data = response.json()
            if isinstance(data, list) and data and isinstance(data[0], list):
                best = max(data[0], key=lambda item: item.get("score", 0))
            elif isinstance(data, list) and data:
                best = max(data, key=lambda item: item.get("score", 0))
            else:
                return "unknown", 0.0
            return str(best.get("label", "unknown")), float(best.get("score", 0.0))
    except (httpx.HTTPError, ValueError, TypeError):
        return "unknown", 0.0


async def scan_message(text: str) -> ScanResponse:
    cleaned = text.strip()
    if len(cleaned) < 3:
        raise ValueError("Please enter a longer message to scan.")

    model_label, confidence = await _hf_classify(cleaned)
    heuristic_score, flags = _message_heuristics(cleaned)
    score, sources, metadata = score_message(model_label, confidence, heuristic_score, flags)
    risk_level = classify_risk(score)
    summary = (
        f"Risk level is {risk_level} with score {score}/100. "
        f"Model label: {model_label} ({round(confidence * 100)}% confidence). "
        f"Flags: {', '.join(flags) if flags else 'no strong scam cues'}."
    )
    explanation = await explain_scan("message", summary)
    return ScanResponse(
        scan_type="message",
        input_value=cleaned,
        risk_level=risk_level,
        score=score,
        explanation=explanation,
        created_at=datetime.now(UTC),
        classification=model_label,
        confidence=confidence,
        sources=sources,
        metadata=metadata,
    )

