import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/navigation/widgets/bottom_nav_bar.dart';

/// Floating pill navbar (Nov 17, 2026 redesign): 4 labelled tabs + the
/// centre Scan button, on a narrow 360px phone surface at 1.3x text
/// scale. A RenderFlex overflow fails the test.
void main() {
  testWidgets('BottomNavBar shows all tabs and reports taps',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    int? tappedIndex;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: const SizedBox.shrink(),
          bottomNavigationBar: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.3),
              ),
              child: BottomNavBar(
                currentIndex: 0,
                onTap: (index) => tappedIndex = index,
                isDark: false,
                labels: const ['Home', 'Guide', 'History', 'Settings'],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byIcon(Icons.center_focus_strong_rounded), findsOneWidget);

    await tester.tap(find.text('History'));
    expect(tappedIndex, 3);

    await tester.tap(find.byIcon(Icons.center_focus_strong_rounded));
    expect(tappedIndex, 1);
  });
}
