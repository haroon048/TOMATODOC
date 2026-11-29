import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/auth/widgets/otp_code_field.dart';

void main() {
  group('OtpCodeField', () {
    late String reported;
    late GlobalKey<OtpCodeFieldState> fieldKey;

    Future<void> pumpField(WidgetTester tester) async {
      reported = '';
      fieldKey = GlobalKey<OtpCodeFieldState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OtpCodeField(
              key: fieldKey,
              onChanged: (code) => reported = code,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    bool hasFocus(WidgetTester tester, int index) {
      final element = tester.element(find.byType(TextField).at(index));
      return Focus.of(element).hasFocus;
    }

    String boxText(WidgetTester tester, int index) {
      final field =
          tester.widget<TextField>(find.byType(TextField).at(index));
      return field.controller?.text ?? '';
    }

    testWidgets('typing one digit advances focus and reports the code',
        (tester) async {
      await pumpField(tester);
      await tester.enterText(find.byType(TextField).at(0), '1');
      await tester.pump();
      expect(reported, '1');
      expect(hasFocus(tester, 1), isTrue);
      await tester.enterText(find.byType(TextField).at(1), '2');
      await tester.pump();
      expect(reported, '12');
      expect(hasFocus(tester, 2), isTrue);
    });

    testWidgets('typing all six digits reports the full code',
        (tester) async {
      await pumpField(tester);
      const digits = '123456';
      for (var i = 0; i < digits.length; i++) {
        await tester.enterText(
          find.byType(TextField).at(i),
          digits[i],
        );
        await tester.pump();
      }
      expect(reported, '123456');
    });

    testWidgets('pasting six digits distributes them across the boxes',
        (tester) async {
      await pumpField(tester);
      await tester.enterText(find.byType(TextField).at(0), '123456');
      await tester.pump();
      expect(reported, '123456');
      for (var i = 0; i < 6; i++) {
        expect(boxText(tester, i), '${i + 1}');
      }
    });

    testWidgets('backspace on an empty box moves focus back',
        (tester) async {
      await pumpField(tester);
      await tester.enterText(find.byType(TextField).at(0), '1');
      await tester.pump();
      expect(hasFocus(tester, 1), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(hasFocus(tester, 0), isTrue);
    });

    testWidgets('clear empties every box', (tester) async {
      await pumpField(tester);
      await tester.enterText(find.byType(TextField).at(0), '123456');
      await tester.pump();
      expect(reported, '123456');
      fieldKey.currentState?.clear();
      await tester.pump();
      expect(reported, '');
      for (var i = 0; i < 6; i++) {
        expect(boxText(tester, i), '');
      }
    });
  });
}
