import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:frontend/core/constants/backend_config.dart';
import 'package:frontend/services/ai_service.dart';

void main() {
  group('M2: scan timeout becomes a friendly message', () {
    test('a TimeoutException is reported as the server waking up', () async {
      final service = AIService(
        client: MockClient((_) async {
          throw TimeoutException('Future not completed');
        }),
      );
      await expectLater(
        service.predictDisease(imageBytes: Uint8List.fromList([1, 2, 3])),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('waking up'),
          ),
        ),
      );
    });

    test('the timeout covers the whole call, including the body stream',
        () async {
      final service = AIService(
        client: _SlowBodyClient(),
        receiveTimeout: const Duration(milliseconds: 100),
        firstCallTimeout: const Duration(milliseconds: 100),
      );
      final stopwatch = Stopwatch()..start();
      await expectLater(
        service.predictDisease(imageBytes: Uint8List.fromList([1, 2, 3])),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('waking up'),
          ),
        ),
      );
      stopwatch.stop();
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 3)));
    });
  });

  group('m5: cancel aborts the in-flight request', () {
    test('cancelCurrentRequest ends predictDisease promptly', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        try {
          await Future.delayed(const Duration(seconds: 30));
          request.response.statusCode = 200;
          request.response.write('{"success":true}');
          await request.response.close();
        } catch (_) {}
      });
      final previousUrl = BackendConfig.customBaseUrl;
      BackendConfig.customBaseUrl = 'http://127.0.0.1:${server.port}';
      try {
        final service = AIService(
          receiveTimeout: const Duration(seconds: 30),
          firstCallTimeout: const Duration(seconds: 30),
        );
        final future = service.predictDisease(
          imageBytes: Uint8List.fromList([1, 2, 3]),
        );
        await Future.delayed(const Duration(milliseconds: 300));
        service.cancelCurrentRequest();
        Object? error;
        try {
          await future.timeout(const Duration(seconds: 5));
          fail('predictDisease should have thrown after cancel');
        } on TimeoutException {
          fail('predictDisease did not abort after cancel within 5s');
        } catch (e) {
          error = e;
        }
        expect(error, isNotNull);
      } finally {
        BackendConfig.customBaseUrl = previousUrl;
        await server.close(force: true);
      }
    });
  });
}

class _SlowBodyClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final controller = StreamController<List<int>>();
    Future.delayed(const Duration(seconds: 5), () {
      controller.add(utf8.encode('{"success":true}'));
      controller.close();
    });
    return http.StreamedResponse(controller.stream, 200);
  }
}
