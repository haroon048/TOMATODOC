import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:frontend/app/theme/theme_provider.dart';
import 'package:frontend/core/localization/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/library/screens/disease_library_screen.dart';
import 'package:frontend/features/library/widgets/category_filter_chip.dart';
import 'package:frontend/features/library/widgets/disease_grid_card.dart';

/// Disease Guide grid (Nov 17, 2026 redesign): photo cards on a narrow
/// 360px phone surface at 1.3x text scale. A RenderFlex overflow fails
/// the test, so this guards the grid layout against regressions.
void main() {
  // Tall logical surface (360x1600) so the lazy grid builds all 11 cards
  // at once; the width stays phone-narrow, so horizontal overflow is
  // still caught.
  Future<void> pumpGrid(WidgetTester tester, {bool largeText = false}) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(720, 3200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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

  Finder chipWithLabel(String label) => find.byWidgetPredicate(
        (w) => w is CategoryFilterChip && w.label == label,
      );

  // The filter chips live in a lazy horizontal list, so chips past the
  // first two are only built once scrolled into view. Drag in small steps
  // until the wanted chip is built.
  Future<void> revealChip(WidgetTester tester, Finder chip) async {
    for (var i = 0; i < 6 && chip.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView), const Offset(-100, 0));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('Disease Guide shows 11 photo cards without overflow',
      (tester) async {
    await pumpGrid(tester, largeText: true);

    expect(find.byType(DiseaseGridCard), findsNWidgets(11));
    expect(chipWithLabel('All'), findsOneWidget);
    final fungalChip = chipWithLabel('Fungal');
    await revealChip(tester, fungalChip);
    expect(fungalChip, findsOneWidget);
  });

  testWidgets('Fungal filter narrows the grid to 6 cards', (tester) async {
    await pumpGrid(tester);

    final fungalChip = chipWithLabel('Fungal');
    await revealChip(tester, fungalChip);
    await tester.tap(fungalChip);
    await tester.pumpAndSettle();

    expect(find.byType(DiseaseGridCard), findsNWidgets(6));
  });
}
