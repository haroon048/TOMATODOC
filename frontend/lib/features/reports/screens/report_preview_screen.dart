import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../models/diagnosis_record.dart';
import '../../../services/report_service.dart';

class ReportPreviewScreen extends StatelessWidget {
  final DiagnosisRecord record;

  const ReportPreviewScreen({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final reportService = ReportService();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('report_title')),
      ),
      body: PdfPreview(
        build: (format) => reportService.generatePdfReport(record),
        allowPrinting: true,
        allowSharing: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
      ),
    );
  }
}
