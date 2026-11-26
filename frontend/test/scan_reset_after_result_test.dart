import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/diagnosis/screens/diagnosis_result_screen.dart';
import 'package:frontend/features/scan/providers/scan_provider.dart';
import 'package:frontend/features/scan/screens/scan_screen.dart';
import 'package:frontend/models/prediction_result.dart';
import 'package:frontend/services/ai_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAIService extends AIService {
  @override
  Future<PredictionResult> predictDisease({
    File? imageFile,
    Uint8List? imageBytes,
    String filename = 'leaf_image.jpg',
    String langCode = 'en',
  }) async {
    return PredictionResult(
      success: true,
      imageValid: true,
      status: 'valid_image',
      filename: filename,
      prediction: PredictionDetail.fromClassIndex(
        classIndex: 2,
        confidence: 0.99,
        langCode: langCode,
      ),
    );
  }
}

void main() {
  testWidgets(
      'scan screen is clean after an analysis: result keeps its image, '
      'scan shows no previous image on return', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [aiServiceProvider.overrideWithValue(FakeAIService())],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: [
            AppLocalizationsDelegate(Locale('en')),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: ScanScreen(),
        ),
      ),
    );
    await tester.pump();

    container.read(scanProvider.notifier).selectSampleImage(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
          ),
          'sample_leaf.jpg',
        );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);

    await tester.ensureVisible(find.text('ANALYZE LEAF'));
    await tester.tap(find.text('ANALYZE LEAF'));
    await tester.pumpAndSettle();

    expect(find.byType(DiagnosisResultScreen), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(container.read(scanProvider).selectedImage, isNull);
    expect(container.read(scanProvider).imageBytes, isNull);

    await tester.ensureVisible(find.text('SCAN ANOTHER LEAF'));
    await tester.tap(find.text('SCAN ANOTHER LEAF'));
    await tester.pumpAndSettle();

    expect(find.byType(DiagnosisResultScreen), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(container.read(scanProvider).selectedImage, isNull);
    expect(container.read(scanProvider).imageBytes, isNull);
  });
}
