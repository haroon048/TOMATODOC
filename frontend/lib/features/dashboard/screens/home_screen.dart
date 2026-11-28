import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/section_header.dart';
import '../../assistant/widgets/assistant_fab.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/widgets/login_required_dialog.dart';
import '../../diagnosis/screens/diagnosis_detail_screen.dart';
import '../../farm_dashboard/screens/farm_dashboard_screen.dart';
import '../../history/providers/history_provider.dart';
import '../../library/screens/disease_library_screen.dart';
import '../../plants/screens/plants_list_screen.dart';
import '../../weather/screens/weather_screen.dart';
import '../widgets/hero_scan_card.dart';
import '../widgets/weather_risk_notice.dart';
import '../widgets/home_header.dart';
import '../widgets/recent_diagnosis_card.dart';
import '../widgets/sample_leaves_section.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onNavigateToScan;
  final VoidCallback onNavigateToHistory;

  const HomeScreen({
    super.key,
    required this.onNavigateToScan,
    required this.onNavigateToHistory,
  });

  Future<void> _handleScanTap(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      final loggedIn = await LoginRequiredDialog.show(context);
      if (!loggedIn || !context.mounted) return;
    }
    onNavigateToScan();
  }

  Widget _buildStatChip(
    BuildContext context,
    String value,
    String label,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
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
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.gold : AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final history = context.watch<HistoryNotifier>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final auth = context.watch<AuthProvider>();
    final userName = auth.user?.fullName ??
        (auth.isGuest
            ? loc.translate('guest_label')
            : loc.translate('farmer_label'));

    return Scaffold(
      floatingActionButton: const AssistantFab(),
      body: Column(
        children: [
          HomeHeader(
            userName: userName,
            photoUrl: auth.user?.photoUrl,
            subtitle: loc.translate('home_welcome'),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: RefreshIndicator(
                onRefresh: () async {
                  await context.read<HistoryNotifier>().loadHistory();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Scan Card CTA
                      HeroScanCard(
                        title: loc.translate('home_hero_title'),
                        subtitle: loc.translate('home_hero_subtitle'),
                        buttonText: loc.translate('btn_start_diagnosis'),
                        onTap: () => _handleScanTap(context),
                      ),
                      const SizedBox(height: 16),

                      // Weather high-risk notice (only when stored risk is High)
                      const WeatherRiskNotice(),

                      // Stats Strip
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatChip(
                              context,
                              '11',
                              loc.translate('stat_diseases'),
                              isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildStatChip(
                              context,
                              '93.87%',
                              loc.translate('stat_accuracy'),
                              isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildStatChip(
                              context,
                              'AI',
                              loc.translate('stat_ai_powered'),
                              isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Disease Encyclopedia Banner Card
                      Material(
                        color: isDark ? AppColors.darkCard : AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isDark
                                ? AppColors.gold.withValues(alpha: 0.4)
                                : AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const DiseaseLibraryScreen(),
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
                                        ? AppColors.gold.withValues(alpha: 0.15)
                                        : AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.menu_book_rounded,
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
                                        loc.translate('nav_library'),
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? AppColors.gold
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        loc.translate('treatment_title'),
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
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: isDark
                                      ? AppColors.gold
                                      : AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // My Plants Card
                      Material(
                        color: isDark ? AppColors.darkCard : AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isDark
                                ? AppColors.gold.withValues(alpha: 0.4)
                                : AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const PlantsListScreen(),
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
                                        ? AppColors.gold.withValues(alpha: 0.15)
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
                                        loc.translate('my_plants_title'),
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? AppColors.gold
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        loc.translate('my_plants_subtitle'),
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
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: isDark
                                      ? AppColors.gold
                                      : AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Farm Dashboard Card
                      Material(
                        color: isDark ? AppColors.darkCard : AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isDark
                                ? AppColors.gold.withValues(alpha: 0.4)
                                : AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const FarmDashboardScreen(),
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
                                        ? AppColors.gold.withValues(alpha: 0.15)
                                        : AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.bar_chart_rounded,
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
                                        loc.translate('farm_dashboard_title'),
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? AppColors.gold
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        loc.translate(
                                          'farm_dashboard_subtitle',
                                        ),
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
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: isDark
                                      ? AppColors.gold
                                      : AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Weather & Disease Risk Card
                      Material(
                        color: isDark ? AppColors.darkCard : AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isDark
                                ? AppColors.gold.withValues(alpha: 0.4)
                                : AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const WeatherScreen(),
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
                                        ? AppColors.gold.withValues(alpha: 0.15)
                                        : AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.wb_cloudy_rounded,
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
                                        loc.translate('weather_title'),
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? AppColors.gold
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        loc.translate('weather_subtitle'),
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
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: isDark
                                      ? AppColors.gold
                                      : AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Guest Sample Leaves
                      SampleLeavesSection(
                        onNavigateToScan: () => _handleScanTap(context),
                      ),
                      const SizedBox(height: 28),

                      // Recent Diagnosis Section Header
                      SectionHeader(
                        title: loc.translate('recent_diagnosis_title'),
                        actionText: loc.translate('btn_view_all'),
                        onActionTap: onNavigateToHistory,
                      ),
                      const SizedBox(height: 12),

                      // Recent Diagnosis Items List
                      if (history.isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (history.error != null)
                        Text(
                          loc.translate('error_general'),
                          style: const TextStyle(color: AppColors.error),
                        )
                      else if (history.records.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkCard
                                : AppColors.surface,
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
                                Icons.assignment_outlined,
                                size: 40,
                                color: isDark
                                    ? AppColors.textSecondary
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                loc.translate('no_recent_diagnoses'),
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.textMuted
                                      : AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Column(
                          children: history.records.take(3).toList().map((
                            record,
                          ) {
                            return RecentDiagnosisCard(
                              record: record,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DiagnosisDetailScreen(record: record),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
