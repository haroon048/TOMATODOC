import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/theme_provider.dart';

class ThemeToggleButton extends StatelessWidget {
  final bool isCompact;

  const ThemeToggleButton({
    super.key,
    this.isCompact = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isCompact) {
      return IconButton(
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: Container(
            key: ValueKey<bool>(isDark),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.goldLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? AppColors.gold : AppColors.goldDark,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppColors.gold.withValues(alpha: 0.25) : AppColors.goldDark.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                  size: 15,
                  color: isDark ? AppColors.gold : AppColors.goldDark,
                ),
                const SizedBox(width: 4),
                Text(
                  isDark ? 'DARK' : 'LIGHT',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: isDark ? AppColors.gold : AppColors.goldDark,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ),
        tooltip: isDark ? 'Click for Light Mode' : 'Click for Dark Mode',
        onPressed: () {
          context.read<ThemeModeNotifier>().setThemeMode(
            isDark ? ThemeMode.light : ThemeMode.dark,
          );
        },
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          context.read<ThemeModeNotifier>().setThemeMode(
            isDark ? ThemeMode.light : ThemeMode.dark,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.goldLight,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? AppColors.gold : AppColors.goldDark,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                size: 18,
                color: isDark ? AppColors.gold : AppColors.goldDark,
              ),
              const SizedBox(width: 8),
              Text(
                isDark ? 'Dark Mode' : 'Light Mode',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.goldDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
