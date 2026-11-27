import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/severity_badge.dart';
import '../../../models/diagnosis_record.dart';

class HistoryItemCard extends StatelessWidget {
  final DiagnosisRecord record;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const HistoryItemCard({
    super.key,
    required this.record,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy • hh:mm a').format(record.timestamp);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: record.imagePath.isNotEmpty && File(record.imagePath).existsSync()
                  ? Image.file(
                      File(record.imagePath),
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 68,
                      height: 68,
                      color: isDark ? AppColors.darkCardBorder : AppColors.primaryLight,
                      child: Icon(
                        Icons.eco_rounded,
                        color: isDark ? AppColors.gold : AppColors.primary,
                        size: 32,
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.diseaseName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${record.confidence.toStringAsFixed(1)}% Confidence',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.primary : AppColors.primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SeverityBadge(severity: record.severity),
                      Text(
                        dateStr,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 22,
                ),
                tooltip: 'Delete',
                onPressed: onDelete,
              ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.gold : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
