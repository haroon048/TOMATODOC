import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/onboarding/providers/onboarding_provider.dart';

void main() {
  group('OnboardingProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('itemsFor returns 3 localized onboarding pages', () {
      final loc = AppLocalizations(const Locale('en'));
      final items = OnboardingProvider.itemsFor(loc);
      expect(items.length, 3);
      for (final item in items) {
        expect(item.title.isNotEmpty, true);
        expect(item.description.isNotEmpty, true);
        expect(item.imagePath.startsWith('assets/images/'), true);
      }
    });

    test('completeOnboarding clears the first-run flag', () async {
      final provider = OnboardingProvider();
      await provider.loadFirstRunFlag();
      expect(provider.isFirstRun, true);
      await provider.completeOnboarding();
      expect(provider.isFirstRun, false);

      final fresh = OnboardingProvider();
      await fresh.loadFirstRunFlag();
      expect(fresh.isFirstRun, false);
    });
  });
}
