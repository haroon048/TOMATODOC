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
  static void speakText(String text, String langCode) {
    if (!kIsWeb) return;

    try {
      final synth = _speechSynthesis;
      if (synth == null) return;

      synth.cancel();
      final utterance = JSSpeechSynthesisUtterance(text);
      utterance.rate = 0.55;
      utterance.pitch = 1.0;

      switch (langCode) {
        case 'ur':
        case 'ur_roman':
          utterance.lang = 'ur-PK';
          break;
        case 'sd':
          utterance.lang = 'ur-PK';
          break;
        case 'pa':
          utterance.lang = 'pa-PK';
          break;
        case 'ps':
          utterance.lang = 'ps-AF';
          break;
        default:
          utterance.lang = 'en-US';
          break;
      }

      synth.speak(utterance);
    } catch (_) {}
  }

  static void speakDisease({required int classIndex, required String langCode}) {
    if (!kIsWeb) return;

    try {
      final synth = _speechSynthesis;
      if (synth == null) return;

      synth.cancel();
      final utterance = JSSpeechSynthesisUtterance(
        DiseaseRepository.speechText(classIndex, langCode),
      );
      utterance.rate = 0.55;
      utterance.pitch = 1.0;
      utterance.lang = DiseaseRepository.speechVoice(langCode);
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
