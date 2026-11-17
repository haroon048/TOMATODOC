import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/severity_badge.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../treatment/screens/treatment_screen.dart';
import '../../../models/prediction_result.dart';

class DiseaseLibraryScreen extends ConsumerStatefulWidget {
  const DiseaseLibraryScreen({super.key});

  @override
  ConsumerState<DiseaseLibraryScreen> createState() => _DiseaseLibraryScreenState();
}

class _DiseaseLibraryScreenState extends ConsumerState<DiseaseLibraryScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final currentLocale = ref.watch(languageProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allDiseases = DiseaseRepository.getAllDiseases(currentLocale.languageCode);

    final filteredDiseases = allDiseases.where((d) {
      final q = _searchQuery.toLowerCase();
      return d.displayName.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q) ||
          d.key.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.translate('nav_library'),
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
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: loc.translate('search_history_hint'),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: isDark ? AppColors.gold : AppColors.primary,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
                filled: true,
                fillColor: isDark ? AppColors.darkCard : AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
                  ),
                ),
              ),
            ),
          ),

          // Disease List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: filteredDiseases.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final disease = filteredDiseases[index];
                final isHealthy = disease.classIndex == 2;

                return Card(
                  elevation: isDark ? 0 : 1,
                  color: isDark ? AppColors.darkCard : AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isHealthy
                          ? AppColors.success.withValues(alpha: 0.5)
                          : (isDark ? AppColors.darkCardBorder : AppColors.cardBorder),
                      width: 1.5,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      final predDetail = PredictionDetail.fromClassIndex(
                        classIndex: disease.classIndex,
                        confidence: 100.0,
                        langCode: currentLocale.languageCode,
                      );

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TreatmentScreen(
                            diseaseName: disease.displayName,
                            prediction: predDetail,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: isHealthy
                                  ? (isDark ? AppColors.heroGradientStart : AppColors.successLight)
                                  : (isDark ? AppColors.gold.withValues(alpha: 0.15) : AppColors.primaryLight),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isHealthy ? Icons.eco_rounded : Icons.coronavirus_rounded,
                              color: isHealthy ? AppColors.success : (isDark ? AppColors.gold : AppColors.primary),
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        disease.displayName,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? AppColors.gold : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    SeverityBadge(severity: disease.severity),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  disease.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                    height: 1.35,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.menu_book_rounded,
                                      size: 14,
                                      color: isDark ? AppColors.primary : AppColors.primaryDark,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      loc.translate('btn_view_treatment'),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppColors.primary : AppColors.primaryDark,
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 12,
                                      color: isDark ? AppColors.textSecondary : AppColors.textMuted,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
