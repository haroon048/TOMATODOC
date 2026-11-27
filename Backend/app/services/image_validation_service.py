import os
import json
import base64
import urllib.request
import urllib.error
from io import BytesIO
from typing import Optional, Dict, Any
from PIL import Image
import numpy as np

from app.core.config import settings


MESSAGES = {
    "valid": {
        "en": "Tomato image verified successfully.",
        "ur": "ٹماٹر کی تصویر کی تصدیق کامیابی سے ہو گئی۔",
        "ur_roman": "Tamatar ki tasweer ki tasdeeq kamyabi se ho gayi.",
        "sd": "ٽماٽي جي تصوير جي تصديق ڪاميابي سان ٿي وئي.",
        "pa": "ٹماٹر دی تصویر دی تصدیق کامیابی نال ہو گئی۔",
        "ps": "د روميانو د انځور تاييد په برياليتوب سره وشو.",
    },
    "invalid": {
        "en": "This image does not appear to contain a tomato plant or tomato leaf. Please upload a clear image of a tomato leaf for disease detection.",
        "ur": "اس تصویر میں ٹماٹر کا پودا یا پتا نظر نہیں آ رہا۔ برائے مہربانی بیماری کی تشخیص کے لیے ٹماٹر کے پتے کی واضح تصویر اپلوڈ کریں۔",
        "ur_roman": "Is tasweer mein tamatar ka poda ya patta nazar nahi aa raha. Barah-e-karam beemari ki tashkhees ke liye tamatar ke pattay ki saaf tasweer upload karein.",
        "sd": "هن تصوير ۾ ٽماٽي جو ٻوٽو يا پن نظر نه ٿو اچي. مهرباني ڪري بيماري جي تشخيص لاءِ ٽماٽي جي پن جي صاف تصوير اپلوڊ ڪريو.",
        "pa": "ایس تصویر وچ ٹماٹر دا بوٹا یا پتا نظر نہیں آ رہیا۔ مہربانی کر کے بیماری دی تشخیص لئی ٹماٹر دے پتے دی صاف تصویر لاؤ۔",
        "ps": "په دې انځور کې د روميانو بوټی يا پاڼه نه ښکاري. مهرباني وکړئ د ناروغۍ د تشخيص لپاره د روميانو د پاڼې روښانه انځور اپلوډ کړئ.",
    },
    "invalid_other_plant": {
        "en": "Unsupported Plant. This image does not appear to contain a tomato plant (detected: {subject}). Please upload a tomato leaf image.",
        "ur": "غیر معاون پودا۔ اس تصویر میں ٹماٹر کا پودا نظر نہیں آ رہا (پہچانا گیا: {subject})۔ برائے مہربانی ٹماٹر کے پتے کی تصویر اپلوڈ کریں۔",
        "ur_roman": "Ghair maawan poda. Is tasweer mein tamatar ka poda nazar nahi aa raha (pehchana gaya: {subject}). Barah-e-karam tamatar ke pattay ki tasweer upload karein.",
        "sd": "اڻ سهائتو ٻوٽو. هن تصوير ۾ ٽماٽي جو ٻوٽو نظر نه ٿو اچي (سڃاڻپ: {subject}). مهرباني ڪري ٽماٽي جي پن جي تصوير اپلوڊ ڪريو.",
        "pa": "غیر معاون بوٹا۔ ایس تصویر وچ ٹماٹر دا بوٹا نظر نہیں آ رہیا (پہچانیا گیا: {subject})۔ مہربانی کر کے ٹماٹر دے پتے دی تصویر لاؤ۔",
        "ps": "نه ملاتړ کېدونکی بوټی. په دې انځور کې د روميانو بوټی نه ښکاري (پېژندل شوی: {subject}). مهرباني وکړئ د روميانو د پاڼې انځور اپلوډ کړئ.",
    },
    "invalid_quality_low": {
        "en": "Image Quality Too Low. Please capture a clearer image of the tomato leaf.",
        "ur": "تصویر کا معیار بہت کم ہے۔ برائے مہربانی ٹماٹر کے پتے کی واضح تصویر لیں۔",
        "ur_roman": "Tasweer ka mayaar bohat kam hai. Barah-e-karam tamatar ke pattay ki saaf tasweer lein.",
        "sd": "تصوير جو معيار تمام گهٽ آهي. مهرباني ڪري ٽماٽي جي پن جي صاف تصوير وٺو.",
        "pa": "تصویر دا معیار بہت گھٹ ہے۔ مہربانی کر کے ٹماٹر دے پتے دی صاف تصویر لؤ۔",
        "ps": "د انځور کيفيت ډېر ټيټ دی. مهرباني وکړئ د روميانو د پاڼې روښانه انځور واخلئ.",
    },
    "invalid_quality_blank": {
        "en": "Image Quality Too Low. The image appears blank or unreadable.",
        "ur": "تصویر کا معیار بہت کم ہے۔ تصویر خالی یا ناقابلِ فہم معلوم ہوتی ہے۔",
        "ur_roman": "Tasweer ka mayaar bohat kam hai. Tasweer khaali ya naqabil-e-fehem maloom hoti hai.",
        "sd": "تصوير جو معيار تمام گهٽ آهي. تصوير خالي يا ناقابل فهم لڳي ٿي.",
        "pa": "تصویر دا معیار بہت گھٹ ہے۔ تصویر خالی یا سمجھ توں باہر لگدی ہے۔",
        "ps": "د انځور کيفيت ډېر ټيټ دی. انځور خالي يا نه لوستل کېدونکی ښکاري.",
    },
    "invalid_quality_unreadable": {
        "en": "Unable to read image file. Please upload a valid image.",
        "ur": "تصویری فائل پڑھی نہیں جا سکی۔ برائے مہربانی درست تصویر اپلوڈ کریں۔",
        "ur_roman": "Tasweeri file parhi nahi ja saki. Barah-e-karam durust tasweer upload karein.",
        "sd": "تصويري فائيل پڙهي نه سگهي وئي. مهرباني ڪري صحيح تصوير اپلوڊ ڪريو.",
        "pa": "تصویری فائل پڑھی نہیں جا سکی۔ مہربانی کر کے درست تصویر لاؤ۔",
        "ps": "د انځور فايل ونه لوستل شو. مهرباني وکړئ يو صحيح انځور اپلوډ کړئ.",
    },
    "service_error": {
        "en": "Image verification service is temporarily unavailable. Please try again later.",
        "ur": "تصویر کی تصدیق کی سروس عارضی طور پر دستیاب نہیں ہے۔ برائے مہربانی کچھ دیر بعد دوبارہ کوشش کریں۔",
        "ur_roman": "Tasweer ki tasdeeq ki service aarzi tor par dastiyab nahi hai. Barah-e-karam kuch der baad dobara koshish karein.",
        "sd": "تصوير جي تصديق جي سروس عارضي طور تي دستياب ناهي. مهرباني ڪري ڪجهه دير کان پوءِ ٻيهر ڪوشش ڪريو.",
        "pa": "تصویر دی تصدیق دی سروس عارضی طور تے دستیاب نہیں ہے۔ مہربانی کر کے کچھ دیر بعد دوبارہ کوشش کرو۔",
        "ps": "د انځور د تاييد خدمت په لنډمهاله توګه شتون نه لري. مهرباني وکړئ لږ وروسته بيا هڅه وکړئ.",
    },
}


def _localize(key: str, lang: str, **kwargs) -> str:
    lang_code = (lang or "en").lower().strip()
    table = MESSAGES.get(key, MESSAGES["invalid"])
    text = table.get(lang_code, table["en"])
    return text.format(**kwargs) if kwargs else text


class ValidationResult:
    def __init__(
        self,
        is_valid: Optional[bool],
        status: str,
        message: str,
        confidence: float = 0.0,
        detected_subject: Optional[str] = None,
        reason: Optional[str] = None
    ):
        self.is_valid = is_valid
        self.status = status
        self.message = message
        self.confidence = confidence
        self.detected_subject = detected_subject
        self.reason = reason

    def to_dict(self) -> Dict[str, Any]:
        return {
            "image_valid": self.is_valid,
            "status": self.status,
            "message": self.message,
            "confidence": round(self.confidence, 4),
            "detected_subject": self.detected_subject,
            "reason": self.reason
        }


class ImageValidationService:

    def __init__(self):
        self.api_key = settings.GEMINI_API_KEY
        self.threshold = settings.TOMATO_VALIDATION_THRESHOLD
        self.model = settings.GEMINI_MODEL
        self.timeout = settings.VALIDATION_TIMEOUT_SECONDS

    def validate_image(self, image_path: str, lang: str = "en") -> ValidationResult:
        if not os.path.exists(image_path) or os.path.getsize(image_path) == 0:
            return ValidationResult(
                is_valid=False,
                status="invalid_quality",
                message=_localize("invalid_quality_low", lang)
            )

        try:
            with Image.open(image_path) as raw_img:
                img = raw_img.convert("RGB")
                width, height = img.size

                if width < 50 or height < 50:
                    return ValidationResult(
                        is_valid=False,
                        status="invalid_quality",
                        message=_localize("invalid_quality_low", lang)
                    )

                arr = np.array(img.resize((64, 64)))
                if np.std(arr) < 8.0:
                    return ValidationResult(
                        is_valid=False,
                        status="invalid_quality",
                        message=_localize("invalid_quality_blank", lang)
                    )

                img.thumbnail((400, 400), Image.Resampling.BILINEAR)
                buf = BytesIO()
                img.save(buf, format="JPEG", quality=80)
                b64_image = base64.b64encode(buf.getvalue()).decode("utf-8")

        except Exception:
            return ValidationResult(
                is_valid=False,
                status="invalid_quality",
                message=_localize("invalid_quality_unreadable", lang)
            )

        candidate_models = []
        for m in [self.model, "gemini-3.5-flash-lite", "gemini-3.1-flash-lite", "gemini-3.5-flash"]:
            if m and m not in candidate_models:
                candidate_models.append(m)

        prompt = (
            "Task: You are an image validation gatekeeper for a Tomato Leaf Disease Detection AI system.\n"
            "Inspect the image and determine whether it depicts a TOMATO PLANT or TOMATO LEAF (healthy or diseased).\n\n"
            "Strict Non-Tomato categories include:\n"
            "- Human faces, people, hands without leaf, animals (dogs, cats, birds)\n"
            "- Vehicles, buildings, furniture, clothing, documents, charts, diagrams, computer UI screenshots\n"
            "- Unrelated food items or fruits (unless attached to a tomato vine)\n"
            "- Leaves of OTHER non-tomato plant species (e.g., apple, potato, chili, pepper, avocado, rose, corn, grape)\n\n"
            "Note: Tomato leaves are compound — a single leaflet (one part of a compound tomato leaf), even photographed alone on a plain background, still counts as a TOMATO LEAF if its shape, serrated edge and texture match tomato foliage. Do not reject a genuine tomato leaflet just because the whole plant is not visible.\n\n"
            "Return ONLY a JSON object matching this schema:\n"
            "{\n"
            '  "is_tomato": boolean,\n'
            '  "confidence": float between 0.0 and 1.0,\n'
            '  "detected_subject": string (e.g. "tomato leaf", "dog", "apple leaf", "UI screenshot"),\n'
            '  "reason": string (short explanation)\n'
            "}"
        )

        payload = {
            "contents": [{
                "parts": [
                    {"text": prompt},
                    {
                        "inline_data": {
                            "mime_type": "image/jpeg",
                            "data": b64_image
                        }
                    }
                ]
            }],
            "generationConfig": {
                "response_mime_type": "application/json",
                "maxOutputTokens": 250,
                "thinkingConfig": {"thinkingBudget": 0}
            }
        }

        last_error = None

        for model_name in candidate_models:
            url = f"https://generativelanguage.googleapis.com/v1beta/models/{model_name}:generateContent?key={self.api_key}"
            try:
                req = urllib.request.Request(
                    url,
                    data=json.dumps(payload).encode("utf-8"),
                    headers={"Content-Type": "application/json"}
                )

                with urllib.request.urlopen(req, timeout=self.timeout) as response:
                    resp_data = json.loads(response.read().decode("utf-8"))
                    text_content = resp_data["candidates"][0]["content"]["parts"][0]["text"]
                    parsed_json = json.loads(text_content)

                    is_tomato = bool(parsed_json.get("is_tomato", False))
                    confidence = float(parsed_json.get("confidence", 0.0))
                    detected_subject = parsed_json.get("detected_subject", "unknown subject")
                    reason = parsed_json.get("reason", "")

                    if is_tomato:
                        if confidence < self.threshold:
                            print(f"[WARN] Gemini accepted a tomato image with low confidence {confidence:.2f} (threshold {self.threshold}).")
                        return ValidationResult(
                            is_valid=True,
                            status="valid_image",
                            message=_localize("valid", lang),
                            confidence=confidence,
                            detected_subject=detected_subject,
                            reason=reason
                        )

                    lower_subj = (detected_subject or "").lower()
                    plant_keywords = ["leaf", "plant", "tree", "foliage", "flower", "crop", "apple", "potato", "pepper", "chili", "avocado", "corn"]
                    is_other_plant = any(kw in lower_subj for kw in plant_keywords)

                    if is_other_plant:
                        msg = _localize("invalid_other_plant", lang, subject=detected_subject)
                    else:
                        msg = _localize("invalid", lang)

                    return ValidationResult(
                        is_valid=False,
                        status="invalid_image",
                        message=msg,
                        confidence=confidence,
                        detected_subject=detected_subject,
                        reason=reason
                    )

            except urllib.error.HTTPError as e:
                last_error = f"HTTP {e.code}"
                if e.code in (401, 403):
                    break
                continue
            except (TimeoutError, urllib.error.URLError) as e:
                last_error = f"Network/Timeout: {str(e)}"
                continue
            except Exception as e:
                last_error = str(e)
                continue

        print(f"[ERROR] Image validation failed on all Gemini models: {last_error or 'unknown error'}.")
        return ValidationResult(
            is_valid=None,
            status="validation_service_error",
            message=_localize("service_error", lang),
            confidence=0.0,
            detected_subject=None,
            reason=last_error
        )


image_validation_service = ImageValidationService()
