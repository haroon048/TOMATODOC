import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';

/// Modern photo card for the Disease Guide grid: real leaf photo on top
/// with a severity pill, disease name and a category pill below.
/// No long description on the card — details live one tap away.
class DiseaseGridCard extends StatelessWidget {
  final LocalizedDisease disease;
  final String category;
  final bool isDark;
  final VoidCallback onTap;

  const DiseaseGridCard({
    super.key,
    required this.disease,
    required this.category,
    required this.isDark,
    required this.onTap,
  });

  Color _categoryColor() {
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

  Color _severityDotColor() {
    switch (disease.severity.toLowerCase()) {
      case 'high':
        return AppColors.severityHigh;
      case 'medium':
        return AppColors.severityMedium;
      default:
        return AppColors.severityLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHealthy = disease.classIndex == 2;

    return Material(
      color: isDark ? AppColors.darkCard : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isHealthy
              ? AppColors.success.withValues(alpha: 0.5)
              : (isDark ? AppColors.darkCardBorder : AppColors.cardBorder),
          width: 1.5,
        ),
      ),
      elevation: isDark ? 0 : 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Leaf photo with severity pill (top) + category pill (bottom)
            Stack(
              children: [
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: Image.asset(
                    'assets/images/samples/${disease.key}.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : AppColors.primaryLight,
                      child: Icon(
                        isHealthy ? Icons.eco_rounded : Icons.coronavirus_rounded,
                        size: 44,
                        color: isDark ? AppColors.gold : AppColors.primary,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                            color: _severityDotColor(),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isHealthy ? 'Healthy' : disease.severity,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 141),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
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
                              color: _categoryColor(),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Name only, vertically centred — no empty gap under the photo
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      disease.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color:
                            isDark ? AppColors.gold : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
