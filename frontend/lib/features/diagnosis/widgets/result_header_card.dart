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

  Color _meterColor(double confidence) {
    if (confidence >= 85) return AppColors.primary;
    if (confidence >= 60) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final meterColor = _meterColor(prediction.confidence);
    final meterValue = (prediction.confidence / 100).clamp(0.0, 1.0);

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
        borderRadius: BorderRadius.circular(24),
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: imageWidget,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
            child: Column(
              children: [
                Text(
                  loc.translate('detected_disease').toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.gold : AppColors.textMuted,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  prediction.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),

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
                const SizedBox(height: 18),

                // Confidence meter: bar + percent, colour follows the band
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: meterValue,
                          minHeight: 9,
                          backgroundColor: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
                          valueColor: AlwaysStoppedAnimation<Color>(meterColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${prediction.confidence.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: meterColor,
                      ),
                    ),
                  ],
                ),

                if (prediction.confidenceMessage.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    prediction.confidenceMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.5,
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
