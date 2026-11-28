import 'package:intl/intl.dart';

import '../../../models/diagnosis_record.dart';

class MonthlyScanCount {
  final int year;
  final int month;
  final String label;
  final int count;

  const MonthlyScanCount({
    required this.year,
    required this.month,
    required this.label,
    required this.count,
  });
}

class DiseaseSlice {
  final String diseaseName;
  final int count;
  final double share;

  const DiseaseSlice({
    required this.diseaseName,
    required this.count,
    required this.share,
  });
}

class FarmStats {
  final int totalScans;
  final String? mostCommonDisease;
  final int mostCommonCount;
  final int thisMonthCount;
  final int lastMonthCount;
  final double? trendPercent;

  const FarmStats({
    required this.totalScans,
    required this.mostCommonDisease,
    required this.mostCommonCount,
    required this.thisMonthCount,
    required this.lastMonthCount,
    required this.trendPercent,
  });
}

class FarmAnalytics {
  static const List<String> _englishMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _monthLabel(int year, int month, String locale) {
    if (locale != 'en') {
      try {
        return DateFormat('MMM', locale).format(DateTime(year, month));
      } catch (_) {}
    }
    try {
      return DateFormat('MMM', 'en').format(DateTime(year, month));
    } catch (_) {
      return _englishMonths[month - 1];
    }
  }

  static List<MonthlyScanCount> scansPerMonth(
    List<DiagnosisRecord> records, {
    int months = 6,
    DateTime? now,
    String locale = 'en',
  }) {
    final reference = now ?? DateTime.now();
    final result = <MonthlyScanCount>[];
    for (var i = months - 1; i >= 0; i--) {
      final monthDate = DateTime(reference.year, reference.month - i);
      final count = records
          .where(
            (r) =>
                r.timestamp.year == monthDate.year &&
                r.timestamp.month == monthDate.month,
          )
          .length;
      result.add(
        MonthlyScanCount(
          year: monthDate.year,
          month: monthDate.month,
          label: _monthLabel(monthDate.year, monthDate.month, locale),
          count: count,
        ),
      );
    }
    return result;
  }

  static List<DiseaseSlice> diseaseDistribution(
    List<DiagnosisRecord> records, {
    int topN = 5,
    String otherLabel = 'Other',
  }) {
    if (records.isEmpty) return const [];
    final counts = <String, int>{};
    for (final record in records) {
      counts[record.diseaseName] =
          (counts[record.diseaseName] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final slices = <DiseaseSlice>[];
    final shown = sorted.take(topN);
    var otherCount = 0;
    for (final entry in sorted.skip(topN)) {
      otherCount += entry.value;
    }
    for (final entry in shown) {
      slices.add(
        DiseaseSlice(
          diseaseName: entry.key,
          count: entry.value,
          share: entry.value / records.length,
        ),
      );
    }
    if (otherCount > 0) {
      slices.add(
        DiseaseSlice(
          diseaseName: otherLabel,
          count: otherCount,
          share: otherCount / records.length,
        ),
      );
    }
    return slices;
  }

  static FarmStats computeStats(
    List<DiagnosisRecord> records, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final thisMonthCount = records
        .where(
          (r) =>
              r.timestamp.year == reference.year &&
              r.timestamp.month == reference.month,
        )
        .length;
    final lastMonthDate = DateTime(reference.year, reference.month - 1);
    final lastMonthCount = records
        .where(
          (r) =>
              r.timestamp.year == lastMonthDate.year &&
              r.timestamp.month == lastMonthDate.month,
        )
        .length;
    final distribution = diseaseDistribution(records, topN: 1);
    final mostCommon = distribution.isEmpty ? null : distribution.first;
    double? trendPercent;
    if (lastMonthCount > 0) {
      trendPercent =
          (thisMonthCount - lastMonthCount) / lastMonthCount * 100;
    }
    return FarmStats(
      totalScans: records.length,
      mostCommonDisease: mostCommon?.diseaseName,
      mostCommonCount: mostCommon?.count ?? 0,
      thisMonthCount: thisMonthCount,
      lastMonthCount: lastMonthCount,
      trendPercent: trendPercent,
    );
  }
}
