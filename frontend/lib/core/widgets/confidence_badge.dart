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
    Color bg;
    Color fg;

    if (confidence >= 85 || status.toLowerCase() == 'high') {
      bg = AppColors.severityLowBg;
      fg = AppColors.severityLow;
    } else if (confidence >= 60 || status.toLowerCase() == 'medium') {
      bg = AppColors.severityMediumBg;
      fg = AppColors.severityMedium;
    } else {
      bg = AppColors.severityHighBg;
      fg = AppColors.severityHigh;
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
