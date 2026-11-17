import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/confidence_badge.dart';
import '../../../core/widgets/severity_badge.dart';
import '../../../models/prediction_result.dart';

class ResultHeaderCard extends StatelessWidget {
  final PredictionDetail prediction;
  final File? imageFile;
  final Uint8List? imageBytes;
  final String? imagePath;

  const ResultHeaderCard({
    super.key,
    required this.prediction,
    this.imageFile,
    this.imageBytes,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget imageWidget;
    if (imageBytes != null) {
      imageWidget = Image.memory(imageBytes!, fit: BoxFit.cover);
    } else if (imageFile != null) {
      imageWidget = Image.file(imageFile!, fit: BoxFit.cover);
    } else if (imagePath != null && imagePath!.isNotEmpty && File(imagePath!).existsSync()) {
      imageWidget = Image.file(File(imagePath!), fit: BoxFit.cover);
    } else {
      imageWidget = Container(
        color: isDark ? AppColors.darkCardBorder : AppColors.primaryLight,
        child: Icon(
          Icons.eco_rounded,
          size: 64,
          color: isDark ? AppColors.gold : AppColors.primary,
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : AppColors.shadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Leaf Image Display
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: imageWidget,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Text(
                  loc.translate('detected_disease').toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.gold : AppColors.textMuted,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  prediction.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),

                // Confidence and Severity Badges
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    ConfidenceBadge(
                      confidence: prediction.confidence,
                      status: prediction.confidenceStatus,
                    ),
                    SeverityBadge(severity: prediction.severity),
                  ],
                ),

                if (prediction.confidenceMessage.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    prediction.confidenceMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
