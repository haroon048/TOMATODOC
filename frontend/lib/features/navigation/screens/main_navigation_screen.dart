import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/widgets/login_required_dialog.dart';
import '../../dashboard/screens/home_screen.dart';
import '../../history/screens/history_screen.dart';
import '../../library/screens/disease_library_screen.dart';
import '../../scan/providers/scan_provider.dart';
import '../../scan/screens/scan_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../widgets/bottom_nav_bar.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  Future<void> _onTabTapped(int index) async {
    // Leaving the Scan tab mid-analysis cancels it: the Scan screen stays
    // mounted inside the IndexedStack, so without this the analysis would
    // finish in the background and push its result over the new tab.
    if (_currentIndex == 1 && index != 1) {
      final scan = context.read<ScanNotifier>();
      if (scan.state.isAnalyzing) scan.cancelAnalysis();
    }
    // Scan tab is login-gated: guests see everything else, but Scan
    // asks for login first (agreed guest-first flow).
    if (index == 1) {
      final auth = context.read<AuthProvider>();
      if (!auth.isLoggedIn) {
        final loggedIn = await LoginRequiredDialog.show(context);
        if (!mounted) return;
        if (!loggedIn) return;
      }
    }
    if (!mounted) return;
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

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        isDark: isDark,
        labels: [
          loc.translate('nav_home'),
          loc.translate('nav_library_short'),
          loc.translate('nav_history'),
          loc.translate('nav_settings'),
        ],
      ),
    );
  }
}
