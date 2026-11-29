import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String readSource(String path) => File(path).readAsStringSync();

void main() {
  group('Email verification never signs the user out', () {
    test('verify, register and login screens never call logout', () {
      for (final path in [
        'lib/features/auth/screens/email_verification_screen.dart',
        'lib/features/auth/screens/register_screen.dart',
        'lib/features/auth/screens/login_screen.dart',
      ]) {
        expect(
          readSource(path),
          isNot(contains('logout()')),
          reason: '$path must keep the Firebase session',
        );
      }
    });

    test('verify screen re-checks verification when the app resumes', () {
      final source = readSource(
        'lib/features/auth/screens/email_verification_screen.dart',
      );
      expect(source, contains('WidgetsBindingObserver'));
      expect(source, contains('didChangeAppLifecycleState'));
      expect(source, contains('AppLifecycleState.resumed'));
      expect(source, contains('checkEmailVerified'));
    });

    test('splash reloads the user before routing', () {
      final source = readSource(
        'lib/features/splash/screens/splash_screen.dart',
      );
      final reloadAt = source.indexOf('reloadUser()');
      final routeAt = source.indexOf('isEmailVerified');
      expect(reloadAt, isNot(-1));
      expect(routeAt, isNot(-1));
      expect(reloadAt, lessThan(routeAt));
    });
  });
}
