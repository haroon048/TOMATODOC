import 'assistant_disease.dart';

class ChatMessage {
  final bool isUser;
  final String text;
  final AssistantDisease? disease;
  final List<String> suggestions;

  const ChatMessage({
    required this.isUser,
    required this.text,
    this.disease,
    this.suggestions = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'isUser': isUser,
      'text': text,
      'disease': disease?.toJson(),
      'suggestions': suggestions,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final diseaseJson = json['disease'];
    final suggestionList = json['suggestions'];
    return ChatMessage(
      isUser: json['isUser'] as bool? ?? false,
      text: json['text'] as String? ?? '',
      disease: diseaseJson is Map
          ? AssistantDisease.fromJson(
              Map<String, dynamic>.from(diseaseJson),
            )
          : null,
      suggestions: suggestionList is List
          ? suggestionList.map((e) => e.toString()).toList()
          : <String>[],
    );
  }
}
