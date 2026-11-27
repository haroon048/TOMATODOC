import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Custom backend (laptop) URL saved from Settings.
/// When empty, ApiConstants falls back to the cloud default
/// (the Render backend URL).
class BackendConfig {
  static const String _key = 'backend_url';

  static String? customBaseUrl;

  static bool get isCustomUrlSet =>
      customBaseUrl != null && customBaseUrl!.isNotEmpty;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null && saved.trim().isNotEmpty) {
      customBaseUrl = saved.trim();
    }
  }

  static Future<void> save(String url) async {
    customBaseUrl = url.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, customBaseUrl!);
  }

  static Future<void> clear() async {
    customBaseUrl = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static String normalize(String input) {
    var url = input.trim();
    if (url.isEmpty) return url;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    return url.replaceAll(RegExp(r'/+$'), '');
  }

  static bool isValidUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    if (uri.host.isEmpty) return false;
    return true;
  }

  static bool isPrivateNetworkUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final host = uri.host;
    if (host == 'localhost' || host.startsWith('192.168.')) return true;
    if (host.startsWith('10.')) return true;
    final match = RegExp(r'^172\.(1[6-9]|2[0-9]|3[01])\.').firstMatch(host);
    return match != null;
  }

  static Future<bool> healthCheck(
    String url, {
    Duration timeout = const Duration(seconds: 60),
    http.Client? client,
  }) async {
    final ownedClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final uri = Uri.parse(url).replace(path: '/health');
      final response = await httpClient.get(uri).timeout(timeout);
      if (response.statusCode != 200) return false;
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body.containsKey('model_loaded')) {
          return body['model_loaded'] == true;
        }
      } catch (_) {}
      return true;
    } on TimeoutException {
      return false;
    } catch (_) {
      return false;
    } finally {
      if (ownedClient) httpClient.close();
    }
  }
}
