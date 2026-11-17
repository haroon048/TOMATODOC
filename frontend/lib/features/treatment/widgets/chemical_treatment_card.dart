import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import 'treatment_section_card.dart';

/// Chemical treatment, blue accent.
class ChemicalTreatmentCard extends StatelessWidget {
  final String content;

  const ChemicalTreatmentCard({
    super.key,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TreatmentSectionCard(
      accent: AppColors.info,
      tint: AppColors.infoLight,
      icon: Icons.science_rounded,
      title: loc.translate('chemical_treatment'),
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
