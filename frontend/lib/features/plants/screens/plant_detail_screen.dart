import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../models/diagnosis_record.dart';
import '../../../models/plant.dart';
import '../../../models/prediction_result.dart';
import '../../diagnosis/screens/diagnosis_detail_screen.dart';
import '../../history/providers/history_provider.dart';
import '../providers/plants_provider.dart';

class PlantDetailScreen extends StatefulWidget {
  final Plant plant;

  const PlantDetailScreen({super.key, required this.plant});

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  Plant get _plant {
    final current = context
        .watch<PlantsNotifier>()
        .plants
        .where((p) => p.id == widget.plant.id)
        .toList();
    return current.isEmpty ? widget.plant : current.first;
  }

  Plant _readPlant() {
    final current = context
        .read<PlantsNotifier>()
        .plants
        .where((p) => p.id == widget.plant.id)
        .toList();
    return current.isEmpty ? widget.plant : current.first;
  }

  String _progressKey(PlantProgress progress) {
    switch (progress) {
      case PlantProgress.improved:
        return 'progress_improved';
      case PlantProgress.worsened:
        return 'progress_worsened';
      case PlantProgress.same:
        return 'progress_same';
    }
  }

  Color _progressColor(PlantProgress progress, bool isDark) {
    switch (progress) {
      case PlantProgress.improved:
        return AppColors.success;
      case PlantProgress.worsened:
        return AppColors.error;
      case PlantProgress.same:
        return isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    }
  }

  DiagnosisRecord _localizedRecord(
    DiagnosisRecord record,
    String langCode,
  ) {
    final detail = PredictionDetail.fromClassIndex(
      classIndex: record.predictionDetail.classIndex,
      confidence: record.confidence,
      langCode: langCode,
    );
    return DiagnosisRecord(
      id: record.id,
      imagePath: record.imagePath,
      diseaseName: detail.name,
      confidence: record.confidence,
      severity: detail.severity,
      timestamp: record.timestamp,
      predictionDetail: detail,
      topPredictions: record.topPredictions,
    );
  }

  Future<void> _showLinkScansDialog(
    BuildContext context,
    List<DiagnosisRecord> unlinked,
  ) async {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = <String>{};
    var isSaving = false;
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          elevation: 0,
          backgroundColor: isDark ? AppColors.darkCard : AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.link_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  loc.translate('link_scans_title'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                if (unlinked.isEmpty)
                  Text(
                    loc.translate('no_history_to_link'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.6,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: unlinked.length,
                      itemBuilder: (_, index) {
                        final record = unlinked[index];
                        final checked = selected.contains(record.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: checked
                                ? AppColors.primary.withValues(alpha: 0.12)
                                : isDark
                                    ? AppColors.darkCardBorder
                                    : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: isSaving
                                  ? null
                                  : () {
                                      setDialogState(() {
                                        if (checked) {
                                          selected.remove(record.id);
                                        } else {
                                          selected.add(record.id);
                                        }
                                      });
                                    },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: checked,
                                      activeColor: AppColors.primary,
                                      onChanged: isSaving
                                          ? null
                                          : (value) {
                                              setDialogState(() {
                                                if (value == true) {
                                                  selected.add(record.id);
                                                } else {
                                                  selected.remove(record.id);
                                                }
                                              });
                                            },
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            record.diseaseName,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? AppColors.darkTextPrimary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            DateFormat(
                                              'dd MMM yyyy',
                                            ).format(record.timestamp),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isDark
                                                  ? AppColors
                                                      .darkTextSecondary
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: isSaving || unlinked.isEmpty
                        ? null
                        : () async {
                            if (selected.isEmpty) {
                              Navigator.of(dialogContext).pop(true);
                              return;
                            }
                            setDialogState(() => isSaving = true);
                            try {
                              await context
                                  .read<PlantsNotifier>()
                                  .linkScans(
                                    _readPlant().id,
                                    selected.toList(),
                                  );
                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop(true);
                              }
                            } catch (_) {
                              setDialogState(() => isSaving = false);
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            loc.translate('btn_save'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  child: Text(
                    loc.translate('btn_cancel'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showReminderDialog(
    BuildContext context,
    DiagnosisRecord record,
  ) async {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    var isSaving = false;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          elevation: 0,
          backgroundColor: isDark ? AppColors.darkCard : AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.alarm_add_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  loc.translate('btn_set_reminder'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                if (isSaving)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(),
                  )
                else
                  ...[3, 7, 14].map((days) {
                    final key = days == 3
                        ? 'reminder_days_3'
                        : days == 7
                            ? 'reminder_days_7'
                            : 'reminder_days_14';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            setDialogState(() => isSaving = true);
                            try {
                              await context
                                  .read<PlantsNotifier>()
                                  .addReminder(
                                    plant: _readPlant(),
                                    record: record,
                                    days: days,
                                  );
                              if (dialogContext.mounted) {
                                Navigator.of(dialogContext).pop(true);
                              }
                            } catch (_) {
                              setDialogState(() => isSaving = false);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Center(
                              child: Text(
                                loc.translate(key),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  child: Text(
                    loc.translate('btn_cancel'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    final notifier = context.read<PlantsNotifier>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          loc.translate(
            notifier.lastNotificationScheduled
                ? 'reminder_saved'
                : 'reminder_notifications_off',
          ),
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final langCode = loc.locale.languageCode;
    final history = context.watch<HistoryNotifier>();
    final plantsNotifier = context.watch<PlantsNotifier>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final plant = _plant;
    final timeline = Plant.linkedRecords(plant, history.records);
    final progress = Plant.progressFor(timeline);
    final unlinked = history.records
        .where((record) => !plant.scanIds.contains(record.id))
        .toList();
    final plantReminders = plantsNotifier.remindersForPlant(plant.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(plant.name),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : AppColors.cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      color: _progressColor(progress, isDark),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.translate('progress_label'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            loc.translate(_progressKey(progress)),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: _progressColor(progress, isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loc.translate('plant_scans_title'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.textPrimary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showLinkScansDialog(context, unlinked),
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: Text(loc.translate('plant_link_scans')),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (timeline.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : AppColors.cardBorder,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.eco_rounded,
                        size: 40,
                        color: isDark
                            ? AppColors.textSecondary
                            : AppColors.textMuted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loc.translate('plant_no_scans'),
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textMuted
                              : AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loc.translate('plant_no_scans_sub'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textMuted
                              : AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...timeline.map((record) {
                  final localized = _localizedRecord(record, langCode);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCard
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkCardBorder
                              : AppColors.cardBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => DiagnosisDetailScreen(
                                    record: localized,
                                  ),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child:
                                      record.imagePath.isNotEmpty &&
                                          File(
                                            record.imagePath,
                                          ).existsSync()
                                      ? Image.file(
                                          File(record.imagePath),
                                          width: 68,
                                          height: 68,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          width: 68,
                                          height: 68,
                                          color: isDark
                                              ? AppColors.darkCardBorder
                                              : AppColors.primaryLight,
                                          child: Icon(
                                            Icons.eco_rounded,
                                            color: isDark
                                                ? AppColors.gold
                                                : AppColors.primary,
                                            size: 32,
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        localized.diseaseName,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? AppColors.gold
                                              : AppColors.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${record.confidence.toStringAsFixed(1)}% • ${DateFormat('dd MMM yyyy • hh:mm a').format(record.timestamp)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => context
                                      .read<PlantsNotifier>()
                                      .unlinkScan(plant.id, record.id),
                                  icon: const Icon(
                                    Icons.link_off_rounded,
                                    color: AppColors.error,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _showReminderDialog(context, record),
                              icon: const Icon(
                                Icons.alarm_add_rounded,
                                size: 18,
                              ),
                              label: Text(
                                loc.translate('btn_set_reminder'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),
              Text(
                loc.translate('reminder_title'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              if (plantReminders.isEmpty)
                Text(
                  loc.translate('reminder_no_reminders'),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                )
              else
                ...plantReminders.map((reminder) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCard
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkCardBorder
                              : AppColors.cardBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.alarm_rounded,
                            color: AppColors.warning,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${reminder.note} • ${loc.translate('reminder_due')}: ${DateFormat('dd MMM yyyy').format(reminder.dueDate)}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          IconButton(
                            onPressed: () => context
                                .read<PlantsNotifier>()
                                .deleteReminder(reminder.id),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 12),
              AppButton(
                text: loc.translate('plant_link_scans'),
                isOutlined: true,
                icon: Icons.link_rounded,
                onPressed: () => _showLinkScansDialog(context, unlinked),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
