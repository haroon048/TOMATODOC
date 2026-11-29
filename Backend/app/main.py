from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.core.config import settings
from app.services.model_service import model_service
from app.api.routes.prediction import router as prediction_router
from app.api.routes.chat import router as chat_router
from app.api.routes.auth import router as auth_router


app = FastAPI(
    title="TomatoDoc AI API",
    description="AI-powered Tomato Disease Detection API",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(prediction_router)
app.include_router(chat_router)
app.include_router(auth_router)


@app.get("/")
def root():
    return {
        "message": "TomatoDoc AI Backend is Running 🚀"
    }


@app.get("/health")
def health_check():
    model_loaded = model_service.model is not None
    body = {
        "status": "healthy" if model_loaded else "degraded",
        "model_loaded": model_loaded,
        "gemini_configured": bool(settings.GEMINI_API_KEY),
    }
    if model_loaded:
        body["input_shape"] = str(model_service.model.input_shape)
        body["output_shape"] = str(model_service.model.output_shape)
    return JSONResponse(
        content=body,
        status_code=200 if model_loaded else 503,
    )
