import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/widgets/empty_state.dart';

const _title = 'No plants added yet.';
const _subtitle = 'Add your first plant to track its scans and treatment.';
const _button = 'ADD PLANT';

Future<void> _pump(
  WidgetTester tester,
  Widget Function(BuildContext context, Widget child) wrap, {
  String? buttonText = _button,
}) async {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('My Plants')),
        body: Builder(
          builder: (context) => wrap(
            context,
            EmptyStateWidget(
              icon: Icons.eco_rounded,
              title: _title,
              subtitle: _subtitle,
              buttonText: buttonText,
              onButtonPressed: buttonText == null ? null : () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Empty state centering (360 logical px wide surface)', () {
    testWidgets('centers title, subtitle, icon and button', (tester) async {
      await _pump(tester, (_, child) => child);
      expect(tester.getCenter(find.text(_title)).dx, 180);
      expect(tester.getCenter(find.text(_subtitle)).dx, 180);
      expect(tester.getCenter(find.text(_button)).dx, 180);
      expect(tester.getCenter(find.byIcon(Icons.eco_rounded)).dx, 180);
    });

    testWidgets('stays centered with a right system inset when the parent '
        'SafeArea ignores it', (tester) async {
      await _pump(
        tester,
        (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: const EdgeInsets.only(right: 64),
            viewPadding: const EdgeInsets.only(right: 64),
          ),
          child: SafeArea(left: false, right: false, child: child),
        ),
      );
      expect(tester.getCenter(find.text(_title)).dx, 180);
      expect(tester.getCenter(find.text(_subtitle)).dx, 180);
      expect(tester.getCenter(find.text(_button)).dx, 180);
      expect(tester.getCenter(find.byIcon(Icons.eco_rounded)).dx, 180);
    });

    testWidgets('adds no offset of its own when the parent narrows it', (
      tester,
    ) async {
      await _pump(
        tester,
        (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: const EdgeInsets.only(right: 64),
            viewPadding: const EdgeInsets.only(right: 64),
          ),
          child: SafeArea(child: child),
        ),
      );
      expect(tester.getCenter(find.text(_title)).dx, 148);
      expect(tester.getCenter(find.text(_button)).dx, 148);
    });

    testWidgets('renders without a button when none is given', (tester) async {
      await _pump(tester, (_, child) => child, buttonText: null);
      expect(find.text(_title), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
    });
  });
}
