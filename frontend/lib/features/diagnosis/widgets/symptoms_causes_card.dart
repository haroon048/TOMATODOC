import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_decorations.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_card.dart';

class SymptomsCausesCard extends StatelessWidget {
  final String description;
  final List<String> symptoms;
  final List<String> prevention;

  const SymptomsCausesCard({
    super.key,
    required this.description,
    required this.symptoms,
    required this.prevention,
  });

  Widget _buildSectionHeader(IconData icon, String title, Color headingColor, bool isDark) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: isDark ? AppColors.primary.withValues(alpha: 0.18) : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 17,
            color: isDark ? AppColors.gold : AppColors.primaryDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: headingColor,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? AppColors.gold : AppColors.textPrimary;
    final bodyColor = isDark ? AppColors.cardBorder : AppColors.textSecondary;
    final dividerColor = isDark ? AppColors.darkCardBorder : AppColors.divider;
    final chevronColor = isDark ? AppColors.gold : AppColors.primaryDark;
    final tileShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDecorations.borderRadiusLg),
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: tileShape,
        collapsedShape: tileShape,
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        iconColor: chevronColor,
        collapsedIconColor: chevronColor,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: _buildSectionHeader(
          Icons.article_outlined,
          loc.translate('disease_overview'),
          headingColor,
          isDark,
        ),
        children: [
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: bodyColor,
              height: 1.55,
            ),
          ),
          if (symptoms.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Divider(color: dividerColor),
            ),
            _buildSectionHeader(
              Icons.check_circle_outline_rounded,
              loc.translate('symptoms_heading'),
              headingColor,
              isDark,
            ),
            const SizedBox(height: 10),
            ...symptoms.map(
              (item) => _buildListItem(
                item,
                Icons.check_circle_outline_rounded,
                isDark ? AppColors.primary : AppColors.primaryDark,
                bodyColor,
              ),
            ),
          ],
          if (prevention.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Divider(color: dividerColor),
            ),
            _buildSectionHeader(
              Icons.shield_outlined,
              loc.translate('prevention_heading'),
              headingColor,
              isDark,
            ),
            const SizedBox(height: 10),
            ...prevention.map(
              (item) => _buildListItem(
                item,
                Icons.shield_outlined,
                isDark ? AppColors.gold : AppColors.primary,
                bodyColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildListItem(String text, IconData icon, Color iconColor, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.5,
                color: textColor,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
