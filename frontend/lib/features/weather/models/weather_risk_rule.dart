class WeatherRiskRule {
  final int classIndex;
  final double? highMinHumidity;
  final double? highMaxHumidity;
  final double? highMinTemp;
  final double? highMaxTemp;
  final bool highRequiresRain;
  final bool highRequiresDry;
  final double? medMinHumidity;
  final double? medMaxHumidity;
  final double? medMinTemp;
  final double? medMaxTemp;
  final bool medRequiresRain;
  final bool medRequiresDry;

  const WeatherRiskRule({
    required this.classIndex,
    this.highMinHumidity,
    this.highMaxHumidity,
    this.highMinTemp,
    this.highMaxTemp,
    this.highRequiresRain = false,
    this.highRequiresDry = false,
    this.medMinHumidity,
    this.medMaxHumidity,
    this.medMinTemp,
    this.medMaxTemp,
    this.medRequiresRain = false,
    this.medRequiresDry = false,
  });
}
