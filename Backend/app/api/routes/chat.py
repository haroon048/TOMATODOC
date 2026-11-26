from fastapi import APIRouter  # type: ignore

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
async def chat(request: ChatRequest):
    """
    Voice assistant for farmers: answers tomato leaf disease questions
    in the user's language, grounded only in the app's disease data.
    Never returns a made-up answer: when Gemini is unavailable or
    unconfigured the response reports the failure instead.
    """
    if not request.message or not request.message.strip():
        return ChatResponse(
            success=False,
            message="Please type or speak a question.",
        )

    result = chat_service.answer(
        request.message.strip(),
        request.lang or "en",
        request.history,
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
