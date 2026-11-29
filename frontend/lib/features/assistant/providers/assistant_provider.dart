import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/constants/app_constants.dart';
import '../../../services/voice_assistant_service.dart';
import '../models/chat_message.dart';
import '../models/mic_issue.dart';
import '../services/assistant_service.dart';
import '../services/tts_settings_service.dart';

class AssistantProvider extends ChangeNotifier {
  static const int _maxStoredMessages = 50;

  final AssistantService _service;
  final TtsSettingsService _ttsSettings;
  final SpeechToText _speech = SpeechToText();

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
    TtsSettingsService? ttsSettings,
  })  : _service = service ?? AssistantService(),
        _ttsSettings = ttsSettings ?? TtsSettingsService() {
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

  bool _isListening = false;
  bool get isListening => _isListening;

  bool _speechAvailable = false;
  bool get speechAvailable => _speechAvailable;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _voiceNotice = false;
  bool get voiceNotice => _voiceNotice;

  bool _englishVoiceFallback = false;
  bool get englishVoiceFallback => _englishVoiceFallback;

  MicIssue? _micIssue;
  MicIssue? get micIssue => _micIssue;

  String _recognizedText = '';
  String get recognizedText => _recognizedText;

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
      _lastLangCode = langCode;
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

  Future<bool> startListening({required String langCode}) async {
    _micIssue = null;
    try {
      var status = await Permission.microphone.status;
      if (status.isDenied) {
        status = await Permission.microphone.request();
      }
      if (!status.isGranted) {
        _micIssue = MicIssue.permission;
        _speechAvailable = false;
        notifyListeners();
        return false;
      }
    } catch (_) {
      // Permission plugin unavailable (e.g. web) — fall through to the
      // recognizer's own permission request inside initialize().
    }
    try {
      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'notListening' || status == 'done') &&
              _isListening) {
            _isListening = false;
            notifyListeners();
          }
        },
        onError: (_) {
          if (_isListening) {
            _isListening = false;
            notifyListeners();
          }
        },
      );
    } on PlatformException catch (_) {
      _micIssue = MicIssue.recognizer;
      _speechAvailable = false;
      notifyListeners();
      return false;
    } catch (_) {
      _micIssue = MicIssue.recognizer;
      _speechAvailable = false;
      notifyListeners();
      return false;
    }
    if (!_speechAvailable) {
      _micIssue = MicIssue.recognizer;
      notifyListeners();
      return false;
    }
    final effectiveLang = _englishVoiceFallback ? 'en' : langCode;
    final desired = listenLocaleCandidates(effectiveLang).first;
    final localeId = await _resolveListenLocale(effectiveLang);
    if (localeId.split('-').first != desired.split('-').first) {
      _micIssue = MicIssue.localeFallback;
    }
    _recognizedText = '';
    try {
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: localeId,
        ),
        onResult: (result) {
          _recognizedText = result.recognizedWords;
          notifyListeners();
        },
      );
    } catch (_) {
      _micIssue = MicIssue.recognizer;
      _isListening = false;
      notifyListeners();
      return false;
    }
    _isListening = true;
    notifyListeners();
    return true;
  }

  static List<String> listenLocaleCandidates(String langCode) {
    switch (langCode) {
      case 'en':
        return const ['en-US'];
      case 'ur':
      case 'ur_roman':
        return const ['ur-PK'];
      case 'pa':
        return const ['pa-PK'];
      case 'ps':
        return const ['ps-AF', 'ps-PK'];
      case 'sd':
        return const ['sd-PK'];
      default:
        return const ['ur-PK'];
    }
  }

  static String resolveListenLocale(String langCode, List<String> offered) {
    final candidates = listenLocaleCandidates(langCode);
    for (final candidate in candidates) {
      if (offered.contains(candidate)) return candidate;
    }
    final prefix = candidates.first.split('-').first;
    final sameLanguage =
        offered.where((id) => id.split('-').first == prefix).toList();
    if (sameLanguage.isNotEmpty) return sameLanguage.first;
    for (final fallback in ['ur-PK', 'en-US']) {
      if (offered.contains(fallback)) return fallback;
    }
    if (offered.isNotEmpty) return offered.first;
    return candidates.first;
  }

  Future<String> _resolveListenLocale(String langCode) async {
    try {
      final offered = await _speech.locales();
      return resolveListenLocale(
        langCode,
        offered.map((locale) => locale.localeId).toList(),
      );
    } catch (_) {
      return listenLocaleCandidates(langCode).first;
    }
  }

  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (_) {}
    _isListening = false;
    notifyListeners();
  }

  Future<void> speakMessage(ChatMessage message, {String? langCode}) async {
    if (message.isUser || message.text.isEmpty) return;
    final code = _englishVoiceFallback ? 'en' : (langCode ?? _lastLangCode);
    _lastLangCode = code;
    final native = await VoiceAssistantService.speakText(
      message.text,
      code,
    );
    if (!native && !_voiceNotice && !_englishVoiceFallback) {
      _voiceNotice = true;
      notifyListeners();
    }
  }

  String _lastLangCode = 'en';

  void clearVoiceNotice() {
    _voiceNotice = false;
    notifyListeners();
  }

  void clearMicIssue() {
    _micIssue = null;
    notifyListeners();
  }

  Future<void> continueWithEnglishVoice({bool speakLastReply = false}) async {
    _englishVoiceFallback = true;
    _voiceNotice = false;
    _micIssue = null;
    notifyListeners();
    if (!speakLastReply) return;
    for (var i = _messages.length - 1; i >= 0; i--) {
      if (!_messages[i].isUser) {
        await speakMessage(_messages[i], langCode: 'en');
        return;
      }
    }
  }

  Future<void> openVoiceSettings() async {
    final opened = await _ttsSettings.openTtsSettings();
    if (opened) return;
    await openMicSettings();
  }

  Future<void> openMicSettings() async {
    try {
      await openAppSettings();
    } catch (_) {}
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _speech.cancel();
    VoiceAssistantService.stopSpeech();
    super.dispose();
  }
}
