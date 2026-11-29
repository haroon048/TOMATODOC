import os
from pathlib import Path


_DEFAULT_ORIGINS = (
    "https://tomatodoc-backend.onrender.com,"
    "http://localhost:3000,http://127.0.0.1:3000,"
    "http://localhost:8080,http://127.0.0.1:8080,"
    "http://localhost:8000,http://127.0.0.1:8000"
)


class Settings:
    def __init__(self):
        self.BASE_DIR = Path(__file__).resolve().parent.parent.parent
        self.ENV_PATH = self.BASE_DIR / ".env"

        if self.ENV_PATH.exists():
            with open(self.ENV_PATH, "r", encoding="utf-8") as f:
                for line in f:
                    line = line.strip()
                    if line and not line.startswith("#") and "=" in line:
                        key, val = line.split("=", 1)
                        os.environ.setdefault(key.strip(), val.strip())

        self.GEMINI_API_KEY = os.getenv("GEMINI_API_KEY", "")
        self.GEMINI_PROJECT_ID = os.getenv("GEMINI_PROJECT_ID", "")
        self.TOMATO_VALIDATION_THRESHOLD = float(
            os.getenv("TOMATO_VALIDATION_THRESHOLD", "0.70")
        )
        self.GEMINI_MODEL = os.getenv("GEMINI_MODEL", "gemini-3.5-flash-lite")
        self.VALIDATION_TIMEOUT_SECONDS = int(
            os.getenv("VALIDATION_TIMEOUT_SECONDS", "10")
        )
        self.ALLOWED_ORIGINS = [
            origin.strip()
            for origin in os.getenv("ALLOWED_ORIGINS", _DEFAULT_ORIGINS).split(",")
            if origin.strip()
        ]
        self.RATE_LIMIT_REQUESTS_PER_MINUTE = int(
            os.getenv("RATE_LIMIT_REQUESTS_PER_MINUTE", "30")
        )
        self.SMTP_HOST = os.getenv("SMTP_HOST", "smtp.gmail.com")
        self.SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
        self.SMTP_USER = os.getenv("SMTP_USER", "")
        self.SMTP_APP_PASSWORD = os.getenv("SMTP_APP_PASSWORD", "")


settings = Settings()
