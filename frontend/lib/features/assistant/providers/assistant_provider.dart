import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../models/chat_message.dart';
import '../services/assistant_service.dart';

class AssistantProvider extends ChangeNotifier {
  static const int _maxStoredMessages = 50;

  final AssistantService _service;

  static String historyKeyForUser(String? uid) {
    if (uid == null) {
      return '${AppConstants.keyAssistantChatHistory}_guest';
    }
    return '${AppConstants.keyAssistantChatHistory}_$uid';
  }

  static String? _firebaseUid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  static Stream<String?> _firebaseAuthChanges() {
    try {
      return FirebaseAuth.instance
          .authStateChanges()
          .map((user) => user?.uid);
    } catch (_) {
      return const Stream.empty();
    }
  }

  AssistantProvider({
    AssistantService? service,
    String? userId,
    Stream<String?>? authStateChanges,
  }) : _service = service ?? AssistantService() {
    _currentUserId = userId ?? _firebaseUid();
    historyReady = _loadHistory();
    _authSubscription =
        (authStateChanges ?? _firebaseAuthChanges()).listen(_onAuthChanged);
  }

  late final Future<void> historyReady;
  StreamSubscription<String?>? _authSubscription;
  String? _currentUserId;

  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  final Set<ChatMessage> _failedMessages = {};

  bool _isTyping = false;
  bool get isTyping => _isTyping;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<String> get suggestions {
    if (_messages.isEmpty || _messages.last.isUser) return <String>[];
    return _messages.last.suggestions;
  }

  Future<void> _onAuthChanged(String? uid) async {
    if (uid == _currentUserId) return;
    await historyReady;
    await _saveHistory();
    _currentUserId = uid;
    _messages.clear();
    _failedMessages.clear();
    await _loadHistory();
    notifyListeners();
  }

  Future<void> sendMessage(String text, {required String langCode}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isTyping) return;
    final priorHistory = List<ChatMessage>.unmodifiable(_messages);
    final userMessage = ChatMessage(isUser: true, text: trimmed);
    _errorMessage = null;
    _messages.add(userMessage);
    await _saveHistory();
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
      await _saveHistory();
    } catch (e) {
      _failedMessages.add(userMessage);
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

  bool isFailed(ChatMessage message) => _failedMessages.contains(message);

  Future<void> retryFailedMessage(
    ChatMessage message, {
    required String langCode,
  }) async {
    if (!_failedMessages.contains(message) || _isTyping) return;
    _failedMessages.remove(message);
    _messages.remove(message);
    await _saveHistory();
    notifyListeners();
    await sendMessage(message.text, langCode: langCode);
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyAssistantChatHistory);
      final jsonStr = prefs.getString(historyKeyForUser(_currentUserId));
      if (jsonStr == null || jsonStr.isEmpty) return;
      final List<dynamic> decoded = json.decode(jsonStr);
      final loaded = decoded
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
      _messages
        ..clear()
        ..addAll(_trimmed(loaded));
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveHistory() async {
    try {
      final trimmed = _trimmed(_messages);
      if (trimmed.length != _messages.length) {
        _messages
          ..clear()
          ..addAll(trimmed);
      }
      final prefs = await SharedPreferences.getInstance();
      final jsonList = trimmed.map((m) => m.toJson()).toList();
      await prefs.setString(
        historyKeyForUser(_currentUserId),
        json.encode(jsonList),
      );
    } catch (_) {}
  }

  List<ChatMessage> _trimmed(List<ChatMessage> messages) {
    if (messages.length <= _maxStoredMessages) return messages;
    return messages.sublist(messages.length - _maxStoredMessages);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
