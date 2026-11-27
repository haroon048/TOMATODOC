import io
from unittest.mock import patch

from fastapi.testclient import TestClient
from PIL import Image

from app.api.routes import prediction as prediction_routes
from app.main import app
from app.services.image_validation_service import ValidationResult
from app.services.model_service import model_service

client = TestClient(app)


def _png_bytes():
    buf = io.BytesIO()
    Image.new("RGB", (100, 100), "green").save(buf, format="PNG")
    return buf.getvalue()


def test_health_shape_model_unavailable():
    response = client.get("/health")
    body = response.json()
    assert response.status_code == 503
    assert body["status"] == "degraded"
    assert body["model_loaded"] is False
    assert isinstance(body["gemini_configured"], bool)
    assert "input_shape" not in body
    assert "output_shape" not in body


def test_predict_model_unavailable_returns_503():
    valid = ValidationResult(
        is_valid=True,
        status="valid_image",
        message="Tomato image verified successfully.",
        confidence=0.95,
        detected_subject="tomato leaf",
    )
    with patch.object(
        prediction_routes.image_validation_service,
        "validate_image",
        return_value=valid,
    ):
        response = client.post(
            "/predict/",
            files={"file": ("leaf.png", _png_bytes(), "image/png")},
        )
    body = response.json()
    assert response.status_code == 503
    assert body["success"] is False
    assert body["status"] == "model_unavailable"


def test_predict_rejects_disallowed_extension():
    response = client.post(
        "/predict/",
        files={"file": ("leaf.txt", b"not an image", "text/plain")},
    )
    assert response.status_code == 400


def test_model_service_predict_raises_without_model():
    if model_service.model is not None:
        return
    try:
        model_service.predict("does-not-matter.png")
    except RuntimeError as exc:
        assert "unavailable" in str(exc).lower()
    else:
        raise AssertionError("predict() did not raise with no model loaded")
