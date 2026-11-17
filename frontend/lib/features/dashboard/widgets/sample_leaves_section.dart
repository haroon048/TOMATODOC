import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider_package;
import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/widgets/login_required_dialog.dart';
import '../../scan/providers/scan_provider.dart';

/// Guest sample leaves — one real leaf photo per disease.
/// Tapping a sample loads it into the Scan flow (login required first).
class SampleLeavesSection extends ConsumerWidget {
  final VoidCallback onNavigateToScan;

  const SampleLeavesSection({super.key, required this.onNavigateToScan});

  Future<void> _handleSampleTap(
    BuildContext context,
    WidgetRef ref,
    String classKey,
    String fileName,
  ) async {
    final auth = provider_package.Provider.of<AuthProvider>(
      context,
      listen: false,
    );
    if (!auth.isLoggedIn) {
      final loggedIn = await LoginRequiredDialog.show(context);
      if (!loggedIn) return;
    }

    final bytes = await rootBundle.load('assets/images/samples/$fileName');
    ref.read(scanProvider.notifier).selectSampleImage(
          bytes.buffer.asUint8List(),
          fileName,
        );
    onNavigateToScan();
  }

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return AppColors.error;
      case 'medium':
        return AppColors.warning;
      case 'low':
        return AppColors.success;
      default:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final langCode = ref.watch(languageProvider).languageCode;
    final diseases = DiseaseRepository.getAllDiseases(langCode);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                loc.translate('sample_leaves_title'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.gold.withValues(alpha: 0.15)
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${diseases.length} LEAVES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          loc.translate('sample_leaves_subtitle'),
          style: TextStyle(
            fontSize: 12.5,
            color: isDark ? AppColors.textMuted : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 186,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: diseases.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final disease = diseases[index];
              final severityColor = _severityColor(disease.severity);
              return GestureDetector(
                onTap: () => _handleSampleTap(
                  context,
                  ref,
                  disease.key,
                  '${disease.key}.jpg',
                ),
                child: Container(
                  width: 132,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : AppColors.cardBorder,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black26
                            : AppColors.shadow,
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: Image.asset(
                          'assets/images/samples/${disease.key}.jpg',
                          height: 100,
                          width: 132,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 100,
                            width: 132,
                            color: isDark
                                ? AppColors.darkCardBorder
                                : AppColors.primaryLight,
                            child: const Icon(
                              Icons.eco_rounded,
                              size: 44,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding:
                              const EdgeInsets.fromLTRB(10, 8, 10, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                disease.displayName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: severityColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    disease.severity,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
