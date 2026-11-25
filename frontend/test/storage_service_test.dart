import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/diagnosis_record.dart';
import 'package:frontend/models/prediction_result.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

DiagnosisRecord testRecord(String id) => DiagnosisRecord(
      id: id,
      imagePath: '',
      diseaseName: 'Early Blight',
      confidence: 92.5,
      severity: 'High',
      timestamp: DateTime(2026, 11, 25, 12, 0),
      predictionDetail: PredictionDetail(
        name: 'Early Blight',
        confidence: 92.5,
        confidenceStatus: 'High',
        confidenceMessage: '',
        classIndex: 1,
        severity: 'High',
        description: 'Test description',
        symptoms: const ['spots'],
        recommendations: const ['spray'],
        prevention: const ['rotate crops'],
      ),
      topPredictions: const [],
    );

void main() {
  group('StorageService local history (no Firebase user)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('saves and reads a record locally', () async {
      final service = StorageService();
      await service.saveDiagnosisRecord(testRecord('test-1'));
      final records = await service.getDiagnosisRecords();
      expect(records.length, 1);
      expect(records.first.id, 'test-1');
      expect(records.first.diseaseName, 'Early Blight');
    });

    test('delete removes the record locally', () async {
      final service = StorageService();
      await service.saveDiagnosisRecord(testRecord('test-1'));
      await service.saveDiagnosisRecord(testRecord('test-2'));
      await service.deleteDiagnosisRecord('test-1');
      final records = await service.getDiagnosisRecords();
      expect(records.length, 1);
      expect(records.first.id, 'test-2');
    });

    test('clearHistory empties local history', () async {
      final service = StorageService();
      await service.saveDiagnosisRecord(testRecord('test-1'));
      await service.clearHistory();
      final records = await service.getDiagnosisRecords();
      expect(records, isEmpty);
    });
  });
}
