import 'package:intl/intl.dart';

import '../../../models/diagnosis_record.dart';
import '../../../services/report_service.dart';

class CsvExport {
  static const List<String> headers = [
    'date',
    'disease',
    'confidence',
    'severity',
    'treatment',
  ];

  static String escapeField(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static String treatmentFor(DiagnosisRecord record) {
    final treatment = ReportService.resolveTreatment(record.predictionDetail);
    if (treatment.chemicalTreatment.isNotEmpty) {
      return treatment.chemicalTreatment;
    }
    return treatment.organicTreatment;
  }

  static String buildHistoryCsv(List<DiagnosisRecord> records) {
    final buffer = StringBuffer();
    buffer.writeln(headers.join(','));
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    final sorted = records.toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    for (final record in sorted) {
      final fields = [
        dateFormat.format(record.timestamp),
        record.diseaseName,
        record.confidence.toStringAsFixed(1),
        record.severity,
        treatmentFor(record),
      ];
      buffer.writeln(fields.map(escapeField).join(','));
    }
    return buffer.toString();
  }
}
