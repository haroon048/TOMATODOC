import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:js_interop';

import '../core/data/disease_repository.dart';

@JS('speechSynthesis')
external JSObject? get _speechSynthesis;

@JS('SpeechSynthesisUtterance')
extension type JSSpeechSynthesisUtterance._(JSObject _) implements JSObject {
  external factory JSSpeechSynthesisUtterance([String? text]);
  external set rate(num value);
  external set pitch(num value);
  external set lang(String value);
}

extension _SynthMethodsExt on JSObject {
  external void speak(JSSpeechSynthesisUtterance utterance);
  external void cancel();
}

class VoiceAssistantService {
  static String _languageFor(String langCode) {
    switch (langCode) {
      case 'ur':
      case 'ur_roman':
        return 'ur-PK';
      case 'sd':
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
    return voice.startsWith('en') ? 0.6 : 0.7;
  }

  static void speakText(String text, String langCode) {
    if (!kIsWeb) return;

    try {
      final synth = _speechSynthesis;
      if (synth == null) return;

      synth.cancel();
      final utterance = JSSpeechSynthesisUtterance(text);
      final lang = _languageFor(langCode);
      utterance.rate = _rateForVoice(lang);
      utterance.pitch = 1.0;
      utterance.lang = lang;

      synth.speak(utterance);
    } catch (_) {}
  }

  static void speakDisease({required int classIndex, required String langCode}) {
    if (!kIsWeb) return;

    try {
      final synth = _speechSynthesis;
      if (synth == null) return;

      synth.cancel();
      final voice = DiseaseRepository.speechVoice(langCode);
      final utterance = JSSpeechSynthesisUtterance(
        DiseaseRepository.speechText(classIndex, langCode),
      );
      utterance.rate = _rateForVoice(voice);
      utterance.pitch = 1.0;
      utterance.lang = voice;
      synth.speak(utterance);
    } catch (_) {}
  }

  static void stopSpeech() {
    if (!kIsWeb) return;
    try {
      _speechSynthesis?.cancel();
    } catch (_) {}
  }
}
