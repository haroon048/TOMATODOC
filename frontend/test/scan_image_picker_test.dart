import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/scan/widgets/image_picker_card.dart';

/// Scan redesign (Nov 17, 2026): Take Photo / Gallery are now two big
/// source tiles (Camera filled green, Gallery outlined). Empty state
/// only — the preview state reuses the same tile widget.
void main() {
  testWidgets('Image picker shows two source tiles and reports taps',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ImageSource? picked;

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
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ImagePickerCard(
                  onPickImage: (source) => picked = source,
                  onRemoveImage: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Snap it with your camera'), findsOneWidget);
    expect(find.text('Pick from your phone'), findsOneWidget);

    await tester.tap(find.text('Camera'));
    expect(picked, ImageSource.camera);

    await tester.tap(find.text('Gallery'));
    expect(picked, ImageSource.gallery);
  });
}
