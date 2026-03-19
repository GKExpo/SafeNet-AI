from __future__ import annotations

import json
import threading
import uuid
from dataclasses import asdict, dataclass
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any

from app.core.config import get_settings
from app.models.schemas import DashboardResponse, HistoryItem, ScanResponse


@dataclass
class HistoryRecord:
    id: str
    scan_type: str
    input_value: str
    risk_level: str
    score: int
    explanation: str
    created_at: str
    classification: str | None = None
    confidence: float | None = None
    feedback: str | None = None


class HistoryStore:
    def __init__(self) -> None:
        settings = get_settings()
        self.path: Path = settings.history_file
        self.limit = settings.history_limit
        self.lock = threading.Lock()
        self.path.parent.mkdir(parents=True, exist_ok=True)
        if not self.path.exists():
            self.path.write_text("[]", encoding="utf-8")

    def _read(self) -> list[dict[str, Any]]:
        try:
            return json.loads(self.path.read_text(encoding="utf-8"))
        except (json.JSONDecodeError, FileNotFoundError):
            return []

    def _write(self, items: list[dict[str, Any]]) -> None:
        self.path.write_text(json.dumps(items, indent=2), encoding="utf-8")

    def add(self, response: ScanResponse) -> None:
        record = HistoryRecord(
            id=str(uuid.uuid4()),
            scan_type=response.scan_type,
            input_value=response.input_value,
            risk_level=response.risk_level,
            score=response.score,
            explanation=response.explanation,
            created_at=response.created_at.isoformat(),
            classification=response.classification,
            confidence=response.confidence,
        )
        with self.lock:
            items = self._read()
            items.insert(0, asdict(record))
            self._write(items[: self.limit])

    def attach_feedback(self, item_id: str, verdict: str) -> None:
        with self.lock:
            items = self._read()
            for item in items:
                if item.get("id") == item_id:
                    item["feedback"] = verdict
                    break
            self._write(items)

    def history(self) -> list[HistoryItem]:
        items = self._read()
        return [
            HistoryItem(
                id=item["id"],
                scan_type=item["scan_type"],
                input_value=item["input_value"],
                risk_level=item["risk_level"],
                score=int(item["score"]),
                explanation=item["explanation"],
                created_at=datetime.fromisoformat(item["created_at"]),
                classification=item.get("classification"),
                confidence=item.get("confidence"),
            )
            for item in items
        ]

    def dashboard(self) -> DashboardResponse:
        items = self.history()
        now = datetime.now(UTC).date()
        today_items = [item for item in items if item.created_at.date() == now]
        threats = [item for item in items if item.risk_level != "safe"]
        safety_base = 100
        if items:
            safety_base = max(10, round(sum(100 - item.score for item in items[:20]) / min(len(items[:20]), 20)))
        streak = self._calculate_streak(items)
        return DashboardResponse(
            daily_scans=len(today_items),
            threats_detected=len(threats),
            safety_score=safety_base,
            streak=streak,
            recent_scans=items[:5],
        )

    def _calculate_streak(self, items: list[HistoryItem]) -> int:
        if not items:
            return 0
        scan_days = sorted({item.created_at.date() for item in items}, reverse=True)
        streak = 0
        current = datetime.now(UTC).date()
        for day in scan_days:
            if day == current:
                streak += 1
                current = current - timedelta(days=1)
                continue
            break
        return streak


history_store = HistoryStore()
