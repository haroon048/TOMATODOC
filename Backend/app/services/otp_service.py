import logging
import re
import secrets
import smtplib
import socket
import threading
import time
from collections import deque
from dataclasses import dataclass, field
from email.headerregistry import Address
from email.message import EmailMessage
from email.utils import formataddr

from app.core.config import settings

logger = logging.getLogger(__name__)

_CODE_TTL_SECONDS = 600
_RESEND_COOLDOWN_SECONDS = 60
_SENDS_PER_HOUR = 5
_MAX_VERIFY_ATTEMPTS = 5
_SMTP_TIMEOUT_SECONDS = 15

_EMAIL_RE = re.compile(r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$")


class OtpError(Exception):
    def __init__(
        self, status_code, error, message, retry_after=None, attempts_remaining=None
    ):
        super().__init__(message)
        self.status_code = status_code
        self.error = error
        self.message = message
        self.retry_after = retry_after
        self.attempts_remaining = attempts_remaining


@dataclass
class _Entry:
    code: str
    expires_at: float
    attempts: int = 0
    sends: deque = field(default_factory=deque)


_store = {}
_lock = threading.Lock()


def normalize_email(email):
    return (email or "").strip().lower()


def is_valid_email(email):
    normalized = normalize_email(email)
    return 0 < len(normalized) <= 254 and _EMAIL_RE.match(normalized) is not None


def generate_code():
    return f"{secrets.randbelow(900000) + 100000:06d}"


def _send_email(to_email, code):
    user = settings.SMTP_USER
    password = settings.SMTP_APP_PASSWORD
    if not user or not password:
        raise OtpError(
            503,
            "email_not_configured",
            "Email service is not configured. Please try again later.",
        )
    message = EmailMessage()
    message["Subject"] = "Your TOMATODOC verification code"
    message["From"] = formataddr(("TOMATODOC", user))
    message["To"] = Address(addr_spec=to_email)
    message.set_content(
        "Hello,\n\n"
        "Welcome to TOMATODOC. Your verification code is:\n\n"
        f"{code}\n\n"
        "Enter this code in the app to create your account. "
        "The code expires in 10 minutes.\n\n"
        "If you did not request this code, please ignore this email.\n\n"
        "The TOMATODOC Team"
    )
    message.add_alternative(
        "<html><body style=\"font-family: Arial, sans-serif; color: #1C1917;\">"
        "<div style=\"max-width: 480px; margin: 0 auto; padding: 24px;\">"
        "<h2 style=\"color: #0E7A5F; margin-bottom: 8px;\">Welcome to TOMATODOC</h2>"
        "<p>Your verification code is:</p>"
        "<p style=\"font-size: 32px; font-weight: bold; letter-spacing: 6px; "
        "color: #0E7A5F; margin: 16px 0;\">" + code + "</p>"
        "<p>Enter this code in the app to create your account. "
        "The code expires in <b>10 minutes</b>.</p>"
        "<p style=\"color: #78716C; font-size: 13px;\">"
        "If you did not request this code, please ignore this email.</p>"
        "<p style=\"color: #78716C; font-size: 13px;\">The TOMATODOC Team</p>"
        "</div></body></html>",
        subtype="html",
    )
    try:
        ipv4 = socket.getaddrinfo(
            settings.SMTP_HOST,
            settings.SMTP_PORT,
            socket.AF_INET,
            socket.SOCK_STREAM,
        )[0][4][0]
        with smtplib.SMTP(
            ipv4, settings.SMTP_PORT, timeout=_SMTP_TIMEOUT_SECONDS
        ) as server:
            server.host = settings.SMTP_HOST
            server.starttls()
            server.login(user, password)
            server.send_message(message)
    except OtpError:
        raise
    except Exception as exc:
        logger.error("OTP email send failed: %s: %s", type(exc).__name__, exc)
        raise OtpError(
            502,
            "send_failed",
            "Could not send the verification code. Please try again.",
        )


def request_code(email):
    normalized = normalize_email(email)
    if not is_valid_email(normalized):
        raise OtpError(
            400, "invalid_email", "Please enter a valid email address."
        )
    now = time.monotonic()
    with _lock:
        entry = _store.get(normalized)
        if entry is not None:
            while entry.sends and entry.sends[0] <= now - 3600:
                entry.sends.popleft()
            if len(entry.sends) >= _SENDS_PER_HOUR:
                raise OtpError(
                    429,
                    "rate_limited",
                    "Too many codes sent to this email. Please try again later.",
                    retry_after=3600 - int(now - entry.sends[0]),
                )
            if entry.sends and entry.sends[-1] > now - _RESEND_COOLDOWN_SECONDS:
                raise OtpError(
                    429,
                    "rate_limited",
                    "Please wait a moment before requesting a new code.",
                    retry_after=_RESEND_COOLDOWN_SECONDS
                    - int(now - entry.sends[-1]),
                )
        code = generate_code()
    _send_email(normalized, code)
    with _lock:
        entry = _store.get(normalized)
        if entry is None:
            entry = _Entry(code=code, expires_at=now + _CODE_TTL_SECONDS)
            _store[normalized] = entry
        else:
            entry.code = code
            entry.expires_at = now + _CODE_TTL_SECONDS
            entry.attempts = 0
        entry.sends.append(now)
    return _RESEND_COOLDOWN_SECONDS


def verify_code(email, code):
    normalized = normalize_email(email)
    now = time.monotonic()
    with _lock:
        entry = _store.get(normalized)
        if entry is None:
            raise OtpError(
                400, "invalid_code", "Wrong code. Please try again."
            )
        if now > entry.expires_at:
            del _store[normalized]
            raise OtpError(
                400,
                "code_expired",
                "This code has expired. Please request a new one.",
            )
        if entry.attempts >= _MAX_VERIFY_ATTEMPTS:
            del _store[normalized]
            raise OtpError(
                429,
                "too_many_attempts",
                "Too many attempts. Please request a new code.",
            )
        if code != entry.code:
            entry.attempts += 1
            if entry.attempts >= _MAX_VERIFY_ATTEMPTS:
                del _store[normalized]
                raise OtpError(
                    429,
                    "too_many_attempts",
                    "Too many attempts. Please request a new code.",
                )
            raise OtpError(
                400,
                "invalid_code",
                "Wrong code. Please try again.",
                attempts_remaining=_MAX_VERIFY_ATTEMPTS - entry.attempts,
            )
        del _store[normalized]
    return True


def reset_store():
    with _lock:
        _store.clear()
