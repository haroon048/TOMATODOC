import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../../models/diagnosis_record.dart';
import '../../../models/prediction_result.dart';
import '../../diagnosis/screens/diagnosis_detail_screen.dart';
import '../providers/history_provider.dart';
import '../widgets/history_item_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final history = context.watch<HistoryNotifier>();
    final hasRecords = history.records.isNotEmpty;

    final Widget historyBody;
    if (history.isLoading) {
      historyBody = const Center(child: CircularProgressIndicator());
    } else if (history.error != null) {
      historyBody = EmptyStateWidget(
        icon: Icons.error_outline_rounded,
        title: loc.translate('error_general'),
        subtitle: loc.translate('error_general'),
      );
    } else {
      final records = history.records;
      final filtered = records.where((r) {
        if (_searchQuery.isEmpty) return true;
        final nameMatch = r.diseaseName.toLowerCase().contains(_searchQuery);
        final dateMatch = DateFormat(
          'dd MMM yyyy',
        ).format(r.timestamp).toLowerCase().contains(_searchQuery);
        return nameMatch || dateMatch;
      }).toList();

      if (filtered.isEmpty) {
        historyBody = EmptyStateWidget(
          icon: Icons.history_rounded,
          title: loc.translate('empty_history'),
          subtitle: loc.translate('empty_history_sub'),
        );
      } else {
        // Group by Today, Yesterday, Earlier
        final todayList = <DiagnosisRecord>[];
        final yesterdayList = <DiagnosisRecord>[];
        final earlierList = <DiagnosisRecord>[];

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final yesterday = today.subtract(const Duration(days: 1));

        for (var rec in filtered) {
          final recDate = DateTime(
            rec.timestamp.year,
            rec.timestamp.month,
            rec.timestamp.day,
          );
          if (recDate.isAtSameMomentAs(today)) {
            todayList.add(rec);
          } else if (recDate.isAtSameMomentAs(yesterday)) {
            yesterdayList.add(rec);
          } else {
            earlierList.add(rec);
          }
        }

        historyBody = ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          children: [
            if (todayList.isNotEmpty) ...[
              _buildGroupHeader(loc.translate('today_group')),
              ...todayList.map((rec) => _buildItem(context, rec)),
            ],
            if (yesterdayList.isNotEmpty) ...[
              _buildGroupHeader(loc.translate('yesterday_group')),
              ...yesterdayList.map((rec) => _buildItem(context, rec)),
            ],
            if (earlierList.isNotEmpty) ...[
              _buildGroupHeader(loc.translate('earlier_group')),
              ...earlierList.map((rec) => _buildItem(context, rec)),
            ],
          ],
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('history_title')),
        actions: [
          if (hasRecords)
            IconButton(
              onPressed: () => _showClearHistoryDialog(context),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
              tooltip: loc.translate('clear_history_label'),
            ),
          const ThemeToggleButton(isCompact: true),
          const LanguageSelectorButton(isCompact: true),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        left: false,
        right: false,
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 12.0,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() => _searchQuery = val.trim().toLowerCase());
                },
                decoration: InputDecoration(
                  hintText: loc.translate('search_history_hint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),

            if (history.isNotSynced && !history.isLoading)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 18,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          loc.translate('history_not_synced'),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.read<HistoryNotifier>().loadHistory(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          loc.translate('btn_retry'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // History Records List
            Expanded(child: historyBody),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.textMuted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, DiagnosisRecord record) {
    final langCode = AppLocalizations.of(context).locale.languageCode;
    final localizedDetail = PredictionDetail.fromClassIndex(
      classIndex: record.predictionDetail.classIndex,
      confidence: record.confidence,
      langCode: langCode,
    );
    final localizedRecord = DiagnosisRecord(
      id: record.id,
      imagePath: record.imagePath,
      diseaseName: localizedDetail.name,
      confidence: record.confidence,
      severity: localizedDetail.severity,
      timestamp: record.timestamp,
      predictionDetail: localizedDetail,
      topPredictions: record.topPredictions,
    );
    return HistoryItemCard(
      record: localizedRecord,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DiagnosisDetailScreen(record: localizedRecord),
          ),
        );
      },
      onDelete: () => _confirmDelete(context, record),
    );
  }

  Future<void> _showClearHistoryDialog(BuildContext context) async {
    final loc = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      icon: Icons.delete_sweep_rounded,
      iconGradient: const [AppColors.error, AppColors.errorDeep],
      title: loc.translate('confirm_clear_title'),
      body: loc.translate('confirm_clear_body'),
      confirmLabel: loc.translate('btn_clear'),
      cancelLabel: loc.translate('btn_cancel'),
      confirmColor: AppColors.error,
    );
    if (confirmed && context.mounted) {
      await context.read<HistoryNotifier>().clearAll();
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DiagnosisRecord record,
  ) async {
    final loc = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      icon: Icons.delete_outline_rounded,
      iconGradient: const [AppColors.error, AppColors.errorDeep],
      title: loc.translate('delete_record_title'),
      body: '“${record.diseaseName}” ${loc.translate('delete_record_body')}',
      confirmLabel: loc.translate('btn_delete'),
      cancelLabel: loc.translate('btn_cancel'),
      confirmColor: AppColors.error,
    );
    if (confirmed && context.mounted) {
      await context.read<HistoryNotifier>().deleteRecord(record.id);
    }
  }
}
