import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../../models/prediction_result.dart';
import '../widgets/chemical_treatment_card.dart';
import '../widgets/dosage_card.dart';
import '../widgets/organic_treatment_card.dart';
import '../widgets/safety_precautions_card.dart';

class TreatmentScreen extends ConsumerWidget {
  final String diseaseName;
  final PredictionDetail prediction;

  const TreatmentScreen({
    super.key,
    required this.diseaseName,
    required this.prediction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final currentLocale = ref.watch(languageProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final localizedDisease = DiseaseRepository.getDisease(
      prediction.classIndex,
      currentLocale.languageCode,
    );

    final chemical = prediction.chemicalTreatment.isNotEmpty
        ? prediction.chemicalTreatment
        : localizedDisease.chemicalTreatment;

    final organic = prediction.organicTreatment.isNotEmpty
        ? prediction.organicTreatment
        : localizedDisease.organicTreatment;

    final dosage = prediction.dosageInstructions.isNotEmpty
        ? prediction.dosageInstructions
        : localizedDisease.dosageInstructions;

    final precautions = prediction.safetyPrecautions.isNotEmpty
        ? prediction.safetyPrecautions
        : localizedDisease.safetyPrecautions;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.translate('treatment_title'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.gold : AppColors.textPrimary,
          ),
        ),
        actions: const [
          ThemeToggleButton(isCompact: true),
          LanguageSelectorButton(isCompact: true),
          SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Disease Title Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.gold.withValues(alpha: 0.4) : AppColors.primary.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.gold.withValues(alpha: 0.15) : AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.medical_services_rounded,
                        color: isDark ? AppColors.gold : AppColors.primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            diseaseName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            loc.translate('treatment_title'),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.primary.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Chemical Treatment
              ChemicalTreatmentCard(content: chemical),
              const SizedBox(height: 14),

              // Dosage Instructions
              DosageCard(content: dosage),
              const SizedBox(height: 14),

              // Organic Treatment
              OrganicTreatmentCard(content: organic),
              const SizedBox(height: 14),

              // Safety Precautions
              SafetyPrecautionsCard(precautions: precautions),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
