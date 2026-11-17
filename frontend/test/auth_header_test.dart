import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/auth/widgets/auth_logo_header.dart';

/// Auth header redesign (Nov 17, 2026): gradient band with logo,
/// TOMATODOC, title and subtitle, optional back button. Pumped on a
/// narrow 360px surface at 1.3x text scale; a RenderFlex overflow
/// fails the test.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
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
    await tester.pump();
  }

  testWidgets('Auth header shows brand, title and subtitle', (tester) async {
    await pump(
      tester,
      const AuthLogoHeader(
        title: 'Welcome Back',
        subtitle: 'Sign in to analyze tomato leaves',
      ),
    );

    expect(find.text('TOMATODOC'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign in to analyze tomato leaves'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsNothing);
  });

  testWidgets('Auth header back button calls onBack', (tester) async {
    var pressed = false;

    await pump(
      tester,
      AuthLogoHeader(
        title: 'Create Account',
        subtitle: 'Join TomatoDoc',
        onBack: () => pressed = true,
      ),
    );

    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    expect(pressed, isTrue);
  });
}
