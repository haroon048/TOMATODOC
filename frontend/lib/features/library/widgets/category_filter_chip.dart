import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// Modern filter pill for the Disease Guide: colored dot + label,
/// no count clutter, no checkmark. Selected = filled primary.
class CategoryFilterChip extends StatelessWidget {
  final String label;
  final Color dotColor;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const CategoryFilterChip({
    super.key,
    required this.label,
    required this.dotColor,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.gold : AppColors.primaryDark)
              : (isDark ? AppColors.darkCard : AppColors.surface),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : (isDark
                    ? AppColors.darkCardBorder
                    : AppColors.cardBorder),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: selected
                    ? (isDark ? AppColors.textPrimary : Colors.white)
                    : dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.w600,
                color: selected
                    ? (isDark ? AppColors.textPrimary : Colors.white)
                    : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
