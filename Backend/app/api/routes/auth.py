from fastapi import APIRouter, Request
from fastapi.responses import JSONResponse

from app.core.rate_limit import check_rate_limit
from app.schemas.auth import AuthCodeResponse, SendCodeRequest, VerifyCodeRequest
from app.services import otp_service
from app.services.otp_service import OtpError


router = APIRouter(prefix="/auth", tags=["Auth"])


def _error_response(error):
    return JSONResponse(
        status_code=error.status_code,
        content=AuthCodeResponse(
            success=False,
            message=error.message,
            error=error.error,
            resend_after_seconds=error.retry_after,
            attempts_remaining=error.attempts_remaining,
        ).model_dump(),
    )


@router.post("/send-code", response_model=AuthCodeResponse)
def send_code(request: Request, payload: SendCodeRequest):
    check_rate_limit(request)
    try:
        resend_after = otp_service.request_code(payload.email)
    except OtpError as error:
        return _error_response(error)
    return AuthCodeResponse(
        success=True,
        message="Verification code sent. It expires in 10 minutes.",
        resend_after_seconds=resend_after,
    )


@router.post("/verify-code", response_model=AuthCodeResponse)
def verify_code(request: Request, payload: VerifyCodeRequest):
    check_rate_limit(request)
    try:
        otp_service.verify_code(payload.email, payload.code)
    except OtpError as error:
        return _error_response(error)
    return AuthCodeResponse(
        success=True,
        verified=True,
        message="Email verified.",
    )
