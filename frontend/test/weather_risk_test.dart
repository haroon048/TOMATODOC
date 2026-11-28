import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/translations/en.dart';
import 'package:frontend/features/weather/models/disease_risk.dart';
import 'package:frontend/features/weather/models/weather_day.dart';
import 'package:frontend/features/weather/models/weather_forecast.dart';
import 'package:frontend/features/weather/models/weather_risk_summary.dart';
import 'package:frontend/features/weather/services/weather_location_service.dart';
import 'package:frontend/features/weather/utils/weather_risk_engine.dart';

const WeatherDay blightDay = WeatherDay(
  date: '2026-11-28',
  tempMax: 22,
  tempMin: 18,
  humidityMean: 92,
  precipitationSum: 5,
);

const WeatherDay mildDay = WeatherDay(
  date: '2026-11-28',
  tempMax: 26,
  tempMin: 22,
  humidityMean: 82,
  precipitationSum: 0,
);

const WeatherDay dryHotDay = WeatherDay(
  date: '2026-11-28',
  tempMax: 34,
  tempMin: 30,
  humidityMean: 40,
  precipitationSum: 0,
);

const WeatherDay dryMildDay = WeatherDay(
  date: '2026-11-28',
  tempMax: 24,
  tempMin: 20,
  humidityMean: 55,
  precipitationSum: 0,
);

RiskLevel levelFor(int classIndex, WeatherDay day) {
  final rule = WeatherRiskEngine.rules.firstWhere(
    (r) => r.classIndex == classIndex,
  );
  return WeatherRiskEngine.evaluate(rule, day);
}

void main() {
  group('WeatherRiskEngine rules cover all 11 diseases', () {
    test('one rule per class index 0-10', () {
      final indices = WeatherRiskEngine.rules
          .map((r) => r.classIndex)
          .toList()
        ..sort();
      expect(indices, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    });
  });

  group('WeatherRiskEngine Late Blight (class 3)', () {
    test('High when humidity >= 90, temp 10-25C with rain', () {
      expect(levelFor(3, blightDay), RiskLevel.high);
    });

    test('Medium when very humid and cool but no rain', () {
      const day = WeatherDay(
        date: '2026-11-28',
        tempMax: 22,
        tempMin: 18,
        humidityMean: 87,
        precipitationSum: 0,
      );
      expect(levelFor(3, day), RiskLevel.medium);
    });

    test('Low in hot dry weather', () {
      expect(levelFor(3, dryHotDay), RiskLevel.low);
    });
  });

  group('WeatherRiskEngine Leaf Mold (class 4)', () {
    test('High when humidity > 85 and temp 20-25C', () {
      const day = WeatherDay(
        date: '2026-11-28',
        tempMax: 24,
        tempMin: 20,
        humidityMean: 90,
        precipitationSum: 0,
      );
      expect(levelFor(4, day), RiskLevel.high);
    });

    test('Medium when humidity 80-85 and temp 18-28C', () {
      expect(levelFor(4, mildDay), RiskLevel.medium);
    });

    test('Low in dry mild weather', () {
      expect(levelFor(4, dryMildDay), RiskLevel.low);
    });
  });

  group('WeatherRiskEngine other diseases', () {
    test('Healthy (class 2) is always Low', () {
      expect(levelFor(2, blightDay), RiskLevel.low);
      expect(levelFor(2, dryHotDay), RiskLevel.low);
    });

    test('Spider Mites (class 7) High in hot dry weather', () {
      expect(levelFor(7, dryHotDay), RiskLevel.high);
      expect(levelFor(7, blightDay), RiskLevel.low);
    });

    test('Powdery Mildew (class 5) High in warm dry weather', () {
      expect(levelFor(5, mildDay), RiskLevel.high);
      expect(levelFor(5, blightDay), RiskLevel.medium);
    });

    test('TYLCV (class 10) High in hot dry weather', () {
      expect(levelFor(10, dryHotDay), RiskLevel.high);
      expect(levelFor(10, dryMildDay), RiskLevel.low);
    });

    test('Mosaic Virus (class 9) never High, Medium only in heat', () {
      expect(levelFor(9, blightDay), RiskLevel.low);
      expect(levelFor(9, dryHotDay), RiskLevel.medium);
    });

    test('Bacterial Spot (class 0) High in wet warm weather', () {
      expect(levelFor(0, blightDay), RiskLevel.high);
      expect(levelFor(0, dryMildDay), RiskLevel.low);
    });

    test('Septoria (class 6) High in wet weather, Medium with rain', () {
      expect(levelFor(6, blightDay), RiskLevel.high);
      const rainyMild = WeatherDay(
        date: '2026-11-28',
        tempMax: 24,
        tempMin: 20,
        humidityMean: 78,
        precipitationSum: 3,
      );
      expect(levelFor(6, rainyMild), RiskLevel.medium);
    });

    test('Early Blight (class 1) and Target Spot (class 8) rise with wet warmth', () {
      expect(levelFor(1, blightDay), RiskLevel.medium);
      expect(levelFor(8, blightDay), RiskLevel.medium);
      expect(levelFor(1, dryMildDay), RiskLevel.low);
      expect(levelFor(8, dryMildDay), RiskLevel.low);
    });
  });

  group('WeatherRiskEngine.worstAcrossDays', () {
    test('worst risk wins and carries its driving values', () {
      final risks = WeatherRiskEngine.worstAcrossDays([
        dryMildDay,
        blightDay,
      ]);
      expect(risks.length, 11);
      final lateBlight = risks.firstWhere((r) => r.classIndex == 3);
      expect(lateBlight.level, RiskLevel.high);
      expect(lateBlight.date, '2026-11-28');
      expect(lateBlight.humidity, 92);
      expect(lateBlight.precipitationMm, 5);
      expect(lateBlight.temperatureC, 20);
      expect(risks.first.level, RiskLevel.high);
    });

    test('no High risks when every day is dry and mild', () {
      final risks = WeatherRiskEngine.worstAcrossDays([
        dryMildDay,
        dryMildDay,
      ]);
      expect(risks.any((r) => r.level == RiskLevel.high), isFalse);
      final lateBlight = risks.firstWhere((r) => r.classIndex == 3);
      expect(lateBlight.level, RiskLevel.low);
    });
  });

  group('WeatherForecast.fromJson', () {
    test('parses current and 3 daily entries from a fixed sample', () {
      final forecast = WeatherForecast.fromJson({
        'current': {
          'temperature_2m': 24.5,
          'relative_humidity_2m': 78,
          'precipitation': 0.0,
        },
        'daily': {
          'time': ['2026-11-28', '2026-11-29', '2026-11-30'],
          'temperature_2m_max': [26, 25, 24],
          'temperature_2m_min': [18, 17, 16],
          'relative_humidity_2m_mean': [80, 88, 92],
          'precipitation_sum': [0, 2.5, 6],
        },
      });
      expect(forecast.currentTemp, 24.5);
      expect(forecast.currentHumidity, 78);
      expect(forecast.currentPrecipitation, 0);
      expect(forecast.days.length, 3);
      expect(forecast.days[2].date, '2026-11-30');
      expect(forecast.days[2].tempMax, 24);
      expect(forecast.days[2].tempMin, 16);
      expect(forecast.days[2].humidityMean, 92);
      expect(forecast.days[2].precipitationSum, 6);
      expect(forecast.days[2].meanTemp, 20);
    });

    test('throws FormatException on missing current or daily', () {
      expect(() => WeatherForecast.fromJson({}), throwsFormatException);
      expect(
        () => WeatherForecast.fromJson({
          'current': {'temperature_2m': 20},
          'daily': {},
        }),
        throwsFormatException,
      );
    });
  });

  group('WeatherLocationService.parseManual', () {
    test('accepts valid latitude and longitude', () {
      final parsed = WeatherLocationService.parseManual('30.1', '70.5');
      expect(parsed, isNotNull);
      expect(parsed!.latitude, 30.1);
      expect(parsed.longitude, 70.5);
    });

    test('accepts boundary values', () {
      expect(
        WeatherLocationService.parseManual('-90', '-180'),
        isNotNull,
      );
      expect(
        WeatherLocationService.parseManual('90', '180'),
        isNotNull,
      );
    });

    test('rejects out-of-range latitude and longitude', () {
      expect(WeatherLocationService.parseManual('91', '70'), isNull);
      expect(WeatherLocationService.parseManual('-91', '70'), isNull);
      expect(WeatherLocationService.parseManual('30', '181'), isNull);
      expect(WeatherLocationService.parseManual('30', '-181'), isNull);
    });

    test('rejects non-numeric and empty input', () {
      expect(WeatherLocationService.parseManual('abc', '70'), isNull);
      expect(WeatherLocationService.parseManual('30', ''), isNull);
      expect(WeatherLocationService.parseManual('', ''), isNull);
    });
  });

  group('WeatherRiskSummary', () {
    test('round-trips through JSON', () {
      const summary = WeatherRiskSummary(
        highRiskClassIndices: [3, 4],
        date: '2026-11-28',
        latitude: 30.1,
        longitude: 70.5,
      );
      final restored = WeatherRiskSummary.fromJson(summary.toJson());
      expect(restored.highRiskClassIndices, [3, 4]);
      expect(restored.date, '2026-11-28');
      expect(restored.latitude, 30.1);
      expect(restored.longitude, 70.5);
    });

    test('missing indices default to empty', () {
      final restored = WeatherRiskSummary.fromJson({'date': '2026-11-28'});
      expect(restored.highRiskClassIndices, isEmpty);
      expect(restored.latitude, isNull);
    });
  });

  group('Weather localization keys', () {
    test('every weather key exists in English', () {
      const keys = [
        'weather_title',
        'weather_subtitle',
        'weather_current',
        'weather_forecast_title',
        'weather_disease_risk_title',
        'weather_refresh',
        'weather_loading',
        'weather_error',
        'weather_location',
        'weather_change_location',
        'weather_use_device_location',
        'weather_manual_location_title',
        'weather_latitude',
        'weather_longitude',
        'weather_save_location',
        'weather_invalid_location',
        'weather_location_unavailable',
        'weather_no_data',
        'weather_risk_low',
        'weather_risk_medium',
        'weather_risk_high',
        'weather_high_risk_notice',
        'weather_no_high_risk',
        'weather_temp',
        'weather_humidity',
        'weather_rain',
      ];
      for (final key in keys) {
        expect(enTranslations[key], isNotNull, reason: key);
        expect(enTranslations[key], isNotEmpty, reason: key);
      }
    });
  });
}
