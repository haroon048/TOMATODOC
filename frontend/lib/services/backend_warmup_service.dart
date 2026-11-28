import 'dart:async';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../core/network/direct_http_client.dart';

class BackendWarmupService {
  final http.Client Function() _clientFactory;
  DateTime? _lastWarmup;
  bool _inFlight = false;

  static const Duration cooldown = Duration(minutes: 5);
  static const Duration _requestTimeout = Duration(seconds: 10);

  static final BackendWarmupService instance = BackendWarmupService();

  BackendWarmupService({http.Client Function()? clientFactory})
      : _clientFactory = clientFactory ?? DirectHttpClient.create;

  Future<void> warmUp() async {
    final now = DateTime.now();
    if (_inFlight) return;
    if (_lastWarmup != null && now.difference(_lastWarmup!) < cooldown) return;
    _lastWarmup = now;
    _inFlight = true;
    try {
      final client = _clientFactory();
      try {
        await client
            .get(Uri.parse(ApiConstants.healthEndpoint))
            .timeout(_requestTimeout);
      } finally {
        client.close();
      }
    } catch (_) {
    } finally {
      _inFlight = false;
    }
  }
}
