import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_decorations.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/prediction_result.dart';

class TopPredictionsCard extends StatelessWidget {
  final List<TopPredictionItem> topPredictions;

  const TopPredictionsCard({
    super.key,
    required this.topPredictions,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (topPredictions.isEmpty) return const SizedBox.shrink();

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
        childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: isDark ? AppColors.primary.withValues(alpha: 0.18) : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.bar_chart_rounded,
                size: 17,
                color: isDark ? AppColors.gold : AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                loc.translate('top_predictions'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        children: [
          ...topPredictions.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final percent = (item.confidence / 100).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.primary.withValues(alpha: 0.18) : AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.primary : AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${item.confidence.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.primary : AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: percent,
                            minHeight: 9,
                            backgroundColor: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              percent > 0.5
                                  ? (isDark ? AppColors.primary : AppColors.primaryDark)
                                  : (isDark ? AppColors.gold : AppColors.accent),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
