import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? AppColors.gold : AppColors.textPrimary;
    final bodyColor = isDark ? AppColors.cardBorder : AppColors.textSecondary;
    final dividerColor = isDark ? AppColors.darkCardBorder : AppColors.divider;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview Description
          Text(
            loc.translate('disease_overview'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: headingColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: bodyColor,
              height: 1.45,
            ),
          ),

          if (symptoms.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: dividerColor),
            ),
            Text(
              loc.translate('symptoms_heading'),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 8),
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
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: dividerColor),
            ),
            Text(
              loc.translate('prevention_heading'),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 8),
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
      padding: const EdgeInsets.only(bottom: 6.0),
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
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
