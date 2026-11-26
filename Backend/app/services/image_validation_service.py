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
from app.services.leaf_validator import validate_tomato_leaf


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
        self.is_valid = is_valid  # True, False, or None (service error)
        self.status = status      # "valid_image", "invalid_image", "validation_service_error", "invalid_quality"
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
    """
    Image Validation Gateway for Tomato Disease Detection System.
    Pre-checks uploaded images using Google Gemini Vision API before
    allowing the tomato disease classification model to run.
    """

    def __init__(self):
        self.api_key = settings.GEMINI_API_KEY
        self.threshold = settings.TOMATO_VALIDATION_THRESHOLD
        self.model = settings.GEMINI_MODEL
        self.timeout = settings.VALIDATION_TIMEOUT_SECONDS

    def validate_image(self, image_path: str, lang: str = "en") -> ValidationResult:
        # 1. Edge Case: Verify file existence and basic image integrity
        if not os.path.exists(image_path) or os.path.getsize(image_path) == 0:
            return ValidationResult(
                is_valid=False,
                status="invalid_quality",
                message="Please select or capture a valid image first."
            )

        try:
            with Image.open(image_path) as raw_img:
                img = raw_img.convert("RGB")
                width, height = img.size

                # Edge Case: Very low resolution
                if width < 50 or height < 50:
                    return ValidationResult(
                        is_valid=False,
                        status="invalid_quality",
                        message="Image Quality Too Low. Please capture a clearer image of the tomato leaf."
                    )

                # Edge Case: Solid blank image check (low pixel standard deviation)
                arr = np.array(img.resize((64, 64)))
                if np.std(arr) < 8.0:
                    return ValidationResult(
                        is_valid=False,
                        status="invalid_quality",
                        message="Image Quality Too Low. The image appears blank or unreadable."
                    )

                # Downscale for ultra-fast, reliable API transmission (< 1s payload)
                img.thumbnail((400, 400), Image.Resampling.BILINEAR)
                buf = BytesIO()
                img.save(buf, format="JPEG", quality=80)
                b64_image = base64.b64encode(buf.getvalue()).decode("utf-8")

        except Exception as e:
            return ValidationResult(
                is_valid=False,
                status="invalid_quality",
                message=f"Unable to read image file: {str(e)}"
            )

        # 2. Call External Validation API with Multi-Model Fallback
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

        api_success = False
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

                    # Apply configurable validation threshold
                    if is_tomato and confidence >= self.threshold:
                        return ValidationResult(
                            is_valid=True,
                            status="valid_image",
                            message="Tomato image verified successfully.",
                            confidence=confidence,
                            detected_subject=detected_subject,
                            reason=reason
                        )
                    else:
                        lower_subj = (detected_subject or "").lower()
                        plant_keywords = ["leaf", "plant", "tree", "foliage", "flower", "crop", "apple", "potato", "pepper", "chili", "avocado", "corn"]
                        is_other_plant = any(kw in lower_subj for kw in plant_keywords)

                        if is_other_plant:
                            msg = f"Unsupported Plant. This image does not appear to contain a tomato plant (detected: {detected_subject}). Please upload a tomato leaf image."
                        else:
                            msg = "This image does not appear to contain a tomato plant or tomato leaf. Please upload a clear image of a tomato leaf for disease detection."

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
                # If 503 or 429, continue to next fallback model immediately
                continue
            except (TimeoutError, urllib.error.URLError) as e:
                last_error = f"Network/Timeout: {str(e)}"
                continue
            except Exception as e:
                last_error = str(e)
                continue

        # 3. Fallback: Local Agronomic Foliage Validation (ensures app never blocks user when external API has outages)
        try:
            is_foliage_valid, reject_reason = validate_tomato_leaf(image_path, lang=lang)
            if is_foliage_valid:
                return ValidationResult(
                    is_valid=True,
                    status="valid_image",
                    message="Tomato leaf verified successfully.",
                    confidence=0.88,
                    detected_subject="tomato leaf",
                    reason="Verified via agronomic chlorophyll and foliage analysis."
                )
            else:
                return ValidationResult(
                    is_valid=False,
                    status="invalid_image",
                    message="This image does not appear to contain a tomato plant or tomato leaf. Please upload a clear image of a tomato leaf for disease detection.",
                    confidence=0.0,
                    detected_subject="non-plant or non-leaf content",
                    reason=reject_reason or "Optical foliage analysis detected insufficient leaf chlorophyll tissue."
                )
        except Exception:
            return ValidationResult(
                is_valid=None,
                status="validation_service_error",
                message=f"Unable to Analyze Image. Image verification service is temporarily unavailable: {last_error or 'service timeout'}."
            )


image_validation_service = ImageValidationService()

