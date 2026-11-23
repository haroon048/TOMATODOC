import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'backend_config.dart';

class ApiConstants {
  // Dynamic Base URL based on platform.
  // If the user saved a custom backend URL in Settings (real phone +
  // laptop on the same WiFi), that URL wins over the platform default.
  static String get baseUrl {
    final custom = BackendConfig.customBaseUrl;
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000'; // Android emulator mapping to host
      }
    } catch (_) {}
    return 'http://127.0.0.1:8000'; // Windows / Desktop / Web default
  }

  // Endpoint Paths
  static String get predictEndpoint => '$baseUrl/predict/';
  static String get healthEndpoint => '$baseUrl/health';

  // Request Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
