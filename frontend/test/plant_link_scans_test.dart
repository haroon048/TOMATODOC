import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/app_language.dart';
import 'package:frontend/features/history/providers/history_provider.dart';
import 'package:frontend/features/plants/providers/plants_provider.dart';
import 'package:frontend/features/plants/screens/plant_detail_screen.dart';
import 'package:frontend/models/diagnosis_record.dart';
import 'package:frontend/models/plant.dart';
import 'package:frontend/models/prediction_result.dart';
import 'package:frontend/services/plant_storage_service.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

DiagnosisRecord linkRecordFor({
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
  group('Link Scan reproduction', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('guest: linkScans round-trips through provider + storage',
        () async {
      final service = PlantStorageService();
      final authChanges = StreamController<String?>.broadcast();
      addTearDown(authChanges.close);
      final notifier = PlantsNotifier(
        service,
        authStateChanges: authChanges.stream,
      );
      addTearDown(notifier.dispose);
      final plant = await notifier.addPlant('Plant');
      await notifier.linkScans(plant.id, ['s-1']);
      expect(notifier.plants.first.scanIds, ['s-1']);
      // Fresh notifier = reopening the plant detail screen.
      final reopened = PlantsNotifier(
        service,
        authStateChanges: authChanges.stream,
      );
      addTearDown(reopened.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(reopened.plants.first.scanIds, ['s-1']);
    });

    testWidgets('link-scan dialog adds the scan to the timeline',
        (tester) async {
      final storage = PlantStorageService();
      final authChanges = StreamController<String?>.broadcast();
      addTearDown(authChanges.close);
      final plantsNotifier = PlantsNotifier(
        storage,
        authStateChanges: authChanges.stream,
      );
      addTearDown(plantsNotifier.dispose);
      final historyStorage = StorageService();
      final historyNotifier = HistoryNotifier(historyStorage);
      addTearDown(historyNotifier.dispose);
      late final Plant plant;
      await tester.runAsync(() async {
        await historyStorage.saveDiagnosisRecord(
          linkRecordFor(
            id: 's-1',
            classIndex: 1,
            diseaseName: 'Early Blight',
            confidence: 90.0,
            timestamp: DateTime(2026, 11, 27, 10, 0),
          ),
        );
        await historyStorage.saveDiagnosisRecord(
          linkRecordFor(
            id: 's-2',
            classIndex: 3,
            diseaseName: 'Late Blight',
            confidence: 88.0,
            timestamp: DateTime(2026, 11, 26, 10, 0),
          ),
        );
        await historyNotifier.loadHistory();
        await Future<void>.delayed(const Duration(milliseconds: 300));
        plant = await plantsNotifier.addPlant('Plant');
      });
      expect(historyNotifier.records.length, 2);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LanguageNotifier()),
            ChangeNotifierProvider.value(value: historyNotifier),
            ChangeNotifierProvider.value(value: plantsNotifier),
          ],
          child: MaterialApp(home: PlantDetailScreen(plant: plant)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('No scans linked yet.'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.link_rounded).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Link Scans from History'), findsOneWidget);
      expect(find.byType(Checkbox), findsNWidgets(2));
      await tester.tap(
        find.widgetWithText(InkWell, 'Early Blight'),
      );
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('No scans linked yet.'), findsNothing);
      expect(find.text('Early Blight'), findsOneWidget);
      expect(find.text('Late Blight'), findsNothing);
    });
  });

  group('stale-cloud merge', () {
    final createdAt = DateTime(2026, 11, 27, 10, 0);

    test('fresh local copy wins over stale cloud copy', () {
      final local = Plant(
        id: 'p-1',
        name: 'Plant',
        createdAt: createdAt,
        updatedAt: DateTime(2026, 11, 28, 16, 0),
        scanIds: const ['s-1'],
      );
      final cloud = Plant(
        id: 'p-1',
        name: 'Plant',
        createdAt: createdAt,
        updatedAt: DateTime(2026, 11, 27, 10, 0),
        scanIds: const [],
      );
      final merged = PlantStorageService.mergePlants([local], [cloud]);
      expect(merged.single.scanIds, ['s-1']);
    });

    test('newer cloud copy wins over stale local copy', () {
      final local = Plant(
        id: 'p-1',
        name: 'Plant',
        createdAt: createdAt,
        updatedAt: DateTime(2026, 11, 27, 10, 0),
        scanIds: const ['s-1'],
      );
      final cloud = Plant(
        id: 'p-1',
        name: 'Plant',
        createdAt: createdAt,
        updatedAt: DateTime(2026, 11, 28, 16, 0),
        scanIds: const [],
      );
      final merged = PlantStorageService.mergePlants([local], [cloud]);
      expect(merged.single.scanIds, isEmpty);
    });

    test('unlink is not resurrected by the stale cloud copy', () {
      final local = Plant(
        id: 'p-1',
        name: 'Plant',
        createdAt: createdAt,
        updatedAt: DateTime(2026, 11, 28, 16, 0),
        scanIds: const [],
      );
      final cloud = Plant(
        id: 'p-1',
        name: 'Plant',
        createdAt: createdAt,
        updatedAt: DateTime(2026, 11, 27, 10, 0),
        scanIds: const ['s-1'],
      );
      final merged = PlantStorageService.mergePlants([local], [cloud]);
      expect(merged.single.scanIds, isEmpty);
    });

    test('old stored plants without updatedAt default to createdAt', () {
      final plant = Plant.fromJson({
        'id': 'p-1',
        'name': 'Plant',
        'createdAt': '2026-11-27T10:00:00.000',
        'scanIds': <String>[],
      });
      expect(plant.updatedAt, plant.createdAt);
    });
  });
}
