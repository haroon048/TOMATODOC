import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_provider.dart';
import '../../settings/widgets/language_selector_dialog.dart';

/// Home screen header (Nov 17, 2026). Replaces the old AppBar (logo +
/// title + two wide pills) and the plain WelcomeBanner: one clean row
/// with a gradient avatar, the greeting, and two small circular action
/// buttons (theme + language).
class HomeHeader extends ConsumerWidget {
  final String userName;
  final String subtitle;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.subtitle,
  });

  Widget _circleButton({
    required bool isDark,
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
        ),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(
          icon,
          size: 20,
          color: isDark ? AppColors.gold : AppColors.primary,
        ),
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDarkMode = ref.watch(themeModeProvider) == ThemeMode.dark;
    final initial =
        userName.isNotEmpty ? userName[0].toUpperCase() : 'F';

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $userName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.gold : AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _circleButton(
          isDark: isDark,
          icon: isDarkMode
              ? Icons.light_mode_rounded
              : Icons.dark_mode_rounded,
          tooltip: isDarkMode ? 'Light mode' : 'Dark mode',
          onTap: () => ref.read(themeModeProvider.notifier).toggleTheme(),
        ),
        const SizedBox(width: 8),
        _circleButton(
          isDark: isDark,
          icon: Icons.translate_rounded,
          tooltip: 'Change language',
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => const LanguageSelectorDialog(),
            );
          },
        ),
      ],
    );
  }
}
