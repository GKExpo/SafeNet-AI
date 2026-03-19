from functools import lru_cache
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


BASE_DIR = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    app_env: str = "development"
    hf_api_key: str = ""
    hf_model_id: str = "ealvaradob/bert-finetuned-phishing"
    vt_api_key: str = ""
    google_safe_api_key: str = ""
    groq_api_key: str = ""
    groq_model: str = "llama-3.1-8b-instant"
    cache_ttl_seconds: int = 600
    history_limit: int = 100
    history_file: Path = BASE_DIR / "data" / "scan_history.json"

    model_config = SettingsConfigDict(
        env_file=BASE_DIR / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    return Settings()
