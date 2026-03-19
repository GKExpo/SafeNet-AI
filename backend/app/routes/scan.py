from fastapi import APIRouter, HTTPException

from app.models.schemas import FeedbackRequest, ScanRequest, ScanResponse
from app.services.history_store import history_store
from app.services.message_scan import scan_message
from app.services.url_scan import scan_url


router = APIRouter(tags=["scan"])


@router.post("/scan/url", response_model=ScanResponse)
async def scan_link(payload: ScanRequest) -> ScanResponse:
    try:
        response = await scan_url(payload.value)
        history_store.add(response)
        return response
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/scan/message", response_model=ScanResponse)
async def scan_text(payload: ScanRequest) -> ScanResponse:
    try:
        response = await scan_message(payload.value)
        history_store.add(response)
        return response
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/feedback")
async def capture_feedback(payload: FeedbackRequest) -> dict[str, str]:
    history_store.attach_feedback(payload.item_id, payload.verdict)
    return {"status": "saved"}

