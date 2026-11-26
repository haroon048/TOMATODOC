import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/assistant/models/assistant_disease.dart';
import 'package:frontend/features/assistant/models/chat_message.dart';
import 'package:frontend/features/assistant/providers/assistant_provider.dart';
import 'package:frontend/features/assistant/services/assistant_service.dart';

class FakeAssistantService extends AssistantService {
  final AssistantReply reply;
  final bool shouldFail;

  FakeAssistantService({required this.reply, this.shouldFail = false});

  @override
  Future<AssistantReply> sendMessage({
    required String message,
    required String langCode,
    required List<ChatMessage> history,
  }) async {
    if (shouldFail) {
      throw Exception('No internet connection.');
    }
    return reply;
  }
}

void main() {
  group('AssistantDisease', () {
    test('parses name, severity, description and recommendations', () {
      final disease = AssistantDisease.fromJson({
        'name': 'Leaf Mold',
        'severity': 'High',
        'description': 'A fungal disease.',
        'recommendations': ['Remove infected leaves', 'Improve airflow'],
      });
      expect(disease.name, 'Leaf Mold');
      expect(disease.severity, 'High');
      expect(disease.description, 'A fungal disease.');
      expect(disease.recommendations, ['Remove infected leaves', 'Improve airflow']);
    });

    test('tolerates missing recommendations', () {
      final disease = AssistantDisease.fromJson({
        'name': 'Healthy Tomato Leaf',
        'severity': 'None',
        'description': 'Looks healthy.',
      });
      expect(disease.recommendations, isEmpty);
    });
  });

  group('AssistantReply', () {
    test('parses reply, disease and suggestions', () {
      final reply = AssistantReply.fromJson({
        'reply': 'Ye Leaf Mold hai.',
        'disease': {
          'name': 'Leaf Mold',
          'severity': 'High',
          'description': 'A fungal disease.',
          'recommendations': ['Remove infected leaves'],
        },
        'suggestions': ['Ilaaj kya hai?', 'Dawa kab spray karun?'],
      });
      expect(reply.reply, 'Ye Leaf Mold hai.');
      expect(reply.disease?.name, 'Leaf Mold');
      expect(reply.suggestions, ['Ilaaj kya hai?', 'Dawa kab spray karun?']);
    });

    test('parses a reply without a disease', () {
      final reply = AssistantReply.fromJson({
        'reply': 'Main sirf tamatar ki beemariyon mein madad kar sakta hun.',
        'disease': null,
        'suggestions': [],
      });
      expect(reply.disease, isNull);
      expect(reply.suggestions, isEmpty);
    });
  });

  group('AssistantService', () {
    test('chat endpoint targets the backend /chat/ path', () {
      expect(AssistantService.chatEndpoint.endsWith('/chat/'), isTrue);
      expect(AssistantService.chatEndpoint, contains('http'));
    });
  });

  group('AssistantProvider', () {
    test('sendMessage appends user and assistant messages', () async {
      final provider = AssistantProvider(
        service: FakeAssistantService(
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
      await provider.sendMessage(
        'Mere patte par safed daagh hain',
        langCode: 'ur_roman',
      );
      expect(provider.messages.length, 2);
      expect(provider.messages.first.isUser, isTrue);
      expect(provider.messages.first.text, 'Mere patte par safed daagh hain');
      expect(provider.messages.last.isUser, isFalse);
      expect(provider.messages.last.text, 'Ye Leaf Mold hai.');
      expect(provider.messages.last.disease?.name, 'Leaf Mold');
      expect(provider.suggestions, ['Ilaaj kya hai?']);
      expect(provider.isTyping, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('sendMessage surfaces a clear error and keeps the user message', () async {
      final provider = AssistantProvider(
        service: FakeAssistantService(
          reply: const AssistantReply(reply: ''),
          shouldFail: true,
        ),
      );
      await provider.sendMessage('Hello', langCode: 'en');
      expect(provider.messages.length, 1);
      expect(provider.messages.first.isUser, isTrue);
      expect(provider.errorMessage, contains('No internet'));
      expect(provider.isTyping, isFalse);
    });

    test('empty messages are ignored', () async {
      final provider = AssistantProvider(
        service: FakeAssistantService(
          reply: const AssistantReply(reply: 'Hi'),
        ),
      );
      await provider.sendMessage('   ', langCode: 'en');
      expect(provider.messages, isEmpty);
    });
  });
}
