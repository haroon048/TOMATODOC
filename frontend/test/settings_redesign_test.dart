import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/settings/widgets/backend_status_row.dart';
import 'package:frontend/features/settings/widgets/theme_segmented_control.dart';

/// Settings redesign (Nov 17, 2026): segmented theme control + live
/// backend status row, on a narrow 360px phone surface at 1.3x text
/// scale. A RenderFlex overflow fails the test.
void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool largeText = false,
  }) async {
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
                textScaler: TextScaler.linear(largeText ? 1.3 : 1.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
    // Plain pump, not pumpAndSettle: the "checking" spinner animates
    // forever, so pumpAndSettle would time out.
    await tester.pump();
  }

  testWidgets('Theme segmented control reports the tapped mode',
      (tester) async {
    ThemeMode? picked;

    await pump(
      tester,
      ThemeSegmentedControl(
        mode: ThemeMode.light,
        isDark: false,
        onChanged: (mode) => picked = mode,
      ),
      largeText: true,
    );

    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    expect(picked, ThemeMode.dark);

    await tester.tap(find.text('Light'));
    expect(picked, ThemeMode.light);
  });

  testWidgets('Backend status row shows each state', (tester) async {
    var refreshes = 0;

    await pump(
      tester,
      BackendStatusRow(
        status: BackendStatus.connected,
        onRefresh: () => refreshes++,
      ),
    );
    expect(find.text('Connected'), findsOneWidget);

    await pump(
      tester,
      BackendStatusRow(
        status: BackendStatus.unreachable,
        onRefresh: () => refreshes++,
      ),
    );
    expect(find.text('Unreachable'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh_rounded));
    expect(refreshes, 1);

    await pump(
      tester,
      BackendStatusRow(
        status: BackendStatus.checking,
        onRefresh: () => refreshes++,
      ),
    );
    expect(find.text('Checking…'), findsOneWidget);
  });
}
