import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/core/constants/backend_config.dart';

void main() {
  group('BackendConfig', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await BackendConfig.clear();
    });

    test('normalize adds http and strips trailing slashes', () {
      expect(
        BackendConfig.normalize('192.168.1.5:8000'),
        'http://192.168.1.5:8000',
      );
      expect(
        BackendConfig.normalize('http://192.168.1.5:8000///'),
        'http://192.168.1.5:8000',
      );
      expect(
        BackendConfig.normalize('https://example.com:8000'),
        'https://example.com:8000',
      );
    });

    test('save + load round-trips the custom URL', () async {
      await BackendConfig.save('http://192.168.1.5:8000');
      BackendConfig.customBaseUrl = null;
      await BackendConfig.load();
      expect(BackendConfig.customBaseUrl, 'http://192.168.1.5:8000');
    });

    test('clear removes the custom URL', () async {
      await BackendConfig.save('http://192.168.1.5:8000');
      await BackendConfig.clear();
      expect(BackendConfig.customBaseUrl, isNull);
    });
  });
}
