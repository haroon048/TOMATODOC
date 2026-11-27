import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/data/disease_repository.dart';
import 'package:frontend/features/settings/widgets/backend_status_row.dart';
import 'package:frontend/models/diagnosis_record.dart';
import 'package:frontend/models/prediction_result.dart';

void main() {
  group('M17 history re-localization on display', () {
    test('rebuilding the detail from classIndex localizes the disease name',
        () {
      final record = DiagnosisRecord.fromJson({
        'id': 'r1',
        'imagePath': '',
        'diseaseName': 'Late Blight',
        'confidence': 91.0,
        'severity': 'High',
        'timestamp': DateTime(2026, 11, 27).toIso8601String(),
        'predictionDetail': {
          'class_index': 3,
          'confidence': 91.0,
          'name': 'Late Blight',
        },
        'topPredictions': [],
      });
      expect(record.diseaseName, 'Late Blight');

      for (final lang in ['ur', 'ur_roman', 'sd', 'pa', 'ps']) {
        final localized = PredictionDetail.fromClassIndex(
          classIndex: record.predictionDetail.classIndex,
          confidence: record.confidence,
          langCode: lang,
        );
        final english = DiseaseRepository.getDisease(3, 'en');
        expect(localized.name, isNot(english.displayName),
            reason: '$lang history name still English');
        expect(localized.name,
            DiseaseRepository.getDisease(3, lang).displayName);
        expect(localized.description,
            DiseaseRepository.getDisease(3, lang).description);
      }
    });

    test('unknown class index falls back to Healthy instead of crashing', () {
      final detail = PredictionDetail.fromClassIndex(
        classIndex: 99,
        confidence: 50.0,
        langCode: 'ur',
      );
      expect(detail.name, DiseaseRepository.getDisease(2, 'ur').displayName);
    });
  });

  group('M15 backend waking-up status', () {
    test('BackendStatus has a first-class wakingUp value', () {
      expect(BackendStatus.values.contains(BackendStatus.wakingUp), isTrue);
      expect(BackendStatus.values.contains(BackendStatus.checking), isTrue);
      expect(BackendStatus.values.contains(BackendStatus.connected), isTrue);
      expect(
          BackendStatus.values.contains(BackendStatus.unreachable), isTrue);
    });
  });
}
