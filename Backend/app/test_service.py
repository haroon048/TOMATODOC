from app.services.model_service import model_service

print("\n" + "=" * 50)
print("MODEL SERVICE TEST")
print("=" * 50)

print("\nModel successfully imported!")

if model_service.model is None:
    print("\nModel is NOT loaded (TensorFlow or model file missing).")
    print("Predictions are unavailable until the model loads.")
else:
    print(f"\nModel Input Shape: {model_service.model.input_shape}")
    print(f"Model Output Shape: {model_service.model.output_shape}")

print("\nMODEL SERVICE CHECK COMPLETE!")
