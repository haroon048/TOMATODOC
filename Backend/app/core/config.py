import os
from pathlib import Path


class Settings:
    def __init__(self):
        # Locate backend root directory
        self.BASE_DIR = Path(__file__).resolve().parent.parent.parent
        self.ENV_PATH = self.BASE_DIR / ".env"

        # Load environment variables from .env file if it exists
        if self.ENV_PATH.exists():
            with open(self.ENV_PATH, "r", encoding="utf-8") as f:
                for line in f:
                    line = line.strip()
                    if line and not line.startswith("#") and "=" in line:
                        key, val = line.split("=", 1)
                        os.environ[key.strip()] = val.strip()

        # Configurable settings
        self.GEMINI_API_KEY = os.getenv("GEMINI_API_KEY", "")
        self.GEMINI_PROJECT_ID = os.getenv("GEMINI_PROJECT_ID", "310745105968")
        self.TOMATO_VALIDATION_THRESHOLD = float(
            os.getenv("TOMATO_VALIDATION_THRESHOLD", "0.70")
        )
        self.GEMINI_MODEL = os.getenv("GEMINI_MODEL", "gemini-3.5-flash-lite")
        self.VALIDATION_TIMEOUT_SECONDS = int(
            os.getenv("VALIDATION_TIMEOUT_SECONDS", "10")
        )


settings = Settings()

