import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_localizations.dart';

/// Modern photo card for the Disease Guide grid: the leaf photo fills
/// the whole card and the disease name sits on a dark gradient at the
/// bottom of the photo — no empty white area under the image at all.
/// Severity pill floats top-left. Details live one tap away.
class DiseaseGridCard extends StatelessWidget {
  final LocalizedDisease disease;
  final bool isDark;
  final VoidCallback onTap;

  const DiseaseGridCard({
    super.key,
    required this.disease,
    required this.isDark,
    required this.onTap,
  });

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
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Leaf photo fills the card
            Image.asset(
              'assets/images/samples/${disease.key}.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: isDark
                    ? AppColors.darkCardBorder
                    : AppColors.primaryLight,
                child: Icon(
                  isHealthy
                      ? Icons.eco_rounded
                      : Icons.coronavirus_rounded,
                  size: 44,
                  color: isDark ? AppColors.gold : AppColors.primary,
                ),
              ),
            ),
            // Bottom gradient so the name reads on any photo
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 76,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color.fromRGBO(0, 0, 0, 0.75),
                    ],
                  ),
                ),
              ),
            ),
            // Severity pill, top-left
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
                      isHealthy
                          ? AppLocalizations.of(context).translate('cat_healthy')
                          : disease.severity,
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
            // Disease name on the gradient, bottom-left
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                disease.displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
