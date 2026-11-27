import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_decorations.dart';

class HeroScanCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onTap;

  const HeroScanCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                colors: [AppColors.heroGradientStart, AppColors.heroGradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [AppColors.primaryDark, AppColors.homeHeaderDarkEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(AppDecorations.borderRadiusXl),
        border: Border.all(
          color: isDark ? AppColors.gold.withValues(alpha: 0.4) : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppColors.primary.withValues(alpha: 0.2) : AppColors.primaryShadow,
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.psychology_alt_rounded,
                  color: isDark ? AppColors.gold : Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.gold : Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.92),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onTap,
            icon: Icon(
              Icons.center_focus_strong_rounded,
              size: 22,
              color: isDark ? AppColors.textPrimary : AppColors.primaryDark,
            ),
            label: Text(
              buttonText,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 14.5,
                letterSpacing: 0.6,
                color: isDark ? AppColors.textPrimary : AppColors.primaryDark,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppColors.gold : Colors.white,
              foregroundColor: isDark ? AppColors.textPrimary : AppColors.primaryDark,
              minimumSize: const Size(double.infinity, 50),
              elevation: 4,
              shadowColor: isDark ? AppColors.gold.withValues(alpha: 0.4) : Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDecorations.borderRadiusMd),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
