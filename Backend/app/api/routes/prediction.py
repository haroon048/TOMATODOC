import os
import uuid
import shutil
from fastapi import APIRouter, UploadFile, File, Query, HTTPException  # type: ignore
from PIL import Image, UnidentifiedImageError  # type: ignore

from app.schemas.prediction import (
    PredictionResponse,
    ImageValidationOnlyResponse,
    ValidationInfo,
    TopPrediction,
    DiseasePrediction,
)
from app.services.image_validation_service import image_validation_service
from app.services.model_service import model_service
from app.utils.class_names import CLASS_NAMES
from app.utils.disease_data import DISEASE_DATA


router = APIRouter(
    prefix="/predict",
    tags=["Prediction"]
)


@router.post(
    "/validate-image",
    response_model=ImageValidationOnlyResponse
)
async def validate_image_only(
    file: UploadFile = File(...),
    lang: str = Query("en", description="Language code for messaging")
):
    """
    Dedicated endpoint to validate whether the uploaded image is a tomato plant/leaf
    before disease detection runs.
    """
    original_filename = file.filename or "uploaded_image.jpg"
    file_extension = os.path.splitext(original_filename)[1].lower() or ".jpg"

    upload_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", "..", "uploads"))
    os.makedirs(upload_dir, exist_ok=True)
    temp_path = os.path.join(upload_dir, f"val_{uuid.uuid4()}{file_extension}")

    try:
        with open(temp_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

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
    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)


@router.post(
    "/",
    response_model=PredictionResponse
)
async def predict_disease(
    file: UploadFile = File(...),
    lang: str = Query("en", description="Language code for messaging")
):
    """
    Two-Stage Tomato Disease Detection Gateway:
    1. Validation Stage: Pre-checks whether the image is actually a tomato leaf/plant.
       - If INVALID: Stops immediately. Disease model NEVER runs.
       - If SERVICE ERROR: Stops immediately. Returns service error.
    2. Disease Classification Stage: Runs only when the image passes tomato validation.
    """
    original_filename = file.filename or "uploaded_image.jpg"
    file_extension = os.path.splitext(original_filename)[1].lower()

    allowed_extensions = [".jpg", ".jpeg", ".png", ".webp"]
    if not file_extension or file_extension not in allowed_extensions:
        file_extension = ".jpg"

    upload_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", "..", "uploads"))
    os.makedirs(upload_dir, exist_ok=True)
    file_path = os.path.join(upload_dir, f"{uuid.uuid4()}{file_extension}")

    try:
        # ==========================================
        # STEP 1: SAVE UPLOADED FILE
        # ==========================================
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        # Basic image integrity verification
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

        # ==========================================
        # STEP 2: TOMATO IMAGE VALIDATION GATEWAY
        # ==========================================
        val_result = image_validation_service.validate_image(file_path, lang=lang)
        val_info = ValidationInfo(
            image_valid=val_result.is_valid,
            status=val_result.status,
            message=val_result.message,
            confidence=val_result.confidence,
            detected_subject=val_result.detected_subject,
            reason=val_result.reason
        )

        # IMPORTANT RULE: If validation fails or service error occurs,
        # STOP PROCESSING IMMEDIATELY. DO NOT RUN DISEASE MODEL.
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

        # ==========================================
        # STEP 3: RUN TOMATO DISEASE MODEL (VALIDATED)
        # ==========================================
        result = model_service.predict(file_path)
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
        raise HTTPException(
            status_code=500,
            detail=f"Prediction failed: {str(e)}"
        )
    finally:
        if os.path.exists(file_path):
            os.remove(file_path)