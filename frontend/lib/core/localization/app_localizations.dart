import 'package:flutter/material.dart';
import 'translations/en.dart';
import 'translations/ur.dart';
import 'translations/ur_roman.dart';
import 'translations/sd.dart';
import 'translations/pa.dart';
import 'translations/ps.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': enTranslations,
    'ur': urTranslations,
    'ur_roman': urRomanTranslations,
    'sd': sdTranslations,
    'pa': paTranslations,
    'ps': psTranslations,
  };

  String translate(String key) {
    final lang = locale.languageCode;
    final value = _localizedValues[lang]?[key] ?? _localizedValues['en']?[key];
    if (value == null) {
      assert(() {
        debugPrint('TomatoDoc localization: missing key "$key" for "$lang"');
        return true;
      }());
      return key;
    }
    if (_localizedValues[lang]?[key] == null) {
      assert(() {
        debugPrint(
          'TomatoDoc localization: "$key" falls back to English for "$lang"',
        );
        return true;
      }());
    }
    return value;
  }

  bool get isRtl => ['ur', 'sd', 'pa', 'ps'].contains(locale.languageCode);
  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  final Locale? activeLocale;
  const AppLocalizationsDelegate([this.activeLocale]);

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(activeLocale ?? locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => old.activeLocale != activeLocale;
}
