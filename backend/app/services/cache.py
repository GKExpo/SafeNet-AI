from __future__ import annotations

import time
from dataclasses import dataclass
from typing import Any

from app.core.config import get_settings


@dataclass
class CacheEntry:
    expires_at: float
    value: Any


class TTLCache:
    def __init__(self) -> None:
        self._store: dict[str, CacheEntry] = {}
        self._ttl = get_settings().cache_ttl_seconds

    def get(self, key: str) -> Any | None:
        entry = self._store.get(key)
        if not entry:
            return None
        if time.time() > entry.expires_at:
            self._store.pop(key, None)
            return None
        return entry.value

    def set(self, key: str, value: Any) -> None:
        self._store[key] = CacheEntry(
            expires_at=time.time() + self._ttl,
            value=value,
        )


url_cache = TTLCache()

