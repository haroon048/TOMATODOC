import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';

class InvalidTomatoDialog extends StatelessWidget {
  final bool isServiceError;
  final String title;
  final String message;
  final String? detectedSubject;
  final VoidCallback onTryAnother;
  final VoidCallback? onRetry;

  const InvalidTomatoDialog({
    super.key,
    this.isServiceError = false,
    required this.title,
    required this.message,
    this.detectedSubject,
    required this.onTryAnother,
    this.onRetry,
  });

  static Future<void> show({
    required BuildContext context,
    required bool isServiceError,
    required String title,
    required String message,
    String? detectedSubject,
    required VoidCallback onTryAnother,
    VoidCallback? onRetry,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => InvalidTomatoDialog(
        isServiceError: isServiceError,
        title: title,
        message: message,
        detectedSubject: detectedSubject,
        onTryAnother: () {
          Navigator.of(ctx).pop();
          onTryAnother();
        },
        onRetry: onRetry != null
            ? () {
                Navigator.of(ctx).pop();
                onRetry();
              }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color badgeBg = isServiceError
        ? Colors.orange.withValues(alpha: 0.15)
        : Colors.amber.withValues(alpha: 0.15);

    final Color badgeIconColor = isServiceError ? Colors.orange : Colors.amber.shade700;

    final IconData icon = isServiceError
        ? Icons.wifi_off_rounded
        : Icons.warning_amber_rounded;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? AppColors.gold.withValues(alpha: 0.4)
                    : AppColors.cardBorder,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Warning Icon Badge
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: badgeBg,
                shape: BoxShape.circle,
                border: Border.all(color: badgeIconColor.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Icon(
                icon,
                color: badgeIconColor,
                size: 38,
              ),
            ),
            const SizedBox(height: 18),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.gold : AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 12),

            // Detected Subject Badge if available
            if (detectedSubject != null && detectedSubject!.trim().isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.iconBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 15,
                      color: isDark ? AppColors.gold : AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${AppLocalizations.of(context).translate('detected_label')} $detectedSubject',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Explanation Message
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.45,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                if (onRetry != null) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: BorderSide(
                          color: isDark ? AppColors.gold : AppColors.primary,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: onRetry,
                      icon: Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: isDark ? AppColors.gold : AppColors.primary,
                      ),
                      label: Text(
                        AppLocalizations.of(context).translate('btn_try_again'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: onTryAnother,
                    icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                    label: Text(
                      AppLocalizations.of(context).translate(
                        onRetry != null
                            ? 'btn_new_image'
                            : 'btn_try_another_image',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
          ),
          Positioned.directional(
            textDirection: Directionality.of(context),
            top: 8,
            end: 8,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded, size: 20),
              tooltip: AppLocalizations.of(context).translate('btn_cancel'),
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

