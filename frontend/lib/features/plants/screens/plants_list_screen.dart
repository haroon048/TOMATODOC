import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../models/plant.dart';
import '../providers/plants_provider.dart';
import 'plant_detail_screen.dart';

class PlantsListScreen extends StatefulWidget {
  const PlantsListScreen({super.key});

  @override
  State<PlantsListScreen> createState() => _PlantsListScreenState();
}

class _PlantsListScreenState extends State<PlantsListScreen> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _showAddPlantDialog(BuildContext context) async {
    final loc = AppLocalizations.of(context);
    _nameController.clear();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.translate('add_plant_title')),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: loc.translate('plant_name_label'),
            hintText: loc.translate('plant_name_hint'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(loc.translate('btn_cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(loc.translate('btn_add_plant')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await context.read<PlantsNotifier>().addPlant(name);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.translate('plant_created')),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _confirmDeletePlant(BuildContext context, Plant plant) async {
    final loc = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      icon: Icons.delete_outline_rounded,
      iconGradient: const [AppColors.error, AppColors.errorDeep],
      title: loc.translate('delete_plant_title'),
      body: '\u201c${plant.name}\u201d ${loc.translate('delete_plant_body')}',
      confirmLabel: loc.translate('btn_delete'),
      cancelLabel: loc.translate('btn_cancel'),
      confirmColor: AppColors.error,
    );
    if (confirmed && context.mounted) {
      await context.read<PlantsNotifier>().deletePlant(plant.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final plantsNotifier = context.watch<PlantsNotifier>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('my_plants_title')),
      ),
      body: SafeArea(
        child: plantsNotifier.isLoading
            ? const Center(child: CircularProgressIndicator())
            : plantsNotifier.plants.isEmpty &&
                    plantsNotifier.reminders.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.eco_rounded,
                    title: loc.translate('my_plants_empty'),
                    subtitle: loc.translate('my_plants_empty_sub'),
                    buttonText: loc.translate('btn_add_plant'),
                    onButtonPressed: () => _showAddPlantDialog(context),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20.0),
                    children: [
                      if (plantsNotifier.upcomingReminders.isNotEmpty) ...[
                        Text(
                          loc.translate('reminder_upcoming'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.gold
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...plantsNotifier.upcomingReminders.map((reminder) {
                          final plant = plantsNotifier.plants
                              .where((p) => p.id == reminder.plantId)
                              .toList();
                          final plantName = plant.isEmpty
                              ? ''
                              : plant.first.name;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Container(
                              padding: const EdgeInsets.all(14),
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
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.warning
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.alarm_rounded,
                                      color: AppColors.warning,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          plantName,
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
                                          reminder.note,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${loc.translate('reminder_due')}: ${DateFormat('dd MMM yyyy').format(reminder.dueDate)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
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
                      ],
                      ...plantsNotifier.plants.map((plant) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Material(
                            color: isDark
                                ? AppColors.darkCard
                                : AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: isDark
                                    ? AppColors.darkCardBorder
                                    : AppColors.cardBorder,
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PlantDetailScreen(plant: plant),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.gold
                                                .withValues(alpha: 0.15)
                                            : AppColors.primaryLight,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.eco_rounded,
                                        color: isDark
                                            ? AppColors.gold
                                            : AppColors.primary,
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            plant.name,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? AppColors.gold
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${plant.scanIds.length} ${loc.translate('plant_scans_title')} • ${DateFormat('dd MMM yyyy').format(plant.createdAt)}',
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
                                      onPressed: () =>
                                          _confirmDeletePlant(context, plant),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.error,
                                        size: 20,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      AppButton(
                        text: loc.translate('btn_add_plant'),
                        icon: Icons.add_rounded,
                        onPressed: () => _showAddPlantDialog(context),
                      ),
                    ],
                  ),
      ),
    );
  }
}
