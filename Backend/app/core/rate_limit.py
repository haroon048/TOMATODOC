import threading
import time
from collections import defaultdict, deque

from fastapi import HTTPException, Request

from app.core.config import settings

_WINDOW_SECONDS = 60.0

_hits = defaultdict(deque)
_lock = threading.Lock()


def _client_ip(request: Request) -> str:
    forwarded = request.headers.get("x-forwarded-for")
    if forwarded:
        return forwarded.split(",")[0].strip()
    if request.client is not None:
        return request.client.host
    return "unknown"


def check_rate_limit(request: Request) -> None:
    limit = settings.RATE_LIMIT_REQUESTS_PER_MINUTE
    now = time.monotonic()
    ip = _client_ip(request)
    with _lock:
        window = _hits[ip]
        while window and window[0] <= now - _WINDOW_SECONDS:
            window.popleft()
        if len(window) >= limit:
            raise HTTPException(
                status_code=429,
                detail="Too many requests. Please wait a moment and try again.",
            )
        window.append(now)
