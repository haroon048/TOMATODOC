import 'weather_day.dart';

class WeatherForecast {
  final double currentTemp;
  final double currentHumidity;
  final double currentPrecipitation;
  final List<WeatherDay> days;

  const WeatherForecast({
    required this.currentTemp,
    required this.currentHumidity,
    required this.currentPrecipitation,
    required this.days,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final daily = json['daily'];
    if (current is! Map<String, dynamic> || daily is! Map<String, dynamic>) {
      throw const FormatException('Invalid weather response');
    }
    final times = daily['time'];
    final maxTemps = daily['temperature_2m_max'];
    final minTemps = daily['temperature_2m_min'];
    final humidities = daily['relative_humidity_2m_mean'];
    final rains = daily['precipitation_sum'];
    if (times is! List ||
        maxTemps is! List ||
        minTemps is! List ||
        humidities is! List ||
        rains is! List) {
      throw const FormatException('Invalid weather forecast data');
    }
    final count = [
      times.length,
      maxTemps.length,
      minTemps.length,
      humidities.length,
      rains.length,
    ].reduce((a, b) => a < b ? a : b);
    if (count == 0) {
      throw const FormatException('Empty weather forecast data');
    }
    return WeatherForecast(
      currentTemp: _asDouble(current['temperature_2m']),
      currentHumidity: _asDouble(current['relative_humidity_2m']),
      currentPrecipitation: _asDouble(current['precipitation']),
      days: [
        for (var i = 0; i < count; i++)
          WeatherDay(
            date: times[i].toString(),
            tempMax: _asDouble(maxTemps[i]),
            tempMin: _asDouble(minTemps[i]),
            humidityMean: _asDouble(humidities[i]),
            precipitationSum: _asDouble(rains[i]),
          ),
      ],
    );
  }

  static double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    throw const FormatException('Invalid weather value');
  }
}
