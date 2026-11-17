import 'package:shared_preferences/shared_preferences.dart';

/// Custom backend (laptop) URL saved from Settings.
/// When empty, ApiConstants falls back to the platform default
/// (emulator 10.0.2.2 / localhost).
class BackendConfig {
  static const String _key = 'backend_url';

  static String? customBaseUrl;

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
}
