import 'backend_config.dart';

class ApiConstants {
  // Deployed backend (Hugging Face Spaces, free). The app connects to this
  // automatically — no URL typing needed in Settings. A URL saved in
  // Settings still wins over this default (e.g. laptop backend on WiFi).
  static const String deployedBackendUrl =
      'https://haroon048-tomatodoc-backend.hf.space';

  // Dynamic Base URL: saved custom URL first, deployed backend by default.
  static String get baseUrl {
    final custom = BackendConfig.customBaseUrl;
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    return deployedBackendUrl;
  }

  // Endpoint Paths
  static String get predictEndpoint => '$baseUrl/predict/';
  static String get healthEndpoint => '$baseUrl/health';

  // Request Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
