import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import 'treatment_section_card.dart';

/// Titled checklist card for the Treatment screen: one row per item,
/// either numbered circles (safety) or an icon badge (symptoms,
/// prevention). Built on [TreatmentSectionCard].
class InfoListCard extends StatelessWidget {
  final Color accent;
  final Color tint;
  final IconData icon;
  final String title;
  final List<String> items;
  final IconData itemIcon;
  final bool numbered;

  const InfoListCard({
    super.key,
    required this.accent,
    required this.tint,
    required this.icon,
    required this.title,
    required this.items,
    this.itemIcon = Icons.check_circle_rounded,
    this.numbered = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TreatmentSectionCard(
      accent: accent,
      tint: tint,
      icon: icon,
      title: title,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isDark
                        ? accent.withValues(alpha: 0.2)
                        : tint,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: numbered
                        ? Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : accent,
                            ),
                          )
                        : Icon(
                            itemIcon,
                            size: 14,
                            color: isDark ? AppColors.gold : accent,
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    items[i],
                    style: TextStyle(
                      fontSize: 13.5,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            if (i < items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
