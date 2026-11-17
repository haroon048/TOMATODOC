from services.model_service import model_service

print("\n" + "=" * 50)
print("MODEL SERVICE TEST")
print("=" * 50)

print("\nModel successfully imported!")

print(f"\nModel Input Shape: {model_service.model.input_shape}")
print(f"Model Output Shape: {model_service.model.output_shape}")

print("\n✅ MODEL SERVICE WORKING SUCCESSFULLY!")