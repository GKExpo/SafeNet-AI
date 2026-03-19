from datetime import datetime
from typing import Any

from pydantic import BaseModel, Field


class ScanRequest(BaseModel):
    value: str = Field(..., min_length=3, max_length=5000)


class RiskSignal(BaseModel):
    source: str
    score: float
    verdict: str
    details: dict[str, Any] = Field(default_factory=dict)


class ScanResponse(BaseModel):
    scan_type: str
    input_value: str
    risk_level: str
    score: int
    explanation: str
    created_at: datetime
    classification: str | None = None
    confidence: float | None = None
    sources: list[RiskSignal] = Field(default_factory=list)
    metadata: dict[str, Any] = Field(default_factory=dict)


class HistoryItem(BaseModel):
    id: str
    scan_type: str
    input_value: str
    risk_level: str
    score: int
    explanation: str
    created_at: datetime
    classification: str | None = None
    confidence: float | None = None


class FeedbackRequest(BaseModel):
    item_id: str
    verdict: str = Field(pattern="^(correct|wrong)$")


class ChatRequest(BaseModel):
    message: str = Field(..., min_length=2, max_length=4000)
    context: str | None = None


class ChatResponse(BaseModel):
    reply: str
    suggestions: list[str] = Field(default_factory=list)


class DashboardResponse(BaseModel):
    daily_scans: int
    threats_detected: int
    safety_score: int
    streak: int
    recent_scans: list[HistoryItem] = Field(default_factory=list)

