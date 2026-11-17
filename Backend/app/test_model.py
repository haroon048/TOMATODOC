import os
import tensorflow as tf # type: ignore

# Current file location
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

# Project root
PROJECT_ROOT = os.path.abspath(
    os.path.join(BASE_DIR, "..", "..")
)

# Model path
MODEL_PATH = os.path.join(
    PROJECT_ROOT,
    "Models",
    "best_efficientnet_finetuned.keras"
)

print("=" * 50)
print("Loading model...")
print("=" * 50)

print(f"\nModel path:\n{MODEL_PATH}")

# Check model exists
if not os.path.exists(MODEL_PATH):
    print("\n❌ MODEL NOT FOUND!")
    print("Check your folder structure.")
    exit()

# Load model
model = tf.keras.models.load_model(MODEL_PATH)

print("\n✅ MODEL LOADED SUCCESSFULLY!")

print("\n" + "=" * 50)
print("MODEL SUMMARY")
print("=" * 50)

model.summary()

print("\n" + "=" * 50)
print("MODEL INFORMATION")
print("=" * 50)

print(f"\nInput Shape: {model.input_shape}")
print(f"Output Shape: {model.output_shape}")

print("\nTotal Parameters:")
print(model.count_params())

print("\n🎉 MODEL TEST COMPLETED SUCCESSFULLY!")