from fastapi import APIRouter, Request

from app.core.rate_limit import check_rate_limit
from app.schemas.chat import ChatDisease, ChatRequest, ChatResponse
from app.services.chat_service import chat_service


router = APIRouter(
    prefix="/chat",
    tags=["Chat"]
)


@router.post(
    "/",
    response_model=ChatResponse
)
def chat(request: Request, payload: ChatRequest):
    check_rate_limit(request)

    if not payload.message or not payload.message.strip():
        return ChatResponse(
            success=False,
            message="Please type or speak a question.",
        )

    result = chat_service.answer(
        payload.message.strip(),
        payload.lang or "en",
        payload.history,
    )

    disease = None
    if result.get("disease") is not None:
        item = result["disease"]
        disease = ChatDisease(
            name=item["name"],
            severity=item["severity"],
            description=item["description"],
            recommendations=item["recommendations"],
        )

    return ChatResponse(
        success=result["success"],
        reply=result.get("reply", ""),
        disease=disease,
        suggestions=result.get("suggestions", []),
        message=result.get("message"),
    )
