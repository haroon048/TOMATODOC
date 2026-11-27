import 'dart:convert';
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
  group('M13 deletion tombstones', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('deleting a record persists its id as a tombstone', () async {
      final service = StorageService();
      await service.saveDiagnosisRecord(testRecord('gone-1'));
      await service.deleteDiagnosisRecord('gone-1');
      final prefs = await SharedPreferences.getInstance();
      final stored =
          prefs.getString(StorageService.deletedIdsKeyForUser(null));
      expect(stored, isNotNull);
      expect(json.decode(stored!) as List, contains('gone-1'));
    });

    test('a tombstoned record never comes back on reload', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        StorageService.historyKeyForUser(null),
        json.encode([testRecord('gone-1').toJson()]),
      );
      await prefs.setString(
        StorageService.deletedIdsKeyForUser(null),
        json.encode(['gone-1']),
      );
      final service = StorageService();
      final records = await service.getDiagnosisRecords();
      expect(records, isEmpty);
      final stored = prefs.getString(StorageService.historyKeyForUser(null));
      expect(json.decode(stored!) as List, isEmpty);
    });

    test('clearHistory tombstones every cleared id', () async {
      final service = StorageService();
      await service.saveDiagnosisRecord(testRecord('c-1'));
      await service.saveDiagnosisRecord(testRecord('c-2'));
      await service.clearHistory();
      final prefs = await SharedPreferences.getInstance();
      final stored =
          prefs.getString(StorageService.deletedIdsKeyForUser(null));
      expect(stored, isNotNull);
      final ids = json.decode(stored!) as List;
      expect(ids, containsAll(['c-1', 'c-2']));
      expect(await service.getDiagnosisRecords(), isEmpty);
    });

    test('re-saving a deleted id clears its tombstone', () async {
      final service = StorageService();
      await service.saveDiagnosisRecord(testRecord('back-1'));
      await service.deleteDiagnosisRecord('back-1');
      await service.saveDiagnosisRecord(testRecord('back-1'));
      final prefs = await SharedPreferences.getInstance();
      final stored =
          prefs.getString(StorageService.deletedIdsKeyForUser(null));
      final ids = stored == null ? <dynamic>[] : json.decode(stored) as List;
      expect(ids, isNot(contains('back-1')));
      final records = await service.getDiagnosisRecords();
      expect(records.map((r) => r.id), ['back-1']);
    });
  });
}
