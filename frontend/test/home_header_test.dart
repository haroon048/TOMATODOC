import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frontend/app/theme/app_theme.dart';
import 'package:frontend/app/theme/theme_provider.dart';
import 'package:frontend/core/localization/app_language.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/dashboard/widgets/home_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Home header redesign (Nov 17, 2026): avatar + greeting + two
/// circular action buttons. Pumped on a narrow 360px surface at 1.3x
/// text scale; a RenderFlex overflow fails the test.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final themeNotifier = ThemeModeNotifier();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeNotifier),
          ChangeNotifierProvider(create: (_) => LanguageNotifier()),
        ],
        child: ListenableBuilder(
          listenable: themeNotifier,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeNotifier.themeMode,
            home: Scaffold(
              body: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(1.3),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('HomeHeader shows greeting and toggles theme', (tester) async {
    await pump(
      tester,
      const HomeHeader(
        userName: 'Haroon',
        subtitle: 'Welcome to TomatoDoc',
      ),
    );

    expect(find.text('Hello, Haroon'), findsOneWidget);
    expect(find.text('Welcome to TomatoDoc'), findsOneWidget);
    expect(find.text('H'), findsOneWidget);
    // Light mode: the button shows the moon (tap to go dark).
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();

    // Dark mode now: the button shows the sun (tap to go light).
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
  });
}
