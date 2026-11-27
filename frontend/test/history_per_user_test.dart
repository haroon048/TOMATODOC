import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/history/providers/history_provider.dart';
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
  group('C1 per-user diagnosis history', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('history keys differ per user and for guest', () {
      final keyA = StorageService.historyKeyForUser('uid-a');
      final keyB = StorageService.historyKeyForUser('uid-b');
      final keyGuest = StorageService.historyKeyForUser(null);
      expect(keyA, isNot(keyB));
      expect(keyA, isNot(keyGuest));
      expect(keyB, isNot(keyGuest));
      expect(keyA, contains('uid-a'));
      expect(keyGuest, contains('guest'));
    });

    test('guest save uses the guest key and never the legacy shared key',
        () async {
      final service = StorageService();
      await service.saveDiagnosisRecord(testRecord('guest-1'));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('diagnosis_history'), isNull);
      final stored = prefs.getString(StorageService.historyKeyForUser(null));
      expect(stored, isNotNull);
      expect(stored, contains('guest-1'));
    });

    test('one user key never exposes another user key records', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        StorageService.historyKeyForUser('uid-a'),
        json.encode([testRecord('a-1').toJson()]),
      );
      await prefs.setString(
        StorageService.historyKeyForUser('uid-b'),
        json.encode([testRecord('b-1').toJson()]),
      );
      final service = StorageService();
      final asGuest = await service.getDiagnosisRecords();
      expect(asGuest, isEmpty);
    });

    test('switching accounts clears the previous user view', () async {
      final service = StorageService();
      await service.saveDiagnosisRecord(testRecord('guest-1'));
      final authChanges = StreamController<String?>();
      addTearDown(authChanges.close);
      final notifier = HistoryNotifier(
        service,
        authStateChanges: authChanges.stream,
      );
      addTearDown(notifier.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(notifier.records.map((r) => r.id), ['guest-1']);
      authChanges.add('uid-b');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(notifier.records, isEmpty);
      authChanges.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(notifier.records.map((r) => r.id), ['guest-1']);
    });
  });
}
