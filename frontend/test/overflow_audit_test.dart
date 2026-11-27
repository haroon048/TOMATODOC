import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:frontend/app/theme/theme_provider.dart';
import 'package:frontend/core/localization/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/core/widgets/app_button.dart';
import 'package:frontend/core/widgets/section_header.dart';
import 'package:frontend/features/dashboard/widgets/home_header.dart';
import 'package:frontend/features/dashboard/widgets/recent_diagnosis_card.dart';
import 'package:frontend/features/scan/widgets/image_picker_card.dart';
import 'package:frontend/features/scan/widgets/invalid_tomato_dialog.dart';
import 'package:frontend/features/treatment/widgets/chemical_treatment_card.dart';
import 'package:frontend/models/diagnosis_record.dart';
import 'package:frontend/models/prediction_result.dart';

/// Overflow audit (Nov 17, 2026): every widget below is pumped on a
/// narrow 360px phone surface at 1.3x text scale. A RenderFlex overflow
/// is reported by Flutter as an error and fails the test, so these
/// tests guard the audit fixes against regressions.
Future<void> _pump(WidgetTester tester, Widget child) async {
  // Logical 360x640 phone surface (physical 720x1280 at DPR 2.0).
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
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
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Overflow audit (360px wide, 1.3x text scale)', () {
    testWidgets('AppButton with icon + long label does not overflow',
        (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 160,
          child: AppButton(
            text: 'UPLOAD FROM GALLERY',
            icon: Icons.photo_library_rounded,
            isOutlined: true,
            onPressed: () {},
          ),
        ),
      );
      expect(find.text('UPLOAD FROM GALLERY'), findsOneWidget);
    });

    testWidgets('ImagePickerCard empty state does not overflow',
        (tester) async {
      await _pump(
        tester,
        ImagePickerCard(
          onPickImage: (_) {},
          onRemoveImage: () {},
        ),
      );
      expect(find.byType(ImagePickerCard), findsOneWidget);
    });

    testWidgets('InvalidTomatoDialog with long subject does not overflow',
        (tester) async {
      await _pump(
        tester,
        InvalidTomatoDialog(
          isServiceError: false,
          title: 'Invalid Image',
          message: 'This image does not appear to contain a tomato plant.',
          detectedSubject: 'a computer screen showing a user interface',
          onTryAnother: () {},
          onRetry: () {},
        ),
      );
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('New Image'), findsOneWidget);
    });

    testWidgets('RecentDiagnosisCard with long name does not overflow',
        (tester) async {
      final record = DiagnosisRecord(
        id: '1',
        imagePath: '',
        diseaseName: 'Tomato Yellow Leaf Curl Virus',
        confidence: 95.0,
        severity: 'High',
        timestamp: DateTime(2026, 11, 17, 21, 41),
        predictionDetail: PredictionDetail.fromClassIndex(
          classIndex: 10,
          confidence: 95.0,
          langCode: 'en',
        ),
        topPredictions: const <TopPredictionItem>[],
      );
      await _pump(
        tester,
        RecentDiagnosisCard(record: record, onTap: () {}),
      );
      expect(find.text('Tomato Yellow Leaf Curl Virus'), findsOneWidget);
    });

    testWidgets('HomeHeader with long name does not overflow',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await _pump(
        tester,
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeModeNotifier()),
            ChangeNotifierProvider(create: (_) => LanguageNotifier()),
          ],
          child: const HomeHeader(
            userName: 'Muhammad Haroon Shahid',
            subtitle: 'Welcome back',
          ),
        ),
      );
      expect(find.textContaining('Haroon'), findsOneWidget);
    });

    testWidgets('SectionHeader with long title does not overflow',
        (tester) async {
      await _pump(
        tester,
        SectionHeader(
          title: 'Recent Diagnosis History',
          actionText: 'View All',
          onActionTap: () {},
        ),
      );
      expect(find.text('Recent Diagnosis History'), findsOneWidget);
    });

    testWidgets('ChemicalTreatmentCard header does not overflow',
        (tester) async {
      await _pump(
        tester,
        const ChemicalTreatmentCard(content: 'Spray Copper Oxychloride.'),
      );
      expect(find.byType(ChemicalTreatmentCard), findsOneWidget);
    });
  });
}
