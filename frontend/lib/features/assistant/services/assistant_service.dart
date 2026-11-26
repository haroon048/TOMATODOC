import 'dart:convert';
import 'dart:io';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/direct_http_client.dart';
import '../models/assistant_disease.dart';
import '../models/chat_message.dart';

class AssistantReply {
  final String reply;
  final AssistantDisease? disease;
  final List<String> suggestions;

  const AssistantReply({
    required this.reply,
    this.disease,
    this.suggestions = const [],
  });

  factory AssistantReply.fromJson(Map<String, dynamic> json) {
    final diseaseJson = json['disease'];
    final sugg = json['suggestions'];
    return AssistantReply(
      reply: json['reply'] as String? ?? '',
      disease: diseaseJson is Map<String, dynamic>
          ? AssistantDisease.fromJson(diseaseJson)
          : null,
      suggestions:
          sugg is List ? sugg.map((e) => e.toString()).toList() : <String>[],
    );
  }
}

class AssistantService {
  static String get chatEndpoint => '${ApiConstants.baseUrl}/chat/';

  Future<AssistantReply> sendMessage({
    required String message,
    required String langCode,
    required List<ChatMessage> history,
  }) async {
    final client = DirectHttpClient.create(
      connectionTimeout: ApiConstants.connectTimeout,
    );
    try {
      final uri = Uri.parse(chatEndpoint);
      final historyJson = history
          .take(6)
          .map((m) => {
                'role': m.isUser ? 'user' : 'assistant',
                'text': m.text,
              })
          .toList();
      final response = await client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'message': message,
              'lang': langCode,
              'history': historyJson,
            }),
          )
          .timeout(ApiConstants.receiveTimeout);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (data['success'] == true) {
          return AssistantReply.fromJson(data);
        }
        final serverMessage = data['message'] as String?;
        throw Exception(
          serverMessage != null && serverMessage.isNotEmpty
              ? serverMessage
              : 'Assistant is unavailable right now.',
        );
      }
      throw Exception(
        'Assistant is unavailable right now. (HTTP ${response.statusCode})',
      );
    } on SocketException {
      throw Exception(
        'No internet connection. Please check your network and try again.',
      );
    } finally {
      client.close();
    }
  }
}
