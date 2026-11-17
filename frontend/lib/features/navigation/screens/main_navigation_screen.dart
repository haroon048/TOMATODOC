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
  ConsumerState<MainNavigationScreen> createState() => _MainNavigationScreenState();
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
    final unselectedColor = isDark ? AppColors.textSecondary : AppColors.textMuted;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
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
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: navBgColor,
          selectedItemColor: activeColor,
          unselectedItemColor: unselectedColor,
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11.5,
            color: activeColor,
          ),
          unselectedLabelStyle: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 11,
            color: unselectedColor,
          ),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home_rounded),
              label: loc.translate('nav_home'),
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? const LinearGradient(
                          colors: [AppColors.gold, AppColors.goldDark],
                        )
                      : const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                        ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? AppColors.gold.withValues(alpha: 0.4) : AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.center_focus_strong_rounded,
                  color: isDark ? AppColors.textPrimary : Colors.white,
                  size: 20,
                ),
              ),
              label: loc.translate('nav_scan'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined),
              activeIcon: const Icon(Icons.menu_book_rounded),
              label: loc.translate('nav_library'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history_outlined),
              activeIcon: const Icon(Icons.history_rounded),
              label: loc.translate('nav_history'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings_rounded),
              label: loc.translate('nav_settings'),
            ),
          ],
        ),
      ),
    );
  }
}
