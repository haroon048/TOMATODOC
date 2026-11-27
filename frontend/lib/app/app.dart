import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/localization/app_language.dart';
import '../core/localization/app_localizations.dart';
import '../features/splash/screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';

class TomatoDocApp extends StatelessWidget {
  const TomatoDocApp({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.watch<LanguageNotifier>().locale;
    final themeMode = context.watch<ThemeModeNotifier>().themeMode;
    final isRtl = ['ur', 'sd', 'pa', 'ps'].contains(currentLocale.languageCode);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: currentLocale.languageCode == 'ur_roman'
          ? const Locale('en')
          : currentLocale,
      supportedLocales: const [
        Locale('en'),
        Locale('ur'),
        Locale('sd'),
        Locale('pa'),
        Locale('ps'),
      ],
      localizationsDelegates: [
        AppLocalizationsDelegate(currentLocale),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              maxScaleFactor: 1.3,
            ),
          ),
          child: Directionality(
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}
