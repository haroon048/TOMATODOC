from typing import Optional

from pydantic import BaseModel, Field


class SendCodeRequest(BaseModel):
    email: str = Field(..., max_length=254)


class VerifyCodeRequest(BaseModel):
    email: str = Field(..., max_length=254)
    code: str = Field(..., min_length=6, max_length=6, pattern=r"^\d{6}$")


class AuthCodeResponse(BaseModel):
    success: bool
    verified: bool = False
    message: str = ""
    error: Optional[str] = None
    resend_after_seconds: Optional[int] = None
    attempts_remaining: Optional[int] = None
