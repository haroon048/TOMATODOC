import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'treatment_section_card.dart';

/// Dosage & application, amber accent. The dosage text is bolder than
/// body text — it is the number the farmer acts on.
class DosageCard extends StatelessWidget {
  final String content;

  const DosageCard({
    super.key,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TreatmentSectionCard(
      accent: AppColors.warning,
      tint: AppColors.warningLight,
      icon: Icons.scale_rounded,
      title: loc.translate('dosage_instructions'),
      child: Text(
        content,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          height: 1.5,
        ),
      ),
    );
  }
}
