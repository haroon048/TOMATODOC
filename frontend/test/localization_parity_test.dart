import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/translations/en.dart';
import 'package:frontend/core/localization/translations/pa.dart';
import 'package:frontend/core/localization/translations/ps.dart';
import 'package:frontend/core/localization/translations/sd.dart';
import 'package:frontend/core/localization/translations/ur.dart';
import 'package:frontend/core/localization/translations/ur_roman.dart';

void main() {
  group('Localization parity', () {
    final languages = {
      'ur': urTranslations,
      'ur_roman': urRomanTranslations,
      'ps': psTranslations,
      'pa': paTranslations,
      'sd': sdTranslations,
    };

    test('every English key exists in every language', () {
      for (final entry in languages.entries) {
        final missing = enTranslations.keys
            .where((key) => !entry.value.containsKey(key))
            .toList();
        expect(missing, isEmpty, reason: '${entry.key} missing: $missing');
      }
    });

    test('assistant keys are translated in every language', () {
      const assistantKeys = [
        'assistant_title',
        'assistant_input_hint',
        'assistant_listening',
        'assistant_empty',
        'assistant_mic_unavailable',
      ];
      for (final entry in languages.entries) {
        for (final key in assistantKeys) {
          expect(entry.value[key], isNotNull, reason: '${entry.key}.$key');
          expect(entry.value[key], isNotEmpty, reason: '${entry.key}.$key');
        }
      }
    });

    test('Pashto has no Arabic Yeh (U+064A) or U+06D2', () {
      for (final value in psTranslations.values) {
        expect(value.contains('\u064a'), isFalse, reason: value);
        expect(value.contains('\u06d2'), isFalse, reason: value);
      }
    });

    test('Roman Urdu has no Arabic-script values', () {
      for (final value in urRomanTranslations.values) {
        final hasArabic = value.runes.any((r) => r >= 0x0600 && r <= 0x06FF);
        expect(hasArabic, isFalse, reason: value);
      }
    });
  });
}
