import os
import uuid
from fastapi import APIRouter, UploadFile, File, Query, HTTPException, Request
from fastapi.responses import JSONResponse
from PIL import Image, UnidentifiedImageError

from app.schemas.prediction import (
    PredictionResponse,
    ImageValidationOnlyResponse,
    ValidationInfo,
    TopPrediction,
    DiseasePrediction,
)
from app.core.rate_limit import check_rate_limit
from app.services.image_validation_service import image_validation_service
from app.services.model_service import model_service
from app.utils.class_names import CLASS_NAMES
from app.utils.disease_data import DISEASE_DATA


router = APIRouter(
    prefix="/predict",
    tags=["Prediction"]
)

MAX_UPLOAD_BYTES = 10 * 1024 * 1024

ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}


def _check_upload(file: UploadFile) -> str:
    original_filename = file.filename or "uploaded_image.jpg"
    file_extension = os.path.splitext(original_filename)[1].lower()
    if not file_extension or file_extension not in ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=400,
            detail="Unsupported image format. Please upload a JPG, JPEG, PNG, or WEBP image."
        )
    content_type = (file.content_type or "").lower().strip()
    if content_type and content_type not in ALLOWED_CONTENT_TYPES and content_type != "application/octet-stream":
        raise HTTPException(
            status_code=400,
            detail="Unsupported image format. Please upload a JPG, JPEG, PNG, or WEBP image."
        )
    return file_extension


def _save_upload(file: UploadFile, dest_path: str, request: Request) -> None:
    content_length = request.headers.get("content-length")
    if content_length is not None:
        try:
            if int(content_length) > MAX_UPLOAD_BYTES:
                raise HTTPException(
                    status_code=413,
                    detail="Image is too large. Maximum upload size is 10 MB."
                )
        except ValueError:
            pass
    size = 0
    with open(dest_path, "wb") as buffer:
        while True:
            chunk = file.file.read(1024 * 1024)
            if not chunk:
                break
            size += len(chunk)
            if size > MAX_UPLOAD_BYTES:
                raise HTTPException(
                    status_code=413,
                    detail="Image is too large. Maximum upload size is 10 MB."
                )
            buffer.write(chunk)


def _upload_dir() -> str:
    upload_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", "..", "uploads"))
    os.makedirs(upload_dir, exist_ok=True)
    return upload_dir


@router.post(
    "/validate-image",
    response_model=ImageValidationOnlyResponse
)
def validate_image_only(
    request: Request,
    file: UploadFile = File(...),
    lang: str = Query("en", description="Language code for messaging")
):
    check_rate_limit(request)
    file_extension = _check_upload(file)
    temp_path = os.path.join(_upload_dir(), f"val_{uuid.uuid4()}{file_extension}")

    try:
        _save_upload(file, temp_path, request)
        val_result = image_validation_service.validate_image(temp_path, lang=lang)
        return ImageValidationOnlyResponse(
            success=(val_result.is_valid is True),
            image_valid=val_result.is_valid,
            status=val_result.status,
            message=val_result.message,
            confidence=val_result.confidence,
            detected_subject=val_result.detected_subject,
            reason=val_result.reason
        )
    except HTTPException:
        raise
    except Exception as e:
        print(f"[ERROR] Image validation failed: {e}")
        raise HTTPException(
            status_code=500,
            detail="Image validation failed, please try again."
        )
    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)


@router.post(
    "/",
    response_model=PredictionResponse
)
def predict_disease(
    request: Request,
    file: UploadFile = File(...),
    lang: str = Query("en", description="Language code for messaging")
):
    check_rate_limit(request)
    original_filename = file.filename or "uploaded_image.jpg"
    file_extension = _check_upload(file)
    file_path = os.path.join(_upload_dir(), f"{uuid.uuid4()}{file_extension}")

    try:
        _save_upload(file, file_path, request)

        try:
            with Image.open(file_path) as img:
                img.verify()
        except (UnidentifiedImageError, OSError, ValueError):
            return PredictionResponse(
                success=False,
                image_valid=False,
                status="invalid_file",
                message="Invalid or corrupted image file. Please upload a valid JPEG or PNG.",
                filename=original_filename,
                prediction=None,
                top_predictions=None
            )

        val_result = image_validation_service.validate_image(file_path, lang=lang)
        val_info = ValidationInfo(
            image_valid=val_result.is_valid,
            status=val_result.status,
            message=val_result.message,
            confidence=val_result.confidence,
            detected_subject=val_result.detected_subject,
            reason=val_result.reason
        )

        if val_result.status == "validation_service_error":
            return JSONResponse(
                status_code=502,
                content=PredictionResponse(
                    success=False,
                    image_valid=None,
                    status="validation_service_error",
                    message=val_result.message,
                    filename=original_filename,
                    detected_subject=val_result.detected_subject,
                    validation=val_info,
                    prediction=None,
                    top_predictions=None
                ).model_dump()
            )

        if val_result.is_valid is not True:
            return PredictionResponse(
                success=False,
                image_valid=val_result.is_valid,
                status=val_result.status,
                message=val_result.message,
                filename=original_filename,
                detected_subject=val_result.detected_subject,
                validation=val_info,
                prediction=None,
                top_predictions=None
            )

        try:
            result = model_service.predict(file_path)
        except RuntimeError as e:
            print(f"[ERROR] Prediction failed, model unavailable: {e}")
            return JSONResponse(
                status_code=503,
                content=PredictionResponse(
                    success=False,
                    image_valid=True,
                    status="model_unavailable",
                    message="The AI model is currently unavailable. Please try again later.",
                    filename=original_filename,
                    detected_subject=val_result.detected_subject,
                    validation=val_info,
                    prediction=None,
                    top_predictions=None
                ).model_dump()
            )

        class_index = result["class_index"]
        confidence = result["confidence"]

        disease_key = CLASS_NAMES.get(class_index, "Unknown")
        disease_info = DISEASE_DATA.get(disease_key)

        top_predictions = []
        for item in result["top_predictions"]:
            top_class_index = item["class_index"]
            top_disease_key = CLASS_NAMES.get(top_class_index, "Unknown")
            top_disease_info = DISEASE_DATA.get(top_disease_key)

            top_predictions.append(
                TopPrediction(
                    name=(
                        top_disease_info["display_name"]
                        if top_disease_info
                        else "Unknown Disease"
                    ),
                    class_index=top_class_index,
                    confidence=item["confidence"]
                )
            )

        if confidence >= 85:
            confidence_status = "High"
            confidence_message = "The AI model is highly confident in this prediction."
        elif confidence >= 60:
            confidence_status = "Medium"
            confidence_message = "The prediction is reasonably confident, but visual confirmation is recommended."
        else:
            confidence_status = "Low"
            confidence_message = "The AI model has low confidence. Please upload a clearer image or inspect the plant again."

        disease_pred = DiseasePrediction(
            name=disease_info["display_name"] if disease_info else "Unknown Disease",
            confidence=confidence,
            confidence_status=confidence_status,
            confidence_message=confidence_message,
            class_index=class_index,
            severity=disease_info["severity"] if disease_info else "Unknown",
            description=disease_info["description"] if disease_info else "No description available.",
            symptoms=disease_info.get("symptoms", []) if disease_info else [],
            recommendations=disease_info.get("recommendations", []) if disease_info else [],
            prevention=disease_info.get("prevention", []) if disease_info else []
        )

        return PredictionResponse(
            success=True,
            image_valid=True,
            status="valid_image",
            message="Tomato image verified successfully.",
            filename=original_filename,
            detected_subject=val_result.detected_subject or "tomato leaf",
            validation=val_info,
            prediction=disease_pred,
            top_predictions=top_predictions
        )

    except HTTPException:
        raise
    except Exception as e:
        print(f"[ERROR] Prediction failed: {e}")
        raise HTTPException(
            status_code=500,
            detail="Prediction failed, please try again."
        )
    finally:
        if os.path.exists(file_path):
            os.remove(file_path)
