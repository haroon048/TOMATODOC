from fastapi import FastAPI

from fastapi.middleware.cors import CORSMiddleware # type: ignore

from app.services.model_service import model_service
from app.api.routes.prediction import router as prediction_router
from app.api.routes.chat import router as chat_router


app = FastAPI(
    title="TomatoDoc AI API",
    description="AI-powered Tomato Disease Detection API",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(prediction_router)
app.include_router(chat_router)


@app.get("/")
def root():
    return {
        "message": "TomatoDoc AI Backend is Running 🚀"
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "model_loaded": model_service.model is not None,
        "input_shape": str(model_service.model.input_shape) if model_service.model is not None else "(1, 224, 224, 3)",
        "output_shape": str(model_service.model.output_shape) if model_service.model is not None else "(1, 11)"
    }