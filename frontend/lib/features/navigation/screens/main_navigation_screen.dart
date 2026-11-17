import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/widgets/login_required_dialog.dart';
import '../../dashboard/screens/home_screen.dart';
import '../../history/screens/history_screen.dart';
import '../../library/screens/disease_library_screen.dart';
import '../../scan/screens/scan_screen.dart';
import '../../settings/screens/settings_screen.dart';

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  ConsumerState<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  int _currentIndex = 0;

  Future<void> _onTabTapped(int index) async {
    // Scan tab is login-gated: guests see everything else, but Scan
    // asks for login first (agreed guest-first flow).
    if (index == 1) {
      final auth = context.read<AuthProvider>();
      if (!auth.isLoggedIn) {
        final loggedIn = await LoginRequiredDialog.show(context);
        if (!loggedIn) return;
      }
    }
    setState(() => _currentIndex = index);
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required Color activeColor,
    required Color unselectedColor,
  }) {
    final isActive = _currentIndex == index;
    final color = isActive ? activeColor : unselectedColor;
    return Expanded(
      child: InkWell(
        onTap: () => _onTabTapped(index),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isActive ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                    isActive ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanFab(bool isDark) {
    final isActive = _currentIndex == 1;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                colors: [AppColors.gold, AppColors.goldDark],
              )
            : const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark ? AppColors.darkBackground : Colors.white,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? AppColors.gold.withValues(alpha: 0.4)
                : AppColors.primary.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _onTabTapped(1),
          child: Icon(
            Icons.center_focus_strong_rounded,
            color: isDark ? AppColors.textPrimary : Colors.white,
            size: isActive ? 32 : 30,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = [
      HomeScreen(
        onNavigateToScan: () => _onTabTapped(1),
        onNavigateToHistory: () => _onTabTapped(3),
      ),
      const ScanScreen(),
      const DiseaseLibraryScreen(),
      const HistoryScreen(),
      const SettingsScreen(),
    ];

    final navBgColor = isDark ? AppColors.textPrimary : AppColors.surface;
    final navBorderColor = isDark ? AppColors.darkCard : AppColors.cardBorder;
    final activeColor = isDark ? AppColors.gold : AppColors.primary;
    final unselectedColor =
        isDark ? AppColors.textSecondary : AppColors.textMuted;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      floatingActionButton: _buildScanFab(isDark),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBgColor,
          border: Border(top: BorderSide(color: navBorderColor, width: 1.5)),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black38 : AppColors.shadow,
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 10,
          color: navBgColor,
          elevation: 0,
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: loc.translate('nav_home'),
                  activeColor: activeColor,
                  unselectedColor: unselectedColor,
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.menu_book_outlined,
                  activeIcon: Icons.menu_book_rounded,
                  label: loc.translate('nav_library'),
                  activeColor: activeColor,
                  unselectedColor: unselectedColor,
                ),
                const SizedBox(width: 72),
                _buildNavItem(
                  index: 3,
                  icon: Icons.history_outlined,
                  activeIcon: Icons.history_rounded,
                  label: loc.translate('nav_history'),
                  activeColor: activeColor,
                  unselectedColor: unselectedColor,
                ),
                _buildNavItem(
                  index: 4,
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings_rounded,
                  label: loc.translate('nav_settings'),
                  activeColor: activeColor,
                  unselectedColor: unselectedColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
