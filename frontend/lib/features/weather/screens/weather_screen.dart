import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_localizations.dart';
import '../models/disease_risk.dart';
import '../models/lat_lon.dart';
import '../providers/weather_provider.dart';
import '../services/weather_location_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherNotifier>().load();
    });
  }

  @override
  void dispose() {
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  Future<void> _showManualLocationDialog(BuildContext context) async {
    final loc = AppLocalizations.of(context);
    final notifier = context.read<WeatherNotifier>();
    final current = notifier.location;
    _latController.text = current == null ? '' : '${current.latitude}';
    _lonController.text = current == null ? '' : '${current.longitude}';
    final result = await showDialog<LatLon>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(loc.translate('weather_manual_location_title')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _latController,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: loc.translate('weather_latitude'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _lonController,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: loc.translate('weather_longitude'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(loc.translate('btn_cancel')),
            ),
            FilledButton(
              onPressed: () {
                final parsed = WeatherLocationService.parseManual(
                  _latController.text,
                  _lonController.text,
                );
                if (parsed == null) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        loc.translate('weather_invalid_location'),
                      ),
                    ),
                  );
                  return;
                }
                Navigator.of(dialogContext).pop(parsed);
              },
              child: Text(loc.translate('weather_save_location')),
            ),
          ],
        );
      },
    );
    if (result != null && context.mounted) {
      await notifier.setManualLocation(result);
    }
  }

  Color _riskColor(RiskLevel level, bool isDark) {
    return switch (level) {
      RiskLevel.high =>
        isDark ? AppColors.darkSeverityHigh : AppColors.severityHigh,
      RiskLevel.medium =>
        isDark ? AppColors.darkSeverityMedium : AppColors.severityMedium,
      RiskLevel.low =>
        isDark ? AppColors.darkSeverityLow : AppColors.severityLow,
    };
  }

  String _riskLabel(RiskLevel level, AppLocalizations loc) {
    return switch (level) {
      RiskLevel.high => loc.translate('weather_risk_high'),
      RiskLevel.medium => loc.translate('weather_risk_medium'),
      RiskLevel.low => loc.translate('weather_risk_low'),
    };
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
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildWeatherRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).languageCode;
    final notifier = context.watch<WeatherNotifier>();
    final forecast = notifier.forecast;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('weather_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: loc.translate('weather_refresh'),
            onPressed: notifier.isLoading ? null : () => notifier.refresh(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionCard(
              context,
              loc.translate('weather_location'),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notifier.location == null
                        ? loc.translate('weather_location_unavailable')
                        : '${notifier.location!.latitude.toStringAsFixed(4)}, ${notifier.location!.longitude.toStringAsFixed(4)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (!kIsWeb)
                        OutlinedButton.icon(
                          onPressed: notifier.isLoading
                              ? null
                              : () => notifier.useDeviceLocation(),
                          icon: const Icon(Icons.my_location_rounded, size: 18),
                          label: Text(
                            loc.translate('weather_use_device_location'),
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => _showManualLocationDialog(context),
                        icon: const Icon(Icons.edit_location_rounded, size: 18),
                        label: Text(
                          loc.translate('weather_change_location'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              isDark,
            ),
            const SizedBox(height: 16),
            if (notifier.isLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(loc.translate('weather_loading')),
                    ],
                  ),
                ),
              )
            else if (notifier.needsLocation && forecast == null)
              _buildSectionCard(
                context,
                loc.translate('weather_title'),
                Text(loc.translate('weather_location_unavailable')),
                isDark,
              )
            else if (notifier.hasError && forecast == null)
              _buildSectionCard(
                context,
                loc.translate('weather_title'),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.translate('weather_error')),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => notifier.refresh(),
                      child: Text(loc.translate('btn_retry')),
                    ),
                  ],
                ),
                isDark,
              )
            else if (forecast == null)
              _buildSectionCard(
                context,
                loc.translate('weather_title'),
                Text(loc.translate('weather_no_data')),
                isDark,
              )
            else ...[
              _buildSectionCard(
                context,
                loc.translate('weather_current'),
                Column(
                  children: [
                    _buildWeatherRow(
                      context,
                      Icons.thermostat_rounded,
                      loc.translate('weather_temp'),
                      '${forecast.currentTemp.toStringAsFixed(1)}°C',
                      isDark,
                    ),
                    _buildWeatherRow(
                      context,
                      Icons.water_drop_rounded,
                      loc.translate('weather_humidity'),
                      '${forecast.currentHumidity.toStringAsFixed(0)}%',
                      isDark,
                    ),
                    _buildWeatherRow(
                      context,
                      Icons.umbrella_rounded,
                      loc.translate('weather_rain'),
                      '${forecast.currentPrecipitation.toStringAsFixed(1)} mm',
                      isDark,
                    ),
                  ],
                ),
                isDark,
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                context,
                loc.translate('weather_forecast_title'),
                Column(
                  children: [
                    for (final day in forecast.days)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                day.date,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                '${day.tempMin.toStringAsFixed(0)}° / ${day.tempMax.toStringAsFixed(0)}°C',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${day.humidityMean.toStringAsFixed(0)}%',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${day.precipitationSum.toStringAsFixed(1)} mm',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                isDark,
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                context,
                loc.translate('weather_disease_risk_title'),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (notifier.highRisks.isEmpty)
                      Text(
                        loc.translate('weather_no_high_risk'),
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    for (final risk in notifier.risks)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    DiseaseRepository.getDisease(
                                      risk.classIndex,
                                      locale,
                                    ).displayName,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${loc.translate('weather_temp')} ${risk.temperatureC.toStringAsFixed(1)}°C · ${loc.translate('weather_humidity')} ${risk.humidity.toStringAsFixed(0)}% · ${loc.translate('weather_rain')} ${risk.precipitationMm.toStringAsFixed(1)} mm',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _riskColor(
                                  risk.level,
                                  isDark,
                                ).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _riskLabel(risk.level, loc),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _riskColor(risk.level, isDark),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                isDark,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
