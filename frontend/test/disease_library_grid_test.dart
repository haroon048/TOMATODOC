import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/library/screens/disease_library_screen.dart';
import 'package:frontend/features/library/widgets/disease_grid_card.dart';

/// Disease Guide grid (Nov 17, 2026 redesign): photo cards on a narrow
/// 360px phone surface at 1.3x text scale. A RenderFlex overflow fails
/// the test, so this guards the grid layout against regressions.
void main() {
  // Tall logical surface (360x1600) so the lazy grid builds all 11 cards
  // at once; the width stays phone-narrow, so horizontal overflow is
  // still caught.
  Future<void> pumpGrid(WidgetTester tester, {bool largeText = false}) async {
    tester.view.physicalSize = const Size(720, 3200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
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
                textScaler: TextScaler.linear(largeText ? 1.3 : 1.0),
              ),
              child: const DiseaseLibraryScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The filter chips live in a lazy horizontal list, so chips past the
  // first two are only built once scrolled into view. Drag in small steps
  // until the wanted chip is built.
  Future<void> revealChip(WidgetTester tester, String label) async {
    for (var i = 0;
        i < 6 && find.text(label).evaluate().isEmpty;
        i++) {
      await tester.drag(find.byType(ListView), const Offset(-100, 0));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('Disease Guide shows 11 photo cards without overflow',
      (tester) async {
    await pumpGrid(tester, largeText: true);

    expect(find.byType(DiseaseGridCard), findsNWidgets(11));
    expect(find.text('All (11)'), findsOneWidget);
    await revealChip(tester, 'Fungal (6)');
    expect(find.text('Fungal (6)'), findsOneWidget);
  });

  testWidgets('Fungal filter narrows the grid to 6 cards', (tester) async {
    await pumpGrid(tester);

    await revealChip(tester, 'Fungal (6)');
    await tester.tap(find.text('Fungal (6)'));
    await tester.pumpAndSettle();

    expect(find.byType(DiseaseGridCard), findsNWidgets(6));
  });
}
