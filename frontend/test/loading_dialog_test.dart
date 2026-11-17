import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/auth/widgets/loading_dialog.dart';

/// Loading popup (Nov 17, 2026): shows a spinner + message, hides on
/// demand. The popup is modal, so hide() is called directly with a
/// context from the page behind it.
void main() {
  testWidgets('LoadingDialog shows message and hides', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () =>
                    LoadingDialog.show(context, 'Signing in…'),
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pump();

    expect(find.text('Signing in…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    final pageContext = tester.element(find.text('Show'));
    LoadingDialog.hide(pageContext);
    await tester.pump();

    expect(find.text('Signing in…'), findsNothing);
  });
}
