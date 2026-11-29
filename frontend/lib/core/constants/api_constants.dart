import 'backend_config.dart';

class ApiConstants {
  // Default backend for USB debugging: the phone reaches the laptop
  // backend through `adb reverse` on port 8000. A URL saved in Settings
  // still wins over this default (e.g. ngrok link or laptop WiFi IP).
  static const String defaultBackendUrl = 'https://tomatodoc-backend.onrender.com';

  // Dynamic Base URL: saved custom URL first, USB default otherwise.
  static String get baseUrl {
    final custom = BackendConfig.customBaseUrl;
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    return defaultBackendUrl;
  }

  // Endpoint Paths
  static String get predictEndpoint => '$baseUrl/predict/';
  static String get healthEndpoint => '$baseUrl/health';
  static String get sendCodeEndpoint => '$baseUrl/auth/send-code';
  static String get verifyCodeEndpoint => '$baseUrl/auth/verify-code';

  // Request Timeouts
  // Note: receive covers the whole /predict/ round trip, including the
  // backend's Gemini validation stage (up to ~40s when Gemini is slow),
  // so it must be longer than the old 30s.
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 90);

  // First call after the app starts (or after Render idled): the backend
  // can take ~50s to wake up before it even starts working, so the first
  // call gets a longer budget than later calls.
  static const Duration firstCallTimeout = Duration(seconds: 180);

  static const String serverWakingUpMessage =
      'The server is waking up. Please try again in a moment.';
}
