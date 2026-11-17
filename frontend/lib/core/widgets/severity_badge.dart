import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class SeverityBadge extends StatelessWidget {
  final String severity;

  const SeverityBadge({
    super.key,
    required this.severity,
  });

  @override
  Widget build(BuildContext context) {
    final sev = severity.toLowerCase();
    Color bg;
    Color fg;
    String label = severity.toUpperCase();

    if (sev == 'high') {
      bg = AppColors.severityHighBg;
      fg = AppColors.severityHigh;
    } else if (sev == 'medium') {
      bg = AppColors.severityMediumBg;
      fg = AppColors.severityMedium;
    } else if (sev == 'low') {
      bg = AppColors.severityLowBg;
      fg = AppColors.severityLow;
    } else {
      bg = AppColors.severityNoneBg;
      fg = AppColors.severityNone;
      label = 'NONE';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, size: 14, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'SEVERITY: $label',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
