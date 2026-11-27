import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? textColor;

  /// When true, renders just the row (no outer card/border/margin) so
  /// several tiles can live inside one grouped card with dividers.
  final bool grouped;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.textColor,
    this.grouped = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.surface;
    final cardBorderColor = isDark ? AppColors.darkCardBorder : AppColors.cardBorder;
    final primaryTextColor = textColor ?? (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    final secondaryTextColor =
        isDark ? AppColors.darkTextMuted : AppColors.textSecondary;
    final effectiveIconColor = iconColor ?? (isDark ? AppColors.gold : AppColors.primary);

    final tile = ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: effectiveIconColor.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: effectiveIconColor,
          size: 22,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: primaryTextColor,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12.5,
                color: secondaryTextColor,
              ),
            )
          : null,
      trailing: trailing ??
          (onTap != null
              ? Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                )
              : null),
    );

    if (grouped) {
      return Material(
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: tile,
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cardBorderColor, width: 1.2),
        ),
        elevation: isDark ? 0 : 1,
        child: tile,
      ),
    );
  }
}
