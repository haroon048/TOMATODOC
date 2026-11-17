import os
import numpy as np
import tensorflow as tf # type: ignore
from PIL import Image

# =========================
# PATHS
# =========================

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

PROJECT_ROOT = os.path.abspath(
    os.path.join(BASE_DIR, "..", "..")
)

MODEL_PATH = os.path.join(
    PROJECT_ROOT,
    "Models",
    "best_efficientnet_finetuned.keras"
)

# =========================
# LOAD MODEL
# =========================

print("\nLoading model...")

model = tf.keras.models.load_model(
    MODEL_PATH,
    compile=False
)

print("Model loaded successfully!")

print(f"\nInput Shape: {model.input_shape}")
print(f"Output Shape: {model.output_shape}")

# =========================
# TEST MODEL WITH DUMMY IMAGE
# =========================

print("\nCreating test image...")

# Random image only for checking prediction pipeline
dummy_image = np.random.randint(
    0,
    255,
    (1, 224, 224, 3),
    dtype=np.uint8
)

dummy_image = dummy_image.astype("float32")

print("Running prediction...")

predictions = model.predict(dummy_image, verbose=0)

print("\n==============================")
print("PREDICTION RESULT")
print("==============================")

print("\nRaw Predictions:")

for index, confidence in enumerate(predictions[0]):
    print(f"Class {index}: {confidence:.6f}")

predicted_index = int(np.argmax(predictions[0]))
confidence = float(np.max(predictions[0]))

print("\n==============================")
print(f"Predicted Class Index: {predicted_index}")
print(f"Confidence: {confidence * 100:.2f}%")
print("==============================")