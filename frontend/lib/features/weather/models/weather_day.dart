class WeatherDay {
  final String date;
  final double tempMax;
  final double tempMin;
  final double humidityMean;
  final double precipitationSum;

  const WeatherDay({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.humidityMean,
    required this.precipitationSum,
  });

  double get meanTemp => (tempMax + tempMin) / 2;
}
