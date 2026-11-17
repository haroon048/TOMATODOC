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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final langCode = ref.watch(languageProvider).languageCode;
    final diseases = DiseaseRepository.getAllDiseases(langCode);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.translate('sample_leaves_title'),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          loc.translate('sample_leaves_subtitle'),
          style: TextStyle(
            fontSize: 12.5,
            color: isDark ? AppColors.textMuted : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: diseases.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final disease = diseases[index];
              return GestureDetector(
                onTap: () => _handleSampleTap(
                  context,
                  ref,
                  disease.key,
                  '${disease.key}.jpg',
                ),
                child: Container(
                  width: 112,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : AppColors.cardBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14),
                        ),
                        child: Image.asset(
                          'assets/images/samples/${disease.key}.jpg',
                          height: 84,
                          width: 112,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          disease.displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.white
                                : AppColors.textPrimary,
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
