import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class ConfidenceBadge extends StatelessWidget {
  final double confidence;
  final String status;

  const ConfidenceBadge({
    super.key,
    required this.confidence,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color bg;
    Color fg;

    if (confidence >= 85 || status.toLowerCase() == 'high') {
      bg = isDark
          ? AppColors.darkSeverityLow.withValues(alpha: 0.15)
          : AppColors.severityLowBg;
      fg = isDark ? AppColors.darkSeverityLow : AppColors.severityLowText;
    } else if (confidence >= 60 || status.toLowerCase() == 'medium') {
      bg = isDark
          ? AppColors.darkSeverityMedium.withValues(alpha: 0.15)
          : AppColors.severityMediumBg;
      fg = isDark
          ? AppColors.darkSeverityMedium
          : AppColors.severityMediumText;
    } else {
      bg = isDark
          ? AppColors.darkSeverityHigh.withValues(alpha: 0.15)
          : AppColors.severityHighBg;
      fg = isDark ? AppColors.darkSeverityHigh : AppColors.severityHigh;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '${confidence.toStringAsFixed(1)}% Confidence',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
