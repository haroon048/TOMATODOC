import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../treatment/screens/treatment_screen.dart';
import '../../../models/prediction_result.dart';
import '../widgets/disease_grid_card.dart';

/// Disease Guide, redesigned (Nov 17, 2026): a visual photo grid instead
/// of a text-heavy list — real leaf photo per disease, category filter
/// chips, and no long description on the cards. Details live one tap away
/// on the Treatment screen.
class DiseaseLibraryScreen extends ConsumerStatefulWidget {
  const DiseaseLibraryScreen({super.key});

  @override
  ConsumerState<DiseaseLibraryScreen> createState() =>
      _DiseaseLibraryScreenState();
}

class _DiseaseLibraryScreenState extends ConsumerState<DiseaseLibraryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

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

  static const List<String> _categories = [
    'All',
    'Healthy',
    'Fungal',
    'Bacterial',
    'Viral',
    'Pest',
  ];

  static const Map<String, String> _categoryLabelKey = {
    'All': 'cat_all',
    'Healthy': 'cat_healthy',
    'Fungal': 'cat_fungal',
    'Bacterial': 'cat_bacterial',
    'Viral': 'cat_viral',
    'Pest': 'cat_pest',
  };

  String _categoryOf(LocalizedDisease disease) =>
      _categoryByKey[disease.key] ?? 'Fungal';

  void _openTreatment(BuildContext context, LocalizedDisease disease) {
    final currentLocale = ref.read(languageProvider);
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
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final currentLocale = ref.watch(languageProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allDiseases =
        DiseaseRepository.getAllDiseases(currentLocale.languageCode);

    final filteredDiseases = allDiseases.where((d) {
      final q = _searchQuery.toLowerCase();
      final matchesQuery = q.isEmpty ||
          d.displayName.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q) ||
          d.key.toLowerCase().contains(q);
      final matchesCategory =
          _selectedCategory == 'All' || _categoryOf(d) == _selectedCategory;
      return matchesQuery && matchesCategory;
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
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
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : AppColors.cardBorder,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : AppColors.cardBorder,
                  ),
                ),
              ),
            ),
          ),

          // Category filter chips
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final count = category == 'All'
                    ? allDiseases.length
                    : allDiseases
                        .where((d) => _categoryOf(d) == category)
                        .length;
                final selected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(
                    '${loc.translate(_categoryLabelKey[category]!)} ($count)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.w600,
                      color: selected
                          ? Colors.white
                          : (isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary),
                    ),
                  ),
                  selected: selected,
                  selectedColor:
                      isDark ? AppColors.gold : AppColors.primary,
                  backgroundColor:
                      isDark ? AppColors.darkCard : AppColors.surface,
                  side: BorderSide(
                    color: selected
                        ? Colors.transparent
                        : (isDark
                            ? AppColors.darkCardBorder
                            : AppColors.cardBorder),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Photo grid
          Expanded(
            child: filteredDiseases.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.search_off_rounded,
                    title: loc.translate('library_no_results'),
                    subtitle: loc.translate('library_no_results_sub'),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: filteredDiseases.length,
                    itemBuilder: (context, index) {
                      final disease = filteredDiseases[index];
                      return DiseaseGridCard(
                        disease: disease,
                        category: _categoryOf(disease),
                        isDark: isDark,
                        onTap: () => _openTreatment(context, disease),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
