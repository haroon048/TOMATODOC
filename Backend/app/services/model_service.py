import os

os.environ.setdefault("TF_NUM_INTRAOP_THREADS", "1")
os.environ.setdefault("TF_NUM_INTEROP_THREADS", "1")

import numpy as np
from PIL import Image

try:
    import tensorflow as tf
    HAS_TF = True
except ImportError:
    HAS_TF = False
    tf = None
    print("[ERROR] TensorFlow is not installed. Model predictions are unavailable.")


class ModelService:

    def __init__(self):

        BASE_DIR = os.path.dirname(
            os.path.abspath(__file__)
        )

        PROJECT_ROOT = os.path.abspath(
            os.path.join(BASE_DIR, "..", "..", "..")
        )

        self.model_path = os.path.join(
            PROJECT_ROOT,
            "Models",
            "best_efficientnet_finetuned.keras"
        )

        self.model = None

        if not HAS_TF:
            print("[ERROR] Model unavailable: TensorFlow is not installed.")
        elif not os.path.exists(self.model_path):
            print(f"[ERROR] Model file not found: {self.model_path}. Model predictions are unavailable.")
        else:
            try:
                print("\nLoading AI model...")
                self.model = tf.keras.models.load_model(
                    self.model_path,
                    compile=False
                )
                print("[OK] AI Model Loaded Successfully!")
            except Exception as e:
                print(f"[ERROR] Failed to load model file: {e}. Model predictions are unavailable.")

    def predict(self, image_path):
        if self.model is None:
            raise RuntimeError("Model unavailable: no model is loaded.")

        image = Image.open(image_path)
        image = image.convert("RGB")
        image = image.resize((224, 224))
        image_array = np.array(image)

        image_array = np.expand_dims(image_array, axis=0).astype("float32")
        predictions = self.model.predict(image_array, verbose=0)[0]

        sorted_indices = np.argsort(predictions)[::-1]
        top_3_indices = sorted_indices[:3]

        top_predictions = []
        for index in top_3_indices:
            top_predictions.append({
                "class_index": int(index),
                "confidence": round(float(predictions[index]) * 100, 2)
            })

        return {
            "class_index": int(top_predictions[0]["class_index"]),
            "confidence": float(top_predictions[0]["confidence"]),
            "top_predictions": top_predictions
        }


model_service = ModelService()
