import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/translations/en.dart';
import 'package:frontend/core/localization/translations/pa.dart';
import 'package:frontend/core/localization/translations/ps.dart';
import 'package:frontend/core/localization/translations/sd.dart';
import 'package:frontend/core/localization/translations/ur.dart';
import 'package:frontend/core/localization/translations/ur_roman.dart';

void main() {
  group('Email verification localization', () {
    const verifyKeys = [
      'verify_email_title',
      'verify_email_subtitle',
      'verify_email_note',
      'verify_email_check_button',
      'verify_email_resend',
      'verify_email_resend_in',
      'verify_email_change',
      'verify_email_sending',
      'verify_email_sent',
      'verify_email_not_yet',
    ];

    final languages = {
      'en': enTranslations,
      'ur': urTranslations,
      'ur_roman': urRomanTranslations,
      'ps': psTranslations,
      'pa': paTranslations,
      'sd': sdTranslations,
    };

    test('every verify key exists and is non-empty in every language', () {
      for (final entry in languages.entries) {
        for (final key in verifyKeys) {
          expect(entry.value[key], isNotNull, reason: '${entry.key}.$key');
          expect(entry.value[key], isNotEmpty, reason: '${entry.key}.$key');
        }
      }
    });

    test('subtitle and resend countdown keep their placeholders', () {
      for (final entry in languages.entries) {
        expect(
          entry.value['verify_email_subtitle'],
          contains('{email}'),
          reason: '${entry.key}.verify_email_subtitle',
        );
        expect(
          entry.value['verify_email_resend_in'],
          contains('{seconds}'),
          reason: '${entry.key}.verify_email_resend_in',
        );
      }
    });
  });
}
