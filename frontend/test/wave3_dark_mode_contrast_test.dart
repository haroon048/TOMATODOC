import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/theme/app_colors.dart';
import 'package:frontend/app/theme/theme_provider.dart';
import 'package:frontend/core/localization/translations/en.dart';
import 'package:frontend/core/localization/translations/pa.dart';
import 'package:frontend/core/localization/translations/ps.dart';
import 'package:frontend/core/localization/translations/sd.dart';
import 'package:frontend/core/localization/translations/ur.dart';
import 'package:frontend/core/localization/translations/ur_roman.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _luminance(Color c) {
  double channel(double s) {
    return s <= 0.03928 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4) as double;
  }

  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrast(Color fg, Color bg) {
  final l1 = _luminance(fg);
  final l2 = _luminance(bg);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('M28 system dark mode resolution', () {
    testWidgets('system mode follows the device brightness', (tester) async {
      SharedPreferences.setMockInitialValues({'app_theme_mode': 'system'});
      final notifier = (await tester.runAsync(() async {
        final n = ThemeModeNotifier();
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return n;
      }))!;
      expect(notifier.themeMode, ThemeMode.system);

      bool? darkResult;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(platformBrightness: Brightness.dark),
            child: Builder(
              builder: (context) {
                darkResult = notifier.isDark(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(darkResult, isTrue);

      bool? lightResult;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(platformBrightness: Brightness.light),
            child: Builder(
              builder: (context) {
                lightResult = notifier.isDark(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(lightResult, isFalse);
    });

    testWidgets('explicit light/dark ignore the device brightness',
        (tester) async {
      SharedPreferences.setMockInitialValues({'app_theme_mode': 'dark'});
      final notifier = (await tester.runAsync(() async {
        final n = ThemeModeNotifier();
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return n;
      }))!;
      expect(notifier.themeMode, ThemeMode.dark);

      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(platformBrightness: Brightness.light),
            child: Builder(
              builder: (context) {
                result = notifier.isDark(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(result, isTrue);
    });
  });

  group('M29/F-20 contrast constants (WCAG AA normal text >= 4.5:1)', () {
    test('white on primaryDark passes, white on primary fails', () {
      expect(_contrast(Colors.white, AppColors.primaryDark),
          greaterThanOrEqualTo(4.5));
      expect(_contrast(Colors.white, AppColors.primary), lessThan(4.5));
    });

    test('muted text passes on its surface in both modes', () {
      expect(_contrast(AppColors.textMuted, AppColors.surface),
          greaterThanOrEqualTo(4.5));
      expect(_contrast(AppColors.darkTextMuted, AppColors.darkCard),
          greaterThanOrEqualTo(4.5));
    });

    test('severity text colors pass on their pale backgrounds', () {
      expect(
          _contrast(
              AppColors.severityMediumText, AppColors.severityMediumBg),
          greaterThanOrEqualTo(4.5));
      expect(
          _contrast(AppColors.severityLowText, AppColors.severityLowBg),
          greaterThanOrEqualTo(4.5));
      expect(
          _contrast(AppColors.severityNoneText, AppColors.severityNoneBg),
          greaterThanOrEqualTo(4.5));
    });

    test('dark text on gold (dark-mode selected theme segment) passes', () {
      expect(_contrast(AppColors.textPrimary, AppColors.gold),
          greaterThanOrEqualTo(4.5));
    });
  });

  group('M31 ur_roman stragglers are translated now', () {
    test('previously-English keys differ from English', () {
      const keys = [
        'btn_skip',
        'btn_delete',
        'danger_zone',
        'theme_light',
        'theme_dark',
        'backend_status_connected',
        'backend_status_unreachable',
        'backend_status_checking',
        'assistant_title',
        'account_section',
        'profile_label',
        'version_label',
        'data_section',
        'step_detect',
        'step_treat',
        'cat_fungal',
        'cat_bacterial',
        'cat_viral',
      ];
      for (final key in keys) {
        expect(urRomanTranslations[key], isNot(enTranslations[key]),
            reason: 'ur_roman.$key still English');
        expect(urRomanTranslations[key], isNotEmpty);
      }
    });

    test('genuine loanwords may stay English', () {
      expect(urRomanTranslations['nav_home'], 'Home');
      expect(urRomanTranslations['nav_scan'], 'Scan');
      expect(urRomanTranslations['camera_label'], 'Camera');
    });
  });

  group('Wave 3 new keys exist in every language', () {
    test('all new keys are present in all six files', () {
      const keys = [
        'login_divider_or',
        'btn_continue_guest',
        'theme_system',
        'theme_section',
        'guest_label',
        'farmer_label',
        'guest_browsing',
        'stat_diseases',
        'stat_accuracy',
        'stat_ai_powered',
        'about_body',
        'edit_profile_photo_failed',
        'edit_profile_photo_updated',
        'edit_profile_reauth_hint',
        'btn_take_photo',
        'btn_upload_gallery',
        'invalid_unsupported_plant',
        'invalid_image_title',
        'invalid_image_body',
        'analysis_timeout_title',
        'analysis_unavailable_title',
        'analysis_unavailable_body',
        'btn_try_again',
        'btn_new_image',
        'btn_try_another_image',
        'detected_label',
        'saved_label',
        'speaking_stop',
        'backend_url_invalid',
        'backend_url_unreachable',
        'backend_url_hint',
        'backend_custom_warning_prefix',
        'backend_custom_warning_suffix',
        'backend_status_waking_up',
        'backend_current_label',
        'backend_checking_label',
        'email_not_verified',
        'email_change_pending',
        'verification_email_sent',
        'verification_email_failed',
        'resend_label',
        'history_not_synced',
        'btn_retry',
        'registration_notice',
        'backend_default_label',
        'backend_save_anyway',
      ];
      final languages = {
        'ur': urTranslations,
        'ur_roman': urRomanTranslations,
        'ps': psTranslations,
        'pa': paTranslations,
        'sd': sdTranslations,
      };
      for (final entry in languages.entries) {
        for (final key in keys) {
          expect(entry.value.containsKey(key), isTrue,
              reason: '${entry.key} missing $key');
          expect(entry.value[key], isNotEmpty);
        }
      }
    });
  });
}
