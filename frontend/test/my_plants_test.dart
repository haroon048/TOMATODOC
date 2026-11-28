import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/plants/providers/plants_provider.dart';
import 'package:frontend/models/diagnosis_record.dart';
import 'package:frontend/models/plant.dart';
import 'package:frontend/models/plant_reminder.dart';
import 'package:frontend/models/prediction_result.dart';
import 'package:frontend/services/plant_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

DiagnosisRecord recordFor({
  required String id,
  required int classIndex,
  required String diseaseName,
  required double confidence,
  required DateTime timestamp,
}) =>
    DiagnosisRecord(
      id: id,
      imagePath: '',
      diseaseName: diseaseName,
      confidence: confidence,
      severity: 'High',
      timestamp: timestamp,
      predictionDetail: PredictionDetail(
        name: diseaseName,
        confidence: confidence,
        confidenceStatus: 'High',
        confidenceMessage: '',
        classIndex: classIndex,
        severity: 'High',
        description: 'Test description',
        symptoms: const ['spots'],
        recommendations: const ['spray'],
        prevention: const ['rotate crops'],
      ),
      topPredictions: const [],
    );

void main() {
  group('My Plants models', () {
    test('Plant JSON round-trips', () {
      final plant = Plant(
        id: 'p-1',
        name: 'Tomato Plant 1',
        createdAt: DateTime(2026, 11, 28, 10, 0),
        scanIds: const ['s-1', 's-2'],
      );
      final restored = Plant.fromJson(plant.toJson());
      expect(restored.id, 'p-1');
      expect(restored.name, 'Tomato Plant 1');
      expect(restored.createdAt, DateTime(2026, 11, 28, 10, 0));
      expect(restored.scanIds, ['s-1', 's-2']);
    });

    test('Plant fromJson is backward compatible with missing fields', () {
      final plant = Plant.fromJson({});
      expect(plant.id, '');
      expect(plant.name, '');
      expect(plant.scanIds, isEmpty);
    });

    test('PlantReminder due dates are computed from fixed dates', () {
      final from = DateTime(2026, 11, 28, 10, 0);
      expect(
        PlantReminder.dueDateFor(from, 3),
        DateTime(2026, 12, 1, 10, 0),
      );
      expect(
        PlantReminder.dueDateFor(from, 7),
        DateTime(2026, 12, 5, 10, 0),
      );
      expect(
        PlantReminder.dueDateFor(from, 14),
        DateTime(2026, 12, 12, 10, 0),
      );
    });

    test('PlantReminder JSON round-trips and notification id is stable', () {
      final reminder = PlantReminder(
        id: '1790000000000',
        plantId: 'p-1',
        recordId: 's-1',
        dueDate: DateTime(2026, 12, 5, 10, 0),
        note: 'Early Blight',
        createdAt: DateTime(2026, 11, 28, 10, 0),
      );
      final restored = PlantReminder.fromJson(reminder.toJson());
      expect(restored.plantId, 'p-1');
      expect(restored.recordId, 's-1');
      expect(restored.note, 'Early Blight');
      expect(restored.dueDate, DateTime(2026, 12, 5, 10, 0));
      expect(reminder.notificationId, restored.notificationId);
      expect(reminder.notificationId, greaterThanOrEqualTo(0));
    });

    test('linkedRecords returns newest first', () {
      final plant = Plant(
        id: 'p-1',
        name: 'Plant',
        createdAt: DateTime(2026, 11, 28),
        scanIds: const ['old', 'new'],
      );
      final records = [
        recordFor(
          id: 'old',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 90.0,
          timestamp: DateTime(2026, 11, 20),
        ),
        recordFor(
          id: 'new',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 80.0,
          timestamp: DateTime(2026, 11, 27),
        ),
        recordFor(
          id: 'other',
          classIndex: 3,
          diseaseName: 'Late Blight',
          confidence: 95.0,
          timestamp: DateTime(2026, 11, 28),
        ),
      ];
      final linked = Plant.linkedRecords(plant, records);
      expect(linked.map((r) => r.id).toList(), ['new', 'old']);
    });
  });

  group('Plant progress note', () {
    test('healthy latest after diseased is improved', () {
      final records = [
        recordFor(
          id: 'new',
          classIndex: 2,
          diseaseName: 'Healthy',
          confidence: 94.0,
          timestamp: DateTime(2026, 11, 27),
        ),
        recordFor(
          id: 'old',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 90.0,
          timestamp: DateTime(2026, 11, 20),
        ),
      ];
      expect(Plant.progressFor(records), PlantProgress.improved);
    });

    test('diseased latest after healthy is worsened', () {
      final records = [
        recordFor(
          id: 'new',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 88.0,
          timestamp: DateTime(2026, 11, 27),
        ),
        recordFor(
          id: 'old',
          classIndex: 2,
          diseaseName: 'Healthy',
          confidence: 95.0,
          timestamp: DateTime(2026, 11, 20),
        ),
      ];
      expect(Plant.progressFor(records), PlantProgress.worsened);
    });

    test('same disease with lower confidence is improved', () {
      final records = [
        recordFor(
          id: 'new',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 70.0,
          timestamp: DateTime(2026, 11, 27),
        ),
        recordFor(
          id: 'old',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 90.0,
          timestamp: DateTime(2026, 11, 20),
        ),
      ];
      expect(Plant.progressFor(records), PlantProgress.improved);
    });

    test('same disease with higher confidence is worsened', () {
      final records = [
        recordFor(
          id: 'new',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 95.0,
          timestamp: DateTime(2026, 11, 27),
        ),
        recordFor(
          id: 'old',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 70.0,
          timestamp: DateTime(2026, 11, 20),
        ),
      ];
      expect(Plant.progressFor(records), PlantProgress.worsened);
    });

    test('one record or no records is same', () {
      expect(Plant.progressFor([]), PlantProgress.same);
      expect(
        Plant.progressFor([
          recordFor(
            id: 'only',
            classIndex: 1,
            diseaseName: 'Early Blight',
            confidence: 90.0,
            timestamp: DateTime(2026, 11, 27),
          ),
        ]),
        PlantProgress.same,
      );
    });

    test('different diseases with no healthy scan is same', () {
      final records = [
        recordFor(
          id: 'new',
          classIndex: 3,
          diseaseName: 'Late Blight',
          confidence: 88.0,
          timestamp: DateTime(2026, 11, 27),
        ),
        recordFor(
          id: 'old',
          classIndex: 1,
          diseaseName: 'Early Blight',
          confidence: 90.0,
          timestamp: DateTime(2026, 11, 20),
        ),
      ];
      expect(Plant.progressFor(records), PlantProgress.same);
    });
  });

  group('My Plants storage', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('plant and reminder keys differ per user and for guest', () {
      final plantsA = PlantStorageService.plantsKeyForUser('uid-a');
      final plantsB = PlantStorageService.plantsKeyForUser('uid-b');
      final plantsGuest = PlantStorageService.plantsKeyForUser(null);
      expect(plantsA, isNot(plantsB));
      expect(plantsA, isNot(plantsGuest));
      expect(plantsA, contains('uid-a'));
      expect(plantsGuest, contains('guest'));
      final remindersA = PlantStorageService.remindersKeyForUser('uid-a');
      final remindersGuest = PlantStorageService.remindersKeyForUser(null);
      expect(remindersA, isNot(remindersGuest));
      expect(remindersA, isNot(plantsA));
    });

    test('guest plant save uses the guest key and never a legacy key',
        () async {
      final service = PlantStorageService();
      final plant = Plant(
        id: 'p-1',
        name: 'Tomato Plant 1',
        createdAt: DateTime(2026, 11, 28, 10, 0),
      );
      await service.savePlant(plant);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('my_plants'), isNull);
      expect(prefs.getString('plant_reminders'), isNull);
      final stored = prefs.getString(
        PlantStorageService.plantsKeyForUser(null),
      );
      expect(stored, isNotNull);
      expect(stored, contains('p-1'));
      final loaded = await service.getPlants();
      expect(loaded.map((p) => p.id), ['p-1']);
    });

    test('linking scans and saving reminders round-trips', () async {
      final service = PlantStorageService();
      final plant = Plant(
        id: 'p-1',
        name: 'Plant',
        createdAt: DateTime(2026, 11, 28, 10, 0),
        scanIds: const ['s-1'],
      );
      await service.savePlant(plant);
      final reminder = PlantReminder(
        id: 'r-1',
        plantId: 'p-1',
        recordId: 's-1',
        dueDate: DateTime(2026, 12, 5, 10, 0),
        note: 'Early Blight',
        createdAt: DateTime(2026, 11, 28, 10, 0),
      );
      await service.saveReminder(reminder);
      final plants = await service.getPlants();
      expect(plants.first.scanIds, ['s-1']);
      final reminders = await service.getReminders();
      expect(reminders.map((r) => r.id), ['r-1']);
      expect(reminders.first.dueDate, DateTime(2026, 12, 5, 10, 0));
    });

    test('deleting a plant removes its reminders too', () async {
      final service = PlantStorageService();
      await service.savePlant(
        Plant(
          id: 'p-1',
          name: 'Plant',
          createdAt: DateTime(2026, 11, 28, 10, 0),
        ),
      );
      await service.saveReminder(
        PlantReminder(
          id: 'r-1',
          plantId: 'p-1',
          recordId: 's-1',
          dueDate: DateTime(2026, 12, 5, 10, 0),
          note: 'Early Blight',
          createdAt: DateTime(2026, 11, 28, 10, 0),
        ),
      );
      await service.deletePlant('p-1');
      expect(await service.getPlants(), isEmpty);
      expect(await service.getReminders(), isEmpty);
    });

    test('switching accounts clears the previous user plant view', () async {
      final service = PlantStorageService();
      final authChanges = StreamController<String?>();
      addTearDown(authChanges.close);
      final notifier = PlantsNotifier(
        service,
        authStateChanges: authChanges.stream,
      );
      addTearDown(notifier.dispose);
      await notifier.addPlant('Guest Plant');
      expect(notifier.plants.map((p) => p.name), ['Guest Plant']);
      authChanges.add('uid-b');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(notifier.plants, isEmpty);
      authChanges.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(notifier.plants.map((p) => p.name), ['Guest Plant']);
    });

    test('provider reminder due date is 7 days out', () async {
      final service = PlantStorageService();
      final authChanges = StreamController<String?>();
      addTearDown(authChanges.close);
      final notifier = PlantsNotifier(
        service,
        authStateChanges: authChanges.stream,
      );
      addTearDown(notifier.dispose);
      final plant = await notifier.addPlant('Plant');
      final record = recordFor(
        id: 's-1',
        classIndex: 1,
        diseaseName: 'Early Blight',
        confidence: 90.0,
        timestamp: DateTime(2026, 11, 27),
      );
      final reminder = await notifier.addReminder(
        plant: plant,
        record: record,
        days: 7,
      );
      expect(reminder.plantId, plant.id);
      expect(reminder.recordId, 's-1');
      final hoursOut = reminder.dueDate.difference(DateTime.now()).inHours;
      expect(hoursOut, greaterThanOrEqualTo(7 * 24 - 1));
      expect(hoursOut, lessThanOrEqualTo(7 * 24 + 1));
      expect(notifier.remindersForPlant(plant.id).map((r) => r.id), [
        reminder.id,
      ]);
    });
  });
}
