from typing import List, Optional, Dict, Any
from pydantic import BaseModel


class TopPrediction(BaseModel):
    name: str
    class_index: int
    confidence: float


class DiseasePrediction(BaseModel):
    name: str
    confidence: float
    confidence_status: str
    confidence_message: str
    class_index: int
    severity: str
    description: str
    symptoms: List[str]
    recommendations: List[str]
    prevention: List[str]


class ValidationInfo(BaseModel):
    image_valid: Optional[bool] = None
    status: str
    message: str
    confidence: Optional[float] = None
    detected_subject: Optional[str] = None
    reason: Optional[str] = None


class PredictionResponse(BaseModel):
    success: bool
    image_valid: Optional[bool] = None
    status: str
    message: str
    filename: Optional[str] = None
    detected_subject: Optional[str] = None
    validation: Optional[ValidationInfo] = None
    prediction: Optional[DiseasePrediction] = None
    top_predictions: Optional[List[TopPrediction]] = None


class ImageValidationOnlyResponse(BaseModel):
    success: bool
    image_valid: Optional[bool] = None
    status: str
    message: str
    confidence: Optional[float] = None
    detected_subject: Optional[str] = None
    reason: Optional[str] = None