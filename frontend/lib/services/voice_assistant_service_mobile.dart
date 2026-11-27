import 'dart:async' show unawaited;

import 'package:flutter_tts/flutter_tts.dart';

import '../core/data/disease_repository.dart';

/// Text-to-speech for Android / iOS / macOS / Windows via flutter_tts.
///
/// The old stub did nothing on mobile, so the "Listen" button on the
/// result screen was silent on Haroon's phone. This implementation uses
/// the device's own TTS engine. Web keeps using the browser's
/// speechSynthesis (see voice_assistant_service_web.dart).
///
/// The API stays sync and static on purpose: the result screen calls
/// speakText/stopSpeech without awaiting, exactly as before.
class VoiceAssistantService {
  static final FlutterTts _tts = FlutterTts();

  static void Function()? _onSpeechComplete;
  static bool _speechHandlersWired = false;

  static set onSpeechComplete(void Function()? handler) {
    _onSpeechComplete = handler;
    if (handler != null) _wireSpeechHandlers();
  }

  static void _wireSpeechHandlers() {
    if (_speechHandlersWired) return;
    _speechHandlersWired = true;
    _tts.setCompletionHandler(() => _onSpeechComplete?.call());
    _tts.setCancelHandler(() => _onSpeechComplete?.call());
    _tts.setErrorHandler((_) => _onSpeechComplete?.call());
  }

  static String _languageFor(String langCode) {
    switch (langCode) {
      case 'ur':
      case 'ur_roman':
        return 'ur-PK';
      case 'sd':
        // No Sindhi TTS voice on most devices; Urdu is the closest.
        return 'ur-PK';
      case 'pa':
        return 'pa-PK';
      case 'ps':
        return 'ps-AF';
      default:
        return 'en-US';
    }
  }

  static const Map<String, double> _speechRates = {
    'en': 0.6,
    'ur': 0.7,
    'ur_roman': 0.7,
    'ps': 0.7,
    'pa': 0.7,
    'sd': 0.7,
  };

  static double _rateForVoice(String langCode) {
    return _speechRates[langCode] ?? 0.7;
  }

  static Future<bool> _speak(String text, String langCode) async {
    try {
      final nativeVoice = _languageFor(langCode);
      var voice = nativeVoice;
      var native = true;
      if (!await _isVoiceAvailable(nativeVoice)) {
        native = false;
        voice = await _fallbackVoice(langCode);
      }
      await _tts.stop();
      await _tts.setLanguage(voice);
      await _tts.setSpeechRate(_rateForVoice(langCode));
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.speak(text);
      return native;
    } catch (_) {
      return false;
    }
  }

  static Future<String> _fallbackVoice(String langCode) async {
    if ((langCode == 'pa' || langCode == 'ps') &&
        await _isVoiceAvailable('ur-PK')) {
      return 'ur-PK';
    }
    return 'en-US';
  }

  static Future<bool> speakText(String text, String langCode) {
    return _speak(text, langCode);
  }

  static Future<bool> _speakDisease(int classIndex, String langCode) async {
    try {
      await _tts.stop();
      var voice = DiseaseRepository.speechVoice(langCode);
      var text = DiseaseRepository.speechText(classIndex, langCode);
      var native = true;
      if (!await _isVoiceAvailable(voice)) {
        native = false;
        if (voice == 'ur-PK') {
          voice = 'en-US';
          text = DiseaseRepository.speechText(classIndex, 'en');
        }
      }
      await _tts.setLanguage(voice);
      final effectiveLang = voice == 'en-US' ? 'en' : langCode;
      await _tts.setSpeechRate(_rateForVoice(effectiveLang));
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.speak(text);
      return native;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _isVoiceAvailable(String voice) async {
    try {
      final result = await _tts.isLanguageAvailable(voice);
      return result == true || result == 1;
    } catch (_) {
      return true;
    }
  }

  static Future<bool> speakDisease({required int classIndex, required String langCode}) {
    return _speakDisease(classIndex, langCode);
  }

  static void stopSpeech() {
    try {
      unawaited(_tts.stop().catchError((_) {}));
    } catch (_) {}
  }
}
