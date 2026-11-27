import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:frontend/features/assistant/models/chat_message.dart';
import 'package:frontend/features/assistant/services/assistant_service.dart';

void main() {
  group('M21: assistant sends the last 6 history messages', () {
    test('sends the last 6 messages when history is longer than 6', () async {
      Map<String, dynamic>? capturedBody;
      final service = AssistantService(
        client: MockClient((request) async {
          capturedBody = json.decode(request.body) as Map<String, dynamic>;
          return http.Response(
            json.encode({
              'success': true,
              'reply': 'ok',
              'suggestions': [],
            }),
            200,
          );
        }),
      );
      final history = List.generate(
        10,
        (i) => ChatMessage(isUser: i.isEven, text: 'msg$i'),
      );
      await service.sendMessage(
        message: 'new question',
        langCode: 'en',
        history: history,
      );
      final sent = (capturedBody!['history'] as List)
          .cast<Map<String, dynamic>>();
      expect(sent.length, 6);
      expect(
        sent.map((m) => m['text']).toList(),
        ['msg4', 'msg5', 'msg6', 'msg7', 'msg8', 'msg9'],
      );
      expect(sent.first['role'], 'user');
      expect(sent.last['role'], 'assistant');
    });

    test('sends all history when it is shorter than 6', () async {
      Map<String, dynamic>? capturedBody;
      final service = AssistantService(
        client: MockClient((request) async {
          capturedBody = json.decode(request.body) as Map<String, dynamic>;
          return http.Response(
            json.encode({'success': true, 'reply': 'ok'}),
            200,
          );
        }),
      );
      final history = List.generate(
        3,
        (i) => ChatMessage(isUser: i.isEven, text: 'msg$i'),
      );
      await service.sendMessage(
        message: 'hello',
        langCode: 'en',
        history: history,
      );
      final sent = (capturedBody!['history'] as List)
          .cast<Map<String, dynamic>>();
      expect(sent.map((m) => m['text']).toList(), ['msg0', 'msg1', 'msg2']);
    });
  });

  group('M2: assistant timeout becomes a friendly message', () {
    test('a TimeoutException is reported as the server waking up', () async {
      final service = AssistantService(
        client: MockClient((_) async {
          throw TimeoutException('Future not completed');
        }),
      );
      await expectLater(
        service.sendMessage(
          message: 'hello',
          langCode: 'en',
          history: const [],
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('waking up'),
          ),
        ),
      );
    });

    test('a slow server hits the whole-call timeout quickly', () async {
      final service = AssistantService(
        client: MockClient((_) async {
          await Future.delayed(const Duration(seconds: 5));
          return http.Response(
            json.encode({'success': true, 'reply': 'late'}),
            200,
          );
        }),
        receiveTimeout: const Duration(milliseconds: 100),
        firstCallTimeout: const Duration(milliseconds: 100),
      );
      final stopwatch = Stopwatch()..start();
      await expectLater(
        service.sendMessage(
          message: 'hello',
          langCode: 'en',
          history: const [],
        ),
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
}
