import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_localizations.dart';
import '../../weather/screens/weather_screen.dart';
import '../../weather/services/weather_risk_store.dart';

class WeatherRiskNotice extends StatefulWidget {
  const WeatherRiskNotice({super.key});

  @override
  State<WeatherRiskNotice> createState() => _WeatherRiskNoticeState();
}

class _WeatherRiskNoticeState extends State<WeatherRiskNotice> {
  List<int> _highRiskClassIndices = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final summary = await WeatherRiskStore().loadSummary();
    if (!mounted) return;
    setState(() {
      _highRiskClassIndices = summary?.highRiskClassIndices ?? [];
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _highRiskClassIndices.isEmpty) {
      return const SizedBox.shrink();
    }
    final loc = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final names = _highRiskClassIndices
        .map(
          (index) =>
              DiseaseRepository.getDisease(index, locale).displayName,
        )
        .join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: isDark ? AppColors.darkCard : AppColors.errorLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: AppColors.severityHigh,
            width: 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const WeatherScreen()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.severityHigh.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.warning_rounded,
                    color: AppColors.severityHigh,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('weather_high_risk_notice'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkSeverityHigh
                              : AppColors.severityHigh,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        names,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppColors.severityHigh,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
