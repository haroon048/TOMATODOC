import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../services/voice_assistant_service.dart';
import '../models/chat_message.dart';
import '../services/assistant_service.dart';

class AssistantProvider extends ChangeNotifier {
  final AssistantService _service;
  final SpeechToText _speech = SpeechToText();

  AssistantProvider({AssistantService? service})
      : _service = service ?? AssistantService();

  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  bool _isTyping = false;
  bool get isTyping => _isTyping;

  bool _isListening = false;
  bool get isListening => _isListening;

  bool _speechAvailable = false;
  bool get speechAvailable => _speechAvailable;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String _recognizedText = '';
  String get recognizedText => _recognizedText;

  List<String> get suggestions {
    if (_messages.isEmpty || _messages.last.isUser) return <String>[];
    return _messages.last.suggestions;
  }

  Future<void> sendMessage(String text, {required String langCode}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isTyping) return;
    final priorHistory = List<ChatMessage>.unmodifiable(_messages);
    _errorMessage = null;
    _messages.add(ChatMessage(isUser: true, text: trimmed));
    _isTyping = true;
    notifyListeners();
    try {
      final reply = await _service.sendMessage(
        message: trimmed,
        langCode: langCode,
        history: priorHistory,
      );
      _messages.add(
        ChatMessage(
          isUser: false,
          text: reply.reply,
          disease: reply.disease,
          suggestions: reply.suggestions,
        ),
      );
      _speak(reply.reply, langCode);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

  Future<bool> startListening({required String langCode}) async {
    try {
      _speechAvailable = await _speech.initialize();
      if (!_speechAvailable) {
        notifyListeners();
        return false;
      }
      _recognizedText = '';
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: _speechLocale(langCode),
        ),
        onResult: (result) {
          _recognizedText = result.recognizedWords;
          notifyListeners();
        },
      );
      _isListening = true;
      notifyListeners();
      return true;
    } catch (_) {
      _isListening = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (_) {}
    _isListening = false;
    notifyListeners();
  }

  void speakMessage(ChatMessage message) {
    if (message.isUser || message.text.isEmpty) return;
    VoiceAssistantService.speakText(message.text, _lastLangCode);
  }

  String _lastLangCode = 'en';

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _speak(String text, String langCode) {
    if (text.isEmpty) return;
    _lastLangCode = langCode;
    VoiceAssistantService.speakText(text, langCode);
  }

  String _speechLocale(String langCode) {
    switch (langCode) {
      case 'en':
        return 'en-US';
      default:
        return 'ur-PK';
    }
  }

  @override
  void dispose() {
    _speech.cancel();
    VoiceAssistantService.stopSpeech();
    super.dispose();
  }
}
