import '../models/disease_risk.dart';
import '../models/weather_day.dart';
import '../models/weather_risk_rule.dart';

class WeatherRiskEngine {
  static const List<WeatherRiskRule> rules = [
    WeatherRiskRule(
      classIndex: 0,
      highMinHumidity: 85,
      highMinTemp: 20,
      highMaxTemp: 30,
      highRequiresRain: true,
      medMinHumidity: 75,
      medMinTemp: 18,
      medMaxTemp: 32,
    ),
    WeatherRiskRule(
      classIndex: 1,
      highMinHumidity: 80,
      highMinTemp: 24,
      highMaxTemp: 30,
      highRequiresRain: true,
      medMinHumidity: 70,
      medMinTemp: 20,
      medMaxTemp: 32,
    ),
    WeatherRiskRule(classIndex: 2),
    WeatherRiskRule(
      classIndex: 3,
      highMinHumidity: 90,
      highMinTemp: 10,
      highMaxTemp: 25,
      highRequiresRain: true,
      medMinHumidity: 85,
      medMinTemp: 10,
      medMaxTemp: 25,
    ),
    WeatherRiskRule(
      classIndex: 4,
      highMinHumidity: 86,
      highMinTemp: 20,
      highMaxTemp: 25,
      medMinHumidity: 80,
      medMinTemp: 18,
      medMaxTemp: 28,
    ),
    WeatherRiskRule(
      classIndex: 5,
      highMinHumidity: 60,
      highMaxHumidity: 85,
      highMinTemp: 20,
      highMaxTemp: 27,
      highRequiresDry: true,
      medMinHumidity: 50,
      medMinTemp: 18,
      medMaxTemp: 30,
    ),
    WeatherRiskRule(
      classIndex: 6,
      highMinHumidity: 85,
      highMinTemp: 20,
      highMaxTemp: 25,
      highRequiresRain: true,
      medMinHumidity: 75,
      medMinTemp: 15,
      medMaxTemp: 27,
      medRequiresRain: true,
    ),
    WeatherRiskRule(
      classIndex: 7,
      highMaxHumidity: 50,
      highMinTemp: 30,
      highMaxTemp: 50,
      medMaxHumidity: 60,
      medMinTemp: 28,
      medMaxTemp: 50,
    ),
    WeatherRiskRule(
      classIndex: 8,
      highMinHumidity: 85,
      highMinTemp: 25,
      highMaxTemp: 30,
      highRequiresRain: true,
      medMinHumidity: 75,
      medMinTemp: 20,
      medMaxTemp: 32,
    ),
    WeatherRiskRule(
      classIndex: 9,
      medMinTemp: 30,
      medMaxTemp: 50,
      medMaxHumidity: 60,
    ),
    WeatherRiskRule(
      classIndex: 10,
      highMaxHumidity: 65,
      highMinTemp: 28,
      highMaxTemp: 50,
      medMinTemp: 25,
      medMaxTemp: 50,
    ),
  ];

  static RiskLevel evaluate(WeatherRiskRule rule, WeatherDay day) {
    if (_matches(
      day,
      minHumidity: rule.highMinHumidity,
      maxHumidity: rule.highMaxHumidity,
      minTemp: rule.highMinTemp,
      maxTemp: rule.highMaxTemp,
      requiresRain: rule.highRequiresRain,
      requiresDry: rule.highRequiresDry,
    )) {
      return RiskLevel.high;
    }
    if (_matches(
      day,
      minHumidity: rule.medMinHumidity,
      maxHumidity: rule.medMaxHumidity,
      minTemp: rule.medMinTemp,
      maxTemp: rule.medMaxTemp,
      requiresRain: rule.medRequiresRain,
      requiresDry: rule.medRequiresDry,
    )) {
      return RiskLevel.medium;
    }
    return RiskLevel.low;
  }

  static bool _matches(
    WeatherDay day, {
    double? minHumidity,
    double? maxHumidity,
    double? minTemp,
    double? maxTemp,
    bool requiresRain = false,
    bool requiresDry = false,
  }) {
    if (minHumidity == null &&
        maxHumidity == null &&
        minTemp == null &&
        maxTemp == null &&
        !requiresRain &&
        !requiresDry) {
      return false;
    }
    if (minHumidity != null && day.humidityMean < minHumidity) return false;
    if (maxHumidity != null && day.humidityMean > maxHumidity) return false;
    if (minTemp != null && day.meanTemp < minTemp) return false;
    if (maxTemp != null && day.meanTemp > maxTemp) return false;
    if (requiresRain && day.precipitationSum <= 0) return false;
    if (requiresDry && day.precipitationSum > 0) return false;
    return true;
  }

  static List<DiseaseRisk> evaluateDay(WeatherDay day) {
    return [
      for (final rule in rules)
        DiseaseRisk(
          classIndex: rule.classIndex,
          level: evaluate(rule, day),
          date: day.date,
          temperatureC: day.meanTemp,
          humidity: day.humidityMean,
          precipitationMm: day.precipitationSum,
        ),
    ];
  }

  static List<DiseaseRisk> worstAcrossDays(List<WeatherDay> days) {
    final Map<int, DiseaseRisk> worst = {};
    for (final day in days) {
      for (final risk in evaluateDay(day)) {
        final existing = worst[risk.classIndex];
        if (existing == null || _rank(risk.level) > _rank(existing.level)) {
          worst[risk.classIndex] = risk;
        }
      }
    }
    final result = worst.values.toList();
    result.sort((a, b) => _rank(b.level).compareTo(_rank(a.level)));
    return result;
  }

  static int _rank(RiskLevel level) {
    return switch (level) {
      RiskLevel.low => 0,
      RiskLevel.medium => 1,
      RiskLevel.high => 2,
    };
  }
}
