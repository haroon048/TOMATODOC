import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../../models/diagnosis_record.dart';
import '../../diagnosis/screens/diagnosis_detail_screen.dart';
import '../providers/history_provider.dart';
import '../widgets/history_item_card.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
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
    final historyAsync = ref.watch(historyProvider);
    final hasRecords = historyAsync.maybeWhen(
      data: (records) => records.isNotEmpty,
      orElse: () => false,
    );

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
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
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

            // History Records List
            Expanded(
              child: historyAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, __) => EmptyStateWidget(
                  icon: Icons.error_outline_rounded,
                  title: loc.translate('error_general'),
                  subtitle: e.toString(),
                ),
                data: (records) {
                  final filtered = records.where((r) {
                    if (_searchQuery.isEmpty) return true;
                    final nameMatch = r.diseaseName.toLowerCase().contains(_searchQuery);
                    final dateMatch = DateFormat('dd MMM yyyy').format(r.timestamp).toLowerCase().contains(_searchQuery);
                    return nameMatch || dateMatch;
                  }).toList();

                  if (filtered.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.history_rounded,
                      title: loc.translate('empty_history'),
                      subtitle: loc.translate('empty_history_sub'),
                    );
                  }

                  // Group by Today, Yesterday, Earlier
                  final todayList = <DiagnosisRecord>[];
                  final yesterdayList = <DiagnosisRecord>[];
                  final earlierList = <DiagnosisRecord>[];

                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final yesterday = today.subtract(const Duration(days: 1));

                  for (var rec in filtered) {
                    final recDate = DateTime(rec.timestamp.year, rec.timestamp.month, rec.timestamp.day);
                    if (recDate.isAtSameMomentAs(today)) {
                      todayList.add(rec);
                    } else if (recDate.isAtSameMomentAs(yesterday)) {
                      yesterdayList.add(rec);
                    } else {
                      earlierList.add(rec);
                    }
                  }

                  return ListView(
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
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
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
    return HistoryItemCard(
      record: record,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DiagnosisDetailScreen(record: record),
          ),
        );
      },
      onDelete: () => _confirmDelete(context, record),
    );
  }

  void _showClearHistoryDialog(BuildContext context) {
    final loc = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('confirm_clear_title')),
        content: Text(loc.translate('confirm_clear_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('btn_cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              await ref.read(historyProvider.notifier).clearAll();
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(loc.translate('btn_clear')),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, DiagnosisRecord record) {
    final loc = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('delete_record_title')),
        content: Text(
          '“${record.diseaseName}” ${loc.translate('delete_record_body')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('btn_cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              await ref.read(historyProvider.notifier).deleteRecord(record.id);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(loc.translate('btn_delete')),
          ),
        ],
      ),
    );
  }
}
