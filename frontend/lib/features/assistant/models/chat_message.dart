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
}
