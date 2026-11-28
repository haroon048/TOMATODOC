import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/backend_warmup_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('BackendWarmupService', () {
    test('pings /health once and respects the cooldown', () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        expect(request.url.path, '/health');
        return http.Response('{"status":"healthy"}', 200);
      });
      final service = BackendWarmupService(clientFactory: () => client);
      await service.warmUp();
      await service.warmUp();
      expect(calls, 1);
    });

    test('never throws when the backend is unreachable', () async {
      final client = MockClient(
        (_) async => throw http.ClientException('down'),
      );
      final service = BackendWarmupService(clientFactory: () => client);
      await service.warmUp();
    });
  });
}
