import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/assistant/models/assistant_disease.dart';
import 'package:frontend/features/assistant/models/chat_message.dart';
import 'package:frontend/features/assistant/models/mic_issue.dart';
import 'package:frontend/features/assistant/providers/assistant_provider.dart';
import 'package:frontend/features/assistant/services/assistant_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeHistoryAssistantService extends AssistantService {
  final AssistantReply reply;

  FakeHistoryAssistantService({required this.reply});

  @override
  Future<AssistantReply> sendMessage({
    required String message,
    required String langCode,
    required List<ChatMessage> history,
  }) async {
    return reply;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ChatMessage serialization', () {
    test('toJson/fromJson round-trips a reply with disease and suggestions',
        () {
      const message = ChatMessage(
        isUser: false,
        text: 'Ye Leaf Mold hai.',
        disease: AssistantDisease(
          name: 'Leaf Mold',
          severity: 'High',
          description: 'A fungal disease.',
          recommendations: ['Remove infected leaves'],
        ),
        suggestions: ['Ilaaj kya hai?'],
      );
      final restored = ChatMessage.fromJson(message.toJson());
      expect(restored.isUser, isFalse);
      expect(restored.text, 'Ye Leaf Mold hai.');
      expect(restored.disease?.name, 'Leaf Mold');
      expect(restored.disease?.recommendations, ['Remove infected leaves']);
      expect(restored.suggestions, ['Ilaaj kya hai?']);
    });

    test('fromJson tolerates missing disease and suggestions', () {
      final restored = ChatMessage.fromJson({'isUser': true, 'text': 'Hello'});
      expect(restored.isUser, isTrue);
      expect(restored.text, 'Hello');
      expect(restored.disease, isNull);
      expect(restored.suggestions, isEmpty);
    });

    test('AssistantDisease toJson/fromJson round-trips', () {
      const disease = AssistantDisease(
        name: 'Leaf Mold',
        severity: 'High',
        description: 'A fungal disease.',
        recommendations: ['Remove infected leaves', 'Improve airflow'],
      );
      final restored = AssistantDisease.fromJson(disease.toJson());
      expect(restored.name, 'Leaf Mold');
      expect(restored.severity, 'High');
      expect(restored.description, 'A fungal disease.');
      expect(restored.recommendations,
          ['Remove infected leaves', 'Improve airflow']);
    });
  });

  group('AssistantProvider history persistence', () {
    test('sent messages are saved and restored by a new provider', () async {
      final provider = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(
            reply: 'Ye Leaf Mold hai.',
            disease: AssistantDisease(
              name: 'Leaf Mold',
              severity: 'High',
              description: 'A fungal disease.',
              recommendations: ['Remove infected leaves'],
            ),
            suggestions: ['Ilaaj kya hai?'],
          ),
        ),
      );
      await provider.historyReady;
      await provider.sendMessage(
        'Mere patte par safed daagh hain',
        langCode: 'ur_roman',
      );

      final prefs = await SharedPreferences.getInstance();
      final saved =
          prefs.getString(AssistantProvider.historyKeyForUser(null)) ?? '';
      final List<dynamic> decoded = json.decode(saved);
      expect(decoded.length, 2);
      expect(decoded.first['text'], 'Mere patte par safed daagh hain');
      expect(decoded.last['disease']['name'], 'Leaf Mold');

      final reopened = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: ''),
        ),
      );
      await reopened.historyReady;
      expect(reopened.messages.length, 2);
      expect(reopened.messages.first.text, 'Mere patte par safed daagh hain');
      expect(reopened.messages.last.text, 'Ye Leaf Mold hai.');
      expect(reopened.messages.last.disease?.name, 'Leaf Mold');
      expect(reopened.suggestions, ['Ilaaj kya hai?']);
    });

    test('stored history is capped at the last 50 messages', () async {
      final prefs = await SharedPreferences.getInstance();
      final seeded = List.generate(
        55,
        (i) => ChatMessage(isUser: i.isEven, text: 'Message $i').toJson(),
      );
      await prefs.setString(
        AssistantProvider.historyKeyForUser(null),
        json.encode(seeded),
      );

      final provider = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: 'Reply'),
        ),
      );
      await provider.historyReady;
      expect(provider.messages.length, 50);
      expect(provider.messages.first.text, 'Message 5');
      expect(provider.messages.last.text, 'Message 54');

      await provider.sendMessage('One more', langCode: 'en');
      final saved =
          prefs.getString(AssistantProvider.historyKeyForUser(null)) ?? '';
      final List<dynamic> decoded = json.decode(saved);
      expect(decoded.length, 50);
      expect(decoded.last['text'], 'Reply');
    });
  });

  group('AssistantProvider per-user history', () {
    test('two user ids get separate histories', () async {
      final providerA = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: 'Reply A'),
        ),
        userId: 'userA',
      );
      await providerA.historyReady;
      await providerA.sendMessage('Hello from A', langCode: 'en');

      final providerB = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: 'Reply B'),
        ),
        userId: 'userB',
      );
      await providerB.historyReady;
      expect(providerB.messages, isEmpty);
      await providerB.sendMessage('Hello from B', langCode: 'en');

      final reopenedA = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: ''),
        ),
        userId: 'userA',
      );
      await reopenedA.historyReady;
      expect(reopenedA.messages.length, 2);
      expect(reopenedA.messages.first.text, 'Hello from A');
      expect(reopenedA.messages.last.text, 'Reply A');

      final prefs = await SharedPreferences.getInstance();
      final savedB =
          prefs.getString(AssistantProvider.historyKeyForUser('userB')) ?? '';
      final decodedB = json.decode(savedB) as List<dynamic>;
      expect(decodedB.length, 2);
      expect(decodedB.first['text'], 'Hello from B');
      expect(decodedB.last['text'], 'Reply B');
    });

    test('guest history is separate from logged-in history', () async {
      final guest = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: 'Guest reply'),
        ),
      );
      await guest.historyReady;
      await guest.sendMessage('Hello guest', langCode: 'en');

      final userA = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: 'Reply A'),
        ),
        userId: 'userA',
      );
      await userA.historyReady;
      expect(userA.messages, isEmpty);

      final reopenedGuest = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: ''),
        ),
      );
      await reopenedGuest.historyReady;
      expect(reopenedGuest.messages.length, 2);
      expect(reopenedGuest.messages.first.text, 'Hello guest');
    });

    test('switching users does not leak messages', () async {
      final authChanges = StreamController<String?>();
      final provider = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: 'Reply A'),
        ),
        userId: 'userA',
        authStateChanges: authChanges.stream,
      );
      await provider.historyReady;
      await provider.sendMessage('Hello from A', langCode: 'en');
      expect(provider.messages.length, 2);

      authChanges.add('userB');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(provider.messages, isEmpty);

      await provider.sendMessage('Hello from B', langCode: 'en');
      expect(provider.messages.length, 2);
      expect(provider.messages.first.text, 'Hello from B');

      authChanges.add('userA');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(provider.messages.length, 2);
      expect(provider.messages.first.text, 'Hello from A');
      expect(provider.messages.last.text, 'Reply A');

      final prefs = await SharedPreferences.getInstance();
      final savedB =
          prefs.getString(AssistantProvider.historyKeyForUser('userB')) ?? '';
      final decodedB = json.decode(savedB) as List<dynamic>;
      expect(decodedB.first['text'], 'Hello from B');

      await authChanges.close();
      provider.dispose();
    });
  });

  group('AssistantProvider microphone failures', () {
    test('startListening fails as recognizer issue when no platform',
        () async {
      final provider = AssistantProvider(
        service: FakeHistoryAssistantService(
          reply: const AssistantReply(reply: 'Reply'),
        ),
      );
      await provider.historyReady;
      final ok = await provider.startListening(langCode: 'ur_roman');
      expect(ok, isFalse);
      expect(provider.micIssue, MicIssue.recognizer);
      provider.dispose();
    });
  });
}
