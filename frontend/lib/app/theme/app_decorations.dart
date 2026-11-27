import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppDecorations {
  static const double borderRadiusSm = 8.0;
  static const double borderRadiusMd = 12.0;
  static const double borderRadiusLg = 16.0;
  static const double borderRadiusXl = 24.0;

  static BoxDecoration get cardDecoration => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(borderRadiusLg),
        border: Border.all(color: AppColors.cardBorder, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      );

  static BoxDecoration get heroCardDecoration => BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadiusXl),
        boxShadow: const [
          BoxShadow(
            color: AppColors.deepGreenShadow,
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      );

  static BoxDecoration get inputDecoration => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(borderRadiusMd),
        border: Border.all(color: AppColors.cardBorder),
      );
}
