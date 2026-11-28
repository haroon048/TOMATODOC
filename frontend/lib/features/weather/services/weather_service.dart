import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_forecast.dart';

class WeatherService {
  final http.Client? _injectedClient;

  WeatherService({http.Client? client}) : _injectedClient = client;

  Future<WeatherForecast> fetchWeather(double latitude, double longitude) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current': 'temperature_2m,relative_humidity_2m,precipitation',
      'daily':
          'temperature_2m_max,temperature_2m_min,relative_humidity_2m_mean,precipitation_sum',
      'forecast_days': '3',
      'timezone': 'auto',
    });
    final client = _injectedClient ?? http.Client();
    try {
      final response = await client
          .get(uri)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception(
          'Weather request failed (${response.statusCode})',
        );
      }
      final decoded = json.decode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid weather response');
      }
      return WeatherForecast.fromJson(decoded);
    } on TimeoutException {
      throw Exception('Weather request timed out');
    } finally {
      if (_injectedClient == null) client.close();
    }
  }
}
