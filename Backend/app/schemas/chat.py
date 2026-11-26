from typing import List, Optional
from pydantic import BaseModel


class ChatHistoryMessage(BaseModel):
    role: str
    text: str


class ChatRequest(BaseModel):
    message: str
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
