from fastapi import APIRouter

from app.models.schemas import DashboardResponse, HistoryItem
from app.services.history_store import history_store


router = APIRouter(tags=["dashboard"])


@router.get("/dashboard", response_model=DashboardResponse)
async def dashboard() -> DashboardResponse:
    return history_store.dashboard()


@router.get("/history", response_model=list[HistoryItem])
async def history() -> list[HistoryItem]:
    return history_store.history()

