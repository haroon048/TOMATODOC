import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';

/// Live backend reachability: green = the server answered /health,
/// red = unreachable, spinner = checking. The screen owns the check;
/// this widget only renders the state.
enum BackendStatus { checking, wakingUp, connected, unreachable }

class BackendStatusRow extends StatelessWidget {
  final BackendStatus status;
  final VoidCallback onRefresh;

  const BackendStatusRow({
    super.key,
    required this.status,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color dotColor;
    final String label;
    switch (status) {
      case BackendStatus.connected:
        dotColor = AppColors.success;
        label = loc.translate('backend_status_connected');
        break;
      case BackendStatus.unreachable:
        dotColor = AppColors.error;
        label = loc.translate('backend_status_unreachable');
        break;
      case BackendStatus.wakingUp:
        dotColor = AppColors.warning;
        label = loc.translate('backend_status_waking_up');
        break;
      case BackendStatus.checking:
        dotColor = AppColors.textMuted;
        label = loc.translate('backend_status_checking');
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (status == BackendStatus.checking ||
              status == BackendStatus.wakingUp)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          IconButton(
            onPressed: onRefresh,
            icon: Icon(
              Icons.refresh_rounded,
              size: 20,
              color: isDark ? AppColors.gold : AppColors.primary,
            ),
            tooltip: label,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
