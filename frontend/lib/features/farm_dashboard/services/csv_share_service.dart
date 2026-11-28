import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../models/diagnosis_record.dart';
import '../utils/csv_export.dart';

enum CsvExportResult { shared, webUnsupported, failed }

class CsvShareService {
  Future<CsvExportResult> exportAndShare(
    List<DiagnosisRecord> records,
  ) async {
    if (kIsWeb) return CsvExportResult.webUnsupported;
    try {
      final csv = CsvExport.buildHistoryCsv(records);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/tomatodoc-history.csv');
      await file.writeAsString(csv);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'TOMATODOC diagnosis history',
        ),
      );
      return CsvExportResult.shared;
    } catch (_) {
      return CsvExportResult.failed;
    }
  }
}
