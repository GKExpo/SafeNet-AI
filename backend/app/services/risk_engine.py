from __future__ import annotations

from typing import Any

from app.models.schemas import RiskSignal


def classify_risk(score: int) -> str:
    if score >= 70:
        return "dangerous"
    if score >= 35:
        return "suspicious"
    return "safe"


def score_url(
    vt_stats: dict[str, Any] | None,
    safe_browsing_match: bool,
    custom_score: int,
) -> tuple[int, list[RiskSignal], dict[str, Any]]:
    vt_stats = vt_stats or {}
    malicious = int(vt_stats.get("malicious", 0))
    suspicious = int(vt_stats.get("suspicious", 0))
    harmless = int(vt_stats.get("harmless", 0))
    undetected = int(vt_stats.get("undetected", 0))

    vt_score = min(75, malicious * 25 + suspicious * 12)
    gsb_score = 65 if safe_browsing_match else 0
    final_score = max(vt_score, gsb_score, custom_score)
    if malicious == 0 and suspicious == 0 and safe_browsing_match:
        final_score = max(final_score, 70)
    if harmless > 5 and final_score < 25:
        final_score = max(5, final_score - 5)

    sources = [
        RiskSignal(
            source="VirusTotal",
            score=float(vt_score),
            verdict="detected" if vt_score else "clear",
            details=vt_stats,
        ),
        RiskSignal(
            source="Google Safe Browsing",
            score=float(gsb_score),
            verdict="matched" if safe_browsing_match else "clear",
            details={"match": safe_browsing_match},
        ),
        RiskSignal(
            source="SafeNet Heuristics",
            score=float(custom_score),
            verdict="flagged" if custom_score >= 35 else "low-risk",
            details={},
        ),
    ]
    metadata = {
        "malicious_votes": malicious,
        "suspicious_votes": suspicious,
        "harmless_votes": harmless,
        "undetected_votes": undetected,
    }
    return min(100, final_score), sources, metadata


def score_message(
    model_label: str,
    confidence: float,
    custom_score: int,
    custom_flags: list[str],
) -> tuple[int, list[RiskSignal], dict[str, Any]]:
    normalized = model_label.lower()
    model_score = 0
    if any(flag in normalized for flag in ["phish", "scam", "spam", "fraud"]):
        model_score = min(85, round(confidence * 100))
    elif "safe" in normalized or "ham" in normalized:
        model_score = max(0, round((1 - confidence) * 25))
    final_score = max(model_score, custom_score)
    sources = [
        RiskSignal(
            source="HuggingFace",
            score=float(model_score),
            verdict=model_label,
            details={"confidence": confidence},
        ),
        RiskSignal(
            source="SafeNet Heuristics",
            score=float(custom_score),
            verdict="flagged" if custom_score >= 35 else "low-risk",
            details={"flags": custom_flags},
        ),
    ]
    metadata = {"flags": custom_flags}
    return min(100, final_score), sources, metadata

