import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../history/providers/history_provider.dart';
import '../services/csv_share_service.dart';
import '../utils/farm_analytics.dart';

class FarmDashboardScreen extends StatefulWidget {
  const FarmDashboardScreen({super.key});

  @override
  State<FarmDashboardScreen> createState() => _FarmDashboardScreenState();
}

class _FarmDashboardScreenState extends State<FarmDashboardScreen> {
  bool _thisMonthOnly = false;
  bool _exporting = false;
  final CsvShareService _csvShareService = CsvShareService();

  static const List<Color> _pieColors = [
    AppColors.primary,
    AppColors.gold,
    AppColors.info,
    AppColors.severityHigh,
    AppColors.severityMedium,
    AppColors.darkTextMuted,
  ];

  Future<void> _exportCsv(BuildContext context) async {
    if (_exporting) return;
    final loc = AppLocalizations.of(context);
    setState(() => _exporting = true);
    final records = context.read<HistoryNotifier>().records;
    final result = await _csvShareService.exportAndShare(records);
    if (!context.mounted) return;
    setState(() => _exporting = false);
    final message = switch (result) {
      CsvExportResult.shared => loc.translate('farm_dashboard_export_done'),
      CsvExportResult.webUnsupported =>
        loc.translate('farm_dashboard_export_web_unsupported'),
      CsvExportResult.failed =>
        loc.translate('farm_dashboard_export_failed'),
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildSummaryTile(
    BuildContext context,
    String value,
    String label,
    String? subLabel,
    bool isDark,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: isDark ? AppColors.gold : AppColors.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
            if (subLabel != null) ...[
              const SizedBox(height: 2),
              Text(
                subLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: isDark
                      ? AppColors.darkTextMuted
                      : AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    String title,
    Widget child,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).languageCode;
    final history = context.watch<HistoryNotifier>();
    final now = DateTime.now();

    final allRecords = history.records;
    final records = _thisMonthOnly
        ? allRecords
              .where(
                (r) => r.timestamp.year == now.year && r.timestamp.month == now.month,
              )
              .toList()
        : allRecords;

    final stats = FarmAnalytics.computeStats(records, now: now);
    final monthly = FarmAnalytics.scansPerMonth(
      records,
      months: 6,
      now: now,
      locale: locale,
    );
    final distribution = FarmAnalytics.diseaseDistribution(
      records,
      otherLabel: loc.translate('farm_dashboard_other'),
    );
    final maxCount = monthly.fold<int>(
      0,
      (max, item) => item.count > max ? item.count : max,
    );

    final trendLabel = stats.trendPercent == null
        ? null
        : '${stats.trendPercent! >= 0 ? '+' : ''}${stats.trendPercent!.toStringAsFixed(0)}% ${loc.translate('farm_dashboard_vs_last_month')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('farm_dashboard_title')),
        actions: [
          IconButton(
            icon: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded),
            tooltip: loc.translate('farm_dashboard_export_csv'),
            onPressed: records.isEmpty ? null : () => _exportCsv(context),
          ),
        ],
      ),
      body: history.isLoading
          ? const Center(child: CircularProgressIndicator())
          : records.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 56,
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          loc.translate('farm_dashboard_no_data'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          loc.translate('farm_dashboard_no_data_sub'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: Text(
                              loc.translate('farm_dashboard_range_all_time'),
                            ),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text(
                              loc.translate(
                                'farm_dashboard_range_this_month',
                              ),
                            ),
                          ),
                        ],
                        selected: {_thisMonthOnly},
                        onSelectionChanged: (selection) {
                          setState(() => _thisMonthOnly = selection.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _buildSummaryTile(
                            context,
                            '${stats.totalScans}',
                            loc.translate('farm_dashboard_total_scans'),
                            null,
                            isDark,
                          ),
                          const SizedBox(width: 10),
                          _buildSummaryTile(
                            context,
                            stats.mostCommonDisease ??
                                loc.translate('farm_dashboard_no_disease'),
                            loc.translate('farm_dashboard_most_common'),
                            stats.mostCommonCount > 0
                                ? '×${stats.mostCommonCount}'
                                : null,
                            isDark,
                          ),
                          const SizedBox(width: 10),
                          _buildSummaryTile(
                            context,
                            '${stats.thisMonthCount}',
                            loc.translate('farm_dashboard_this_month'),
                            trendLabel,
                            isDark,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSectionCard(
                        context,
                        loc.translate('farm_dashboard_scans_per_month'),
                        SizedBox(
                          height: 220,
                          child: BarChart(
                            BarChartData(
                              maxY: (maxCount + 1).toDouble(),
                              gridData: FlGridData(
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (value) => FlLine(
                                  color: isDark
                                      ? AppColors.darkCardBorder
                                      : AppColors.cardBorder,
                                  strokeWidth: 1,
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 28,
                                    interval: maxCount > 5 ? 2 : 1,
                                    getTitlesWidget: (value, meta) => Text(
                                      value.toInt().toString(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? AppColors.darkTextSecondary
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 28,
                                    getTitlesWidget: (value, meta) {
                                      final index = value.toInt();
                                      if (index < 0 || index >= monthly.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          monthly[index].label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              barGroups: [
                                for (var i = 0; i < monthly.length; i++)
                                  BarChartGroupData(
                                    x: i,
                                    barRods: [
                                      BarChartRodData(
                                        toY: monthly[i].count.toDouble(),
                                        color: AppColors.primary,
                                        width: 22,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          top: Radius.circular(6),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                        isDark,
                      ),
                      const SizedBox(height: 16),
                      _buildSectionCard(
                        context,
                        loc.translate('farm_dashboard_disease_distribution'),
                        Column(
                          children: [
                            SizedBox(
                              height: 200,
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 40,
                                  sections: [
                                    for (var i = 0; i < distribution.length; i++)
                                      PieChartSectionData(
                                        value: distribution[i].count.toDouble(),
                                        color: _pieColors[
                                            i % _pieColors.length],
                                        title:
                                            '${(distribution[i].share * 100).toStringAsFixed(0)}%',
                                        titleStyle: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        radius: 56,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                for (var i = 0; i < distribution.length; i++)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: _pieColors[
                                              i % _pieColors.length],
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${distribution[i].diseaseName} (${distribution[i].count})',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                        isDark,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _exportCsv(context),
                          icon: _exporting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download_rounded),
                          label: Text(
                            _exporting
                                ? loc.translate('farm_dashboard_exporting')
                                : loc.translate('farm_dashboard_export_csv'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
