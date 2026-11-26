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

  static double _rateForVoice(String voice) {
    return voice.startsWith('en') ? 0.6 : 0.8;
  }

  static Future<void> _speak(String text, String langCode) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(_languageFor(langCode));
      await _tts.setSpeechRate(_rateForVoice(_languageFor(langCode)));
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.speak(text);
    } catch (_) {}
  }

  static void speakText(String text, String langCode) {
    unawaited(_speak(text, langCode));
  }

  static Future<void> _speakDisease(int classIndex, String langCode) async {
    try {
      await _tts.stop();
      var voice = DiseaseRepository.speechVoice(langCode);
      var text = DiseaseRepository.speechText(classIndex, langCode);
      if (voice == 'ur-PK' && !await _isVoiceAvailable(voice)) {
        voice = 'en-US';
        text = DiseaseRepository.speechText(classIndex, 'en');
      }
      await _tts.setLanguage(voice);
      await _tts.setSpeechRate(_rateForVoice(voice));
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.speak(text);
    } catch (_) {}
  }

  static Future<bool> _isVoiceAvailable(String voice) async {
    try {
      final result = await _tts.isLanguageAvailable(voice);
      return result == true || result == 1;
    } catch (_) {
      return true;
    }
  }

  static void speakDisease({required int classIndex, required String langCode}) {
    unawaited(_speakDisease(classIndex, langCode));
  }

  static void stopSpeech() {
    unawaited(_tts.stop());
  }
}
