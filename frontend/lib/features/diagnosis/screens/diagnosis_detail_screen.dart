import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../models/diagnosis_record.dart';
import '../../reports/screens/report_preview_screen.dart';
import '../../treatment/screens/treatment_screen.dart';
import '../widgets/result_header_card.dart';
import '../widgets/symptoms_causes_card.dart';

class DiagnosisDetailScreen extends StatelessWidget {
  final DiagnosisRecord record;

  const DiagnosisDetailScreen({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final prediction = record.predictionDetail;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          record.diseaseName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Result Header (Image, Disease, Confidence %, Severity)
              ResultHeaderCard(
                prediction: prediction,
                imagePath: record.imagePath,
              ),
              const SizedBox(height: 20),

              // Overview, Symptoms, Causes
              SymptomsCausesCard(
                description: prediction.description,
                symptoms: prediction.symptoms,
                prevention: prediction.prevention,
              ),
              const SizedBox(height: 28),

              // Treatment Button
              AppButton(
                text: loc.translate('btn_view_treatment').toUpperCase(),
                icon: Icons.medication_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TreatmentScreen(
                        diseaseName: record.diseaseName,
                        prediction: prediction,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Generate PDF Report Button
              AppButton(
                text: loc.translate('btn_generate_report').toUpperCase(),
                isOutlined: true,
                icon: Icons.picture_as_pdf_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReportPreviewScreen(record: record),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
