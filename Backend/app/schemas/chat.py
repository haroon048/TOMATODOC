from typing import List, Optional
from pydantic import BaseModel, Field


class ChatHistoryMessage(BaseModel):
    role: str
    text: str = Field(..., max_length=500)


class ChatRequest(BaseModel):
    message: str = Field(..., max_length=500)
    lang: str = "en"
    history: List[ChatHistoryMessage] = []


class ChatDisease(BaseModel):
    name: str
    severity: str
    description: str
    recommendations: List[str]


class ChatResponse(BaseModel):
    success: bool
    reply: str = ""
    disease: Optional[ChatDisease] = None
    suggestions: List[str] = []
    message: Optional[str] = None
