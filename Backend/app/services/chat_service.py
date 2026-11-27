import json
import time
import urllib.request
import urllib.error
from typing import Any, Dict, List, Optional

from app.core.config import settings
from app.utils.disease_data import DISEASE_DATA

_LANGUAGE_NAMES = {
    "en": "English",
    "ur": "Urdu (Urdu script)",
    "ur_roman": "Urdu (Urdu script, so the voice can read it aloud correctly)",
    "sd": "Sindhi",
    "pa": "Punjabi (Shahmukhi script)",
    "ps": "Pashto",
}

_TOTAL_TIMEOUT_SECONDS = 25.0


def _normalize_lang(lang: str) -> str:
    code = (lang or "en").lower().strip()
    return code if code in _LANGUAGE_NAMES else "en"


class ChatService:
    def __init__(self):
        self.api_key = settings.GEMINI_API_KEY
        self.model = settings.GEMINI_MODEL
        self.timeout = 30

    def _knowledge_text(self) -> str:
        lines = []
        for key, info in DISEASE_DATA.items():
            lines.append(
                "- {name} (key: {key}): {description} "
                "Symptoms: {symptoms} Care: {care} Prevention: {prevention}".format(
                    name=info.get("display_name", key),
                    key=key,
                    description=info.get("description", ""),
                    symptoms="; ".join(info.get("symptoms", []) or ["none listed"]),
                    care="; ".join(info.get("recommendations", []) or ["none listed"]),
                    prevention="; ".join(info.get("prevention", []) or ["none listed"]),
                )
            )
        return "\n".join(lines)

    def _system_prompt(self, lang: str) -> str:
        language = _LANGUAGE_NAMES.get(_normalize_lang(lang), "English")
        return (
            "You are Sahayak, a friendly voice assistant for tomato farmers using the TOMATODOC app. "
            "The farmer may not be able to read well, so use short, simple sentences and plain words.\n"
            f"Reply in {language}.\n"
            "You may ONLY use the tomato disease facts below for anything about diseases, symptoms, care, or prevention. "
            "NEVER invent pesticide names, brands, chemical doses, or spray schedules. "
            "If the user asks for a specific pesticide or dose, or if you are unsure, say you do not know and advise asking a local agriculture expert.\n"
            "Keep the reply under 80 words.\n"
            "If the question is not about tomato leaf diseases or using this app, say briefly that you can only help with tomato leaf diseases and the app.\n"
            "Return ONLY a JSON object matching this schema:\n"
            "{\n"
            '  "reply": string,\n'
            '  "disease_key": string (one of the keys below) or null,\n'
            '  "suggestions": array of 3 short follow-up questions in the same language\n'
            "}\n"
            "disease_key must be null unless the reply is about one specific disease.\n"
            "Tomato disease facts:\n"
            + self._knowledge_text()
        )

    def _call_gemini(self, prompt: str) -> Optional[Dict[str, Any]]:
        if not self.api_key:
            return None
        candidate_models = []
        for m in [self.model, "gemini-3.5-flash-lite", "gemini-3.1-flash-lite", "gemini-3.5-flash"]:
            if m and m not in candidate_models:
                candidate_models.append(m)
        payload = {
            "contents": [{"parts": [{"text": prompt}]}],
            "generationConfig": {
                "response_mime_type": "application/json",
                "maxOutputTokens": 400,
                "thinkingConfig": {"thinkingBudget": 0},
            },
        }
        deadline = time.monotonic() + _TOTAL_TIMEOUT_SECONDS
        for model_name in candidate_models:
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                break
            url = (
                "https://generativelanguage.googleapis.com/v1beta/models/"
                f"{model_name}:generateContent?key={self.api_key}"
            )
            try:
                req = urllib.request.Request(
                    url,
                    data=json.dumps(payload).encode("utf-8"),
                    headers={"Content-Type": "application/json"},
                )
                with urllib.request.urlopen(req, timeout=min(self.timeout, remaining)) as response:
                    resp_data = json.loads(response.read().decode("utf-8"))
                    text_content = resp_data["candidates"][0]["content"]["parts"][0]["text"]
                    return json.loads(text_content)
            except (urllib.error.HTTPError, TimeoutError, urllib.error.URLError, Exception):
                continue
        return None

    def answer(self, message: str, lang: str = "en", history: Optional[List[Any]] = None) -> Dict[str, Any]:
        lang = _normalize_lang(lang)
        if not self.api_key:
            return {
                "success": False,
                "reply": "",
                "disease": None,
                "suggestions": [],
                "message": "Chat service is not configured. Please try again later.",
            }
        parts = [self._system_prompt(lang)]
        for item in (history or [])[-6:]:
            role = item.role if hasattr(item, "role") else item.get("role", "user")
            text = item.text if hasattr(item, "text") else item.get("text", "")
            parts.append(f"{role}: {text}")
        parts.append(f"user: {message}")
        parsed = self._call_gemini("\n\n".join(parts))
        if parsed is None:
            return {
                "success": False,
                "reply": "",
                "disease": None,
                "suggestions": [],
                "message": "Assistant is unavailable right now. Please check your connection and try again.",
            }
        reply = str(parsed.get("reply", "")).strip()
        if not reply:
            return {
                "success": False,
                "reply": "",
                "disease": None,
                "suggestions": [],
                "message": "Assistant could not answer that. Please try again.",
            }
        disease = None
        disease_key = parsed.get("disease_key")
        if isinstance(disease_key, str) and disease_key in DISEASE_DATA:
            info = DISEASE_DATA[disease_key]
            disease = {
                "name": info.get("display_name", disease_key),
                "severity": info.get("severity", ""),
                "description": info.get("description", ""),
                "recommendations": list(info.get("recommendations", []) or []),
            }
        suggestions = parsed.get("suggestions")
        if not isinstance(suggestions, list):
            suggestions = []
        return {
            "success": True,
            "reply": reply,
            "disease": disease,
            "suggestions": [str(s) for s in suggestions[:3]],
            "message": None,
        }


chat_service = ChatService()
