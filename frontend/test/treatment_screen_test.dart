import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:frontend/app/theme/theme_provider.dart';
import 'package:frontend/core/localization/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/treatment/screens/treatment_screen.dart';
import 'package:frontend/models/prediction_result.dart';

/// Treatment Guide (Nov 17, 2026 redesign): photo hero + scannable
/// sections on a narrow 360px phone surface at 1.3x text scale.
/// A RenderFlex overflow fails the test.
void main() {
  testWidgets('Treatment screen shows hero, sections and prevention',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(720, 3200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prediction = PredictionDetail.fromClassIndex(
      classIndex: 0,
      confidence: 95.0,
      langCode: 'en',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LanguageNotifier()),
          ChangeNotifierProvider(create: (_) => ThemeModeNotifier()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizationsDelegate(Locale('en')),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.3),
              ),
              child: TreatmentScreen(
                diseaseName: 'Bacterial Spot',
                prediction: prediction,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bacterial Spot'), findsOneWidget);
    expect(find.text('About this Disease'), findsOneWidget);
    expect(find.text('Key Symptoms'), findsOneWidget);
    expect(find.text('Chemical Treatment'), findsOneWidget);
    expect(find.text('Dosage & Application'), findsOneWidget);
    expect(find.text('Organic Treatment'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Prevention & Maintenance'),
      500,
    );
    expect(find.text('Prevention & Maintenance'), findsOneWidget);
    expect(find.text('Safety Precautions'), findsOneWidget);
  });
}
