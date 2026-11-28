import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_risk_summary.dart';

class WeatherRiskStore {
  static const String _summaryKey = 'weather_last_risk_summary';

  Future<void> saveSummary(WeatherRiskSummary summary) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_summaryKey, json.encode(summary.toJson()));
  }

  Future<WeatherRiskSummary?> loadSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_summaryKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return WeatherRiskSummary.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }
}
