import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../../models/prediction_result.dart';
import '../widgets/chemical_treatment_card.dart';
import '../widgets/dosage_card.dart';
import '../widgets/info_list_card.dart';
import '../widgets/organic_treatment_card.dart';
import '../widgets/treatment_section_card.dart';

/// Treatment Guide, redesigned (Nov 17, 2026): a photo hero with the
/// disease name on a gradient, then scannable sections — About, Symptoms,
/// Chemical, Dosage, Organic, Safety, Prevention — each in its own
/// accent-coloured card instead of four identical plain cards.
class TreatmentScreen extends StatelessWidget {
  final String diseaseName;
  final PredictionDetail prediction;

  const TreatmentScreen({
    super.key,
    required this.diseaseName,
    required this.prediction,
  });

  static const Map<String, String> _categoryByKey = {
    'Healthy': 'Healthy',
    'Bacterial_Spot': 'Bacterial',
    'Early_Blight': 'Fungal',
    'Late_Blight': 'Fungal',
    'Leaf_Mold': 'Fungal',
    'Powdery_Mildew': 'Fungal',
    'Septoria_Leaf_Spot': 'Fungal',
    'Target_Spot': 'Fungal',
    'Tomato_Mosaic_Virus': 'Viral',
    'Tomato_Yellow_Leaf_Curl_Virus': 'Viral',
    'Spider_Mites': 'Pest',
  };

  String _categoryOf(String key) => _categoryByKey[key] ?? 'Fungal';

  Color _categoryColor(String category) {
    switch (category) {
      case 'Healthy':
        return AppColors.success;
      case 'Fungal':
        return AppColors.warning;
      case 'Bacterial':
        return AppColors.error;
      case 'Viral':
        return AppColors.accent;
      case 'Pest':
        return AppColors.gold;
      default:
        return AppColors.primary;
    }
  }

  Color _severityDotColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return AppColors.severityHigh;
      case 'medium':
        return AppColors.severityMedium;
      default:
        return AppColors.severityLow;
    }
  }

  Widget _pill({required Color dotColor, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final currentLocale = context.watch<LanguageNotifier>().locale;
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

    final safeIndex =
        (prediction.classIndex >= 0 &&
                prediction.classIndex < DiseaseRepository.classKeys.length)
            ? prediction.classIndex
            : 2;
    final imageKey = DiseaseRepository.classKeys[safeIndex];
    final category = _categoryOf(imageKey);
    final isHealthy = safeIndex == 2;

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
          padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo hero: leaf photo, name on a gradient, pills on top
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 220,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/samples/$imageKey.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: isDark
                              ? AppColors.darkCardBorder
                              : AppColors.primaryLight,
                          child: Icon(
                            isHealthy
                                ? Icons.eco_rounded
                                : Icons.coronavirus_rounded,
                            size: 64,
                            color:
                                isDark ? AppColors.gold : AppColors.primary,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 96,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Color.fromRGBO(0, 0, 0, 0.78),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned.directional(
                        textDirection: Directionality.of(context),
                        top: 12,
                        start: 12,
                        child: _pill(
                          dotColor: _severityDotColor(
                              localizedDisease.severity),
                          label: isHealthy
                              ? AppLocalizations.of(context).translate('cat_healthy')
                              : localizedDisease.severity,
                        ),
                      ),
                      Positioned.directional(
                        textDirection: Directionality.of(context),
                        top: 12,
                        end: 12,
                        child: _pill(
                          dotColor: _categoryColor(category),
                          label: category,
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 14,
                        child: Text(
                          diseaseName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // About this disease
              TreatmentSectionCard(
                accent: AppColors.primary,
                tint: AppColors.primaryLight,
                icon: Icons.description_rounded,
                title: loc.translate('about_disease'),
                child: Text(
                  localizedDisease.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Symptoms to look for
              InfoListCard(
                accent: AppColors.primary,
                tint: AppColors.primaryLight,
                icon: Icons.visibility_rounded,
                title: loc.translate('symptoms_heading'),
                items: localizedDisease.symptoms,
                itemIcon: Icons.check_circle_rounded,
              ),
              const SizedBox(height: 14),

              // Chemical Treatment
              ChemicalTreatmentCard(content: chemical),
              const SizedBox(height: 14),

              // Dosage Instructions
              DosageCard(content: dosage),
              const SizedBox(height: 14),

              // Organic Treatment
              OrganicTreatmentCard(content: organic),
              const SizedBox(height: 14),

              // Safety Precautions (numbered)
              InfoListCard(
                accent: AppColors.error,
                tint: AppColors.errorLight,
                icon: Icons.health_and_safety_rounded,
                title: loc.translate('safety_precautions'),
                items: precautions,
                numbered: true,
              ),
              const SizedBox(height: 14),

              // Prevention & Maintenance
              InfoListCard(
                accent: AppColors.success,
                tint: AppColors.successLight,
                icon: Icons.shield_rounded,
                title: loc.translate('prevention_heading'),
                items: localizedDisease.prevention,
                itemIcon: Icons.verified_rounded,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
