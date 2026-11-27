import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:frontend/app/theme/theme_provider.dart';
import 'package:frontend/core/localization/app_language.dart';
import 'package:frontend/features/scan/providers/scan_provider.dart';
import 'package:frontend/services/ai_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/dashboard/widgets/sample_leaves_section.dart';

void main() {
  testWidgets(
      'SampleLeavesSection has no bottom overflow at large text scale',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LanguageNotifier()),
          ChangeNotifierProvider(create: (_) => ThemeModeNotifier()),
          ChangeNotifierProvider(create: (_) => ScanNotifier(AIService())),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizationsDelegate(Locale('en')),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.3),
                ),
                child: SampleLeavesSection(onNavigateToScan: () {}),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Try a Sample Leaf'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });
}
