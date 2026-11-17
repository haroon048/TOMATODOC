import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';

/// Light / Dark segmented control: two pills in one rounded container,
/// the selected one filled with the brand colour. Used on Settings.
class ThemeSegmentedControl extends StatelessWidget {
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;
  final bool isDark;

  const ThemeSegmentedControl({
    super.key,
    required this.mode,
    required this.onChanged,
    required this.isDark,
  });

  Widget _option({
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 44,
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? AppColors.gold : AppColors.primary)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? Colors.white
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textMuted),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      selected ? FontWeight.bold : FontWeight.w600,
                  color: selected
                      ? Colors.white
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          _option(
            selected: mode != ThemeMode.dark,
            icon: Icons.light_mode_rounded,
            label: loc.translate('theme_light'),
            onTap: () => onChanged(ThemeMode.light),
          ),
          _option(
            selected: mode == ThemeMode.dark,
            icon: Icons.dark_mode_rounded,
            label: loc.translate('theme_dark'),
            onTap: () => onChanged(ThemeMode.dark),
          ),
        ],
      ),
    );
  }
}
