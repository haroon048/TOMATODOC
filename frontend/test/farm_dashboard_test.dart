import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/farm_dashboard/utils/csv_export.dart';
import 'package:frontend/features/farm_dashboard/utils/farm_analytics.dart';
import 'package:frontend/models/diagnosis_record.dart';
import 'package:frontend/models/prediction_result.dart';

DiagnosisRecord record({
  required String id,
  required String diseaseName,
  required int classIndex,
  required DateTime timestamp,
  String chemicalTreatment = '',
}) {
  return DiagnosisRecord(
    id: id,
    imagePath: '',
    diseaseName: diseaseName,
    confidence: 94.5,
    severity: 'High',
    timestamp: timestamp,
    predictionDetail: PredictionDetail(
      name: diseaseName,
      confidence: 94.5,
      confidenceStatus: 'High',
      confidenceMessage: '',
      classIndex: classIndex,
      severity: 'High',
      description: 'Test description',
      symptoms: const ['spots'],
      recommendations: const ['spray'],
      prevention: const ['rotate crops'],
      chemicalTreatment: chemicalTreatment,
    ),
    topPredictions: const [],
  );
}

void main() {
  group('FarmAnalytics.scansPerMonth', () {
    test('counts scans in the last 6 months ending at now', () {
      final now = DateTime(2026, 11, 28);
      final records = [
        record(
          id: '1',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 11, 5),
        ),
        record(
          id: '2',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 11, 20),
        ),
        record(
          id: '3',
          diseaseName: 'Late Blight',
          classIndex: 1,
          timestamp: DateTime(2026, 10, 2),
        ),
        record(
          id: '4',
          diseaseName: 'Late Blight',
          classIndex: 1,
          timestamp: DateTime(2026, 4, 15),
        ),
      ];
      final monthly = FarmAnalytics.scansPerMonth(
        records,
        months: 6,
        now: now,
      );
      expect(monthly.length, 6);
      expect(monthly.map((m) => m.month).toList(), [6, 7, 8, 9, 10, 11]);
      expect(monthly.map((m) => m.count).toList(), [0, 0, 0, 0, 1, 2]);
      expect(monthly.last.label, 'Nov');
    });

    test('empty records give all-zero months', () {
      final monthly = FarmAnalytics.scansPerMonth(
        const [],
        months: 6,
        now: DateTime(2026, 11, 28),
      );
      expect(monthly.every((m) => m.count == 0), isTrue);
    });
  });

  group('FarmAnalytics.diseaseDistribution', () {
    test('counts and sorts diseases by frequency', () {
      final records = [
        record(
          id: '1',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 11, 1),
        ),
        record(
          id: '2',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 11, 2),
        ),
        record(
          id: '3',
          diseaseName: 'Late Blight',
          classIndex: 1,
          timestamp: DateTime(2026, 11, 3),
        ),
      ];
      final slices = FarmAnalytics.diseaseDistribution(records);
      expect(slices.length, 2);
      expect(slices.first.diseaseName, 'Early Blight');
      expect(slices.first.count, 2);
      expect(slices.first.share, closeTo(2 / 3, 0.001));
      expect(slices.last.share, closeTo(1 / 3, 0.001));
    });

    test('groups diseases beyond topN into Other', () {
      final records = <DiagnosisRecord>[];
      for (var i = 0; i < 7; i++) {
        records.add(
          record(
            id: 'r$i',
            diseaseName: 'Disease $i',
            classIndex: -1,
            timestamp: DateTime(2026, 11, i + 1),
          ),
        );
      }
      final slices = FarmAnalytics.diseaseDistribution(records, topN: 5);
      expect(slices.length, 6);
      expect(slices.last.diseaseName, 'Other');
      expect(slices.last.count, 2);
    });

    test('empty records give no slices', () {
      expect(FarmAnalytics.diseaseDistribution(const []), isEmpty);
    });
  });

  group('FarmAnalytics.computeStats', () {
    test('totals, most common disease and trend', () {
      final now = DateTime(2026, 11, 28);
      final records = [
        record(
          id: '1',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 11, 5),
        ),
        record(
          id: '2',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 11, 20),
        ),
        record(
          id: '3',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 10, 2),
        ),
        record(
          id: '4',
          diseaseName: 'Late Blight',
          classIndex: 1,
          timestamp: DateTime(2026, 10, 3),
        ),
      ];
      final stats = FarmAnalytics.computeStats(records, now: now);
      expect(stats.totalScans, 4);
      expect(stats.mostCommonDisease, 'Early Blight');
      expect(stats.mostCommonCount, 3);
      expect(stats.thisMonthCount, 2);
      expect(stats.lastMonthCount, 2);
      expect(stats.trendPercent, 0.0);
    });

    test('trend is null when last month had no scans', () {
      final stats = FarmAnalytics.computeStats(
        [
          record(
            id: '1',
            diseaseName: 'Early Blight',
            classIndex: 0,
            timestamp: DateTime(2026, 11, 5),
          ),
        ],
        now: DateTime(2026, 11, 28),
      );
      expect(stats.thisMonthCount, 1);
      expect(stats.lastMonthCount, 0);
      expect(stats.trendPercent, isNull);
    });

    test('trend is positive when this month grew', () {
      final stats = FarmAnalytics.computeStats(
        [
          record(
            id: '1',
            diseaseName: 'Early Blight',
            classIndex: 0,
            timestamp: DateTime(2026, 11, 5),
          ),
          record(
            id: '2',
            diseaseName: 'Early Blight',
            classIndex: 0,
            timestamp: DateTime(2026, 11, 6),
          ),
          record(
            id: '3',
            diseaseName: 'Late Blight',
            classIndex: 1,
            timestamp: DateTime(2026, 10, 6),
          ),
        ],
        now: DateTime(2026, 11, 28),
      );
      expect(stats.trendPercent, 100.0);
    });
  });

  group('CsvExport', () {
    test('header row plus one row per record in date order', () {
      final records = [
        record(
          id: '2',
          diseaseName: 'Late Blight',
          classIndex: 1,
          timestamp: DateTime(2026, 11, 20, 10, 30),
        ),
        record(
          id: '1',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 11, 5, 9, 0),
        ),
      ];
      final csv = CsvExport.buildHistoryCsv(records);
      final lines = csv.trim().split('\n');
      expect(lines.length, 3);
      expect(lines.first, 'date,disease,confidence,severity,treatment');
      expect(lines[1].startsWith('2026-11-05 09:00,Early Blight,94.5,High,'),
          isTrue);
      expect(lines[2].startsWith('2026-11-20 10:30,Late Blight,94.5,High,'),
          isTrue);
    });

    test('fields with commas and quotes are escaped', () {
      final csv = CsvExport.buildHistoryCsv([
        record(
          id: '1',
          diseaseName: 'Leaf Mold, severe',
          classIndex: -1,
          timestamp: DateTime(2026, 11, 5, 9, 0),
          chemicalTreatment: 'Spray "Copper" 2%, weekly',
        ),
      ]);
      final lines = csv.trim().split('\n');
      expect(lines.length, 2);
      expect(lines[1], contains('"Leaf Mold, severe"'));
      expect(lines[1], contains('"Spray ""Copper"" 2%, weekly"'));
    });

    test('treatment falls back to the disease repository lookup', () {
      final csv = CsvExport.buildHistoryCsv([
        record(
          id: '1',
          diseaseName: 'Early Blight',
          classIndex: 0,
          timestamp: DateTime(2026, 11, 5, 9, 0),
        ),
      ]);
      expect(csv, contains('Copper Hydroxide'));
    });

    test('empty history gives only the header', () {
      final csv = CsvExport.buildHistoryCsv(const []);
      expect(csv.trim(), 'date,disease,confidence,severity,treatment');
    });
  });
}
