import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/localization/app_localizations.dart';
import '../models/onboarding_item.dart';

class OnboardingProvider extends ChangeNotifier {
  static const String _seenKey = 'onboarding_seen';

  int _currentPage = 0;
  bool _isFirstRun = true;

  int get currentPage => _currentPage;
  bool get isFirstRun => _isFirstRun;

  static List<OnboardingItem> itemsFor(AppLocalizations loc) => [
        OnboardingItem(
          imagePath: 'assets/images/onboarding_scan.webp',
          title: loc.translate('onboarding_scan_title'),
          description: loc.translate('onboarding_scan_desc'),
          badgeLabel: loc.translate('step_scanning'),
        ),
        OnboardingItem(
          imagePath: 'assets/images/onboarding_detect.webp',
          title: loc.translate('onboarding_detect_title'),
          description: loc.translate('onboarding_detect_desc'),
        ),
        OnboardingItem(
          imagePath: 'assets/images/onboarding_treatment.webp',
          title: loc.translate('onboarding_treatment_title'),
          description: loc.translate('onboarding_treatment_desc'),
        ),
      ];

  Future<void> loadFirstRunFlag() async {
    final prefs = await SharedPreferences.getInstance();
    _isFirstRun = !(prefs.getBool(_seenKey) ?? false);
    notifyListeners();
  }

  void setPage(int index) {
    _currentPage = index;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenKey, true);
    _isFirstRun = false;
    notifyListeners();
  }
}
