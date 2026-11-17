import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'treatment_section_card.dart';

/// Organic treatment, green accent.
class OrganicTreatmentCard extends StatelessWidget {
  final String content;

  const OrganicTreatmentCard({
    super.key,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TreatmentSectionCard(
      accent: AppColors.success,
      tint: AppColors.successLight,
      icon: Icons.eco_rounded,
      title: loc.translate('organic_treatment'),
      child: Text(
        content,
        style: TextStyle(
          fontSize: 14,
          color:
              isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          height: 1.5,
        ),
      ),
    );
  }
}
