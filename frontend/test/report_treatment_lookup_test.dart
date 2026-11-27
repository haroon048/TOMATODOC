import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/diagnosis_record.dart';
import 'package:frontend/models/disease_info.dart';
import 'package:frontend/models/prediction_result.dart';
import 'package:frontend/services/report_service.dart';

PredictionDetail _detail({
  required String name,
  required int classIndex,
  String chemicalTreatment = '',
  String organicTreatment = '',
  String dosageInstructions = '',
  List<String> safetyPrecautions = const [],
}) {
  return PredictionDetail(
    name: name,
    confidence: 0.9,
    confidenceStatus: 'High',
    confidenceMessage: 'The AI model is highly confident in this prediction.',
    classIndex: classIndex,
    severity: 'High',
    description: 'A fungal disease.',
    symptoms: const ['Yellow spots'],
    recommendations: const ['Remove infected leaves'],
    prevention: const ['Improve airflow'],
    chemicalTreatment: chemicalTreatment,
    organicTreatment: organicTreatment,
    dosageInstructions: dosageInstructions,
    safetyPrecautions: safetyPrecautions,
  );
}

DiagnosisRecord _record(PredictionDetail detail) {
  return DiagnosisRecord(
    id: 'test-record',
    imagePath: '/tmp/tomatodoc-missing-leaf-photo.jpg',
    diseaseName: detail.name,
    confidence: detail.confidence,
    severity: detail.severity,
    timestamp: DateTime(2026, 11, 27, 10, 30),
    predictionDetail: detail,
    topPredictions: const [],
  );
}

void main() {
  group('M37: PDF treatment lookup by classIndex', () {
    test('Healthy record gets the Healthy treatment, not the generic one',
        () {
      final treatment = ReportService.resolveTreatment(
        _detail(name: 'Sehatmand Patta', classIndex: 2),
      );
      expect(
        treatment.chemicalTreatment,
        DiseaseInfo.defaultTreatments['Healthy']!.chemicalTreatment,
      );
      expect(
        treatment.chemicalTreatment,
        'No chemical treatment required.',
      );
      expect(
        treatment.chemicalTreatment,
        isNot(
          contains('Consult a local agricultural extension specialist'),
        ),
      );
    });

    test('a non-English Leaf Mold record gets the Leaf Mold treatment',
        () {
      final treatment = ReportService.resolveTreatment(
        _detail(name: 'Patta Sarrh', classIndex: 4),
      );
      expect(
        treatment.chemicalTreatment,
        DiseaseInfo.defaultTreatments['Leaf_Mold']!.chemicalTreatment,
      );
      expect(
        treatment.dosageInstructions,
        DiseaseInfo.defaultTreatments['Leaf_Mold']!.dosageInstructions,
      );
    });

    test('the record\'s own treatment wins over the map', () {
      final treatment = ReportService.resolveTreatment(
        _detail(
          name: 'Patta Sarrh',
          classIndex: 4,
          chemicalTreatment: 'MY_CUSTOM_CHEMICAL',
          dosageInstructions: 'MY_CUSTOM_DOSAGE',
        ),
      );
      expect(treatment.chemicalTreatment, 'MY_CUSTOM_CHEMICAL');
      expect(treatment.dosageInstructions, 'MY_CUSTOM_DOSAGE');
      expect(
        treatment.organicTreatment,
        DiseaseInfo.defaultTreatments['Leaf_Mold']!.organicTreatment,
      );
    });

    test('an unknown class falls back to the generic treatment', () {
      final treatment = ReportService.resolveTreatment(
        _detail(name: 'Unknown Disease', classIndex: -1),
      );
      expect(
        treatment.chemicalTreatment,
        contains('Consult a local agricultural extension specialist'),
      );
    });

    test('a missing leaf photo is noted instead of silently omitted',
        () async {
      final bytes = await ReportService().generatePdfReport(
        _record(_detail(name: 'Leaf Mold', classIndex: 4)),
      );
      expect(bytes, isNotEmpty);
      expect(_pdfTextContains(bytes, 'Leaf photo unavailable'), isTrue);
    });
  });
}

bool _pdfTextContains(List<int> pdfBytes, String needle) {
  final raw = latin1.decode(pdfBytes, allowInvalid: true);
  if (raw.contains(needle)) return true;
  final words = <String>[];
  final streamMarker = RegExp(r'stream\r?\n');
  for (final match in streamMarker.allMatches(raw)) {
    final start = match.end;
    final end = raw.indexOf('endstream', start);
    if (end < 0) continue;
    var chunk = pdfBytes.sublist(start, end);
    while (chunk.isNotEmpty && (chunk.last == 0x0A || chunk.last == 0x0D)) {
      chunk = chunk.sublist(0, chunk.length - 1);
    }
    try {
      final decoded = ZLibDecoder().convert(chunk);
      final text = latin1.decode(decoded, allowInvalid: true);
      for (final word in RegExp(r'\[\(([^)]*)\)\]TJ').allMatches(text)) {
        words.add(word.group(1)!);
      }
    } catch (_) {}
  }
  return words.join(' ').contains(needle);
}
