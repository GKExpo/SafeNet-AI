from fastapi import APIRouter

from app.models.schemas import ChatRequest, ChatResponse
from app.services.groq_service import generate_chat_reply


router = APIRouter(tags=["chat"])


@router.post("/chat", response_model=ChatResponse)
async def chat(payload: ChatRequest) -> ChatResponse:
    reply = await generate_chat_reply(payload.message, payload.context)
    return ChatResponse(
        reply=reply,
        suggestions=[
            "How do I spot a fake login page?",
            "Check if this message sounds like a scam.",
            "What should I do after clicking a suspicious link?",
        ],
    )

