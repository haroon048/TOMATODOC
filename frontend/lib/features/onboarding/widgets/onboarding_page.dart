import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../models/onboarding_item.dart';

class OnboardingPage extends StatelessWidget {
  final OnboardingItem item;

  const OnboardingPage({super.key, required this.item});

  Widget _corner({
    required bool top,
    required bool start,
    required Color color,
    required bool isRtl,
  }) {
    final onStartSide = isRtl ? !start : start;
    return Positioned.directional(
      textDirection:
          isRtl ? TextDirection.rtl : TextDirection.ltr,
      top: top ? 14 : null,
      bottom: top ? null : 14,
      start: start ? 14 : null,
      end: start ? null : 14,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border(
            top: top
                ? BorderSide(color: color, width: 3)
                : BorderSide.none,
            bottom: top
                ? BorderSide.none
                : BorderSide(color: color, width: 3),
            left: onStartSide
                ? BorderSide(color: color, width: 3)
                : BorderSide.none,
            right: onStartSide
                ? BorderSide.none
                : BorderSide(color: color, width: 3),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;
    final cardHeight = (screenHeight * 0.36).clamp(240.0, 300.0);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Container(
              height: cardHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? const [
                          AppColors.onboardingDarkStart,
                          AppColors.onboardingDarkEnd,
                        ]
                      : const [
                          AppColors.onboardingLightStart,
                          AppColors.onboardingLightEnd,
                        ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : AppColors.primary.withValues(alpha: 0.15),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.3)
                        : AppColors.primary.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image.asset(
                        item.imagePath,
                        fit: BoxFit.contain,
                      ),
                    ),
                    _corner(top: true, start: true, color: AppColors.primary, isRtl: Directionality.of(context) == TextDirection.rtl),
                    _corner(top: true, start: false, color: AppColors.primary, isRtl: Directionality.of(context) == TextDirection.rtl),
                    _corner(top: false, start: true, color: AppColors.primary, isRtl: Directionality.of(context) == TextDirection.rtl),
                    _corner(top: false, start: false, color: AppColors.primary, isRtl: Directionality.of(context) == TextDirection.rtl),
                    if (item.badgeLabel != null)
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkCard.withValues(alpha: 0.9)
                                  : Colors.white.withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.autorenew_rounded,
                                  size: 16,
                                  color: AppColors.primaryDark,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  item.badgeLabel!,
                                  style: const TextStyle(
                                    color: AppColors.primaryDark,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              item.title,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              item.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.5,
                height: 1.6,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
