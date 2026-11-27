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
  external set voice(JSSpeechSynthesisVoice value);
  external set onend(JSFunction? value);
  external set onerror(JSFunction? value);
}

extension type JSSpeechSynthesisVoice._(JSObject _) implements JSObject {
  external String get lang;
  external String get name;
}

extension _SynthMethodsExt on JSObject {
  external void speak(JSSpeechSynthesisUtterance utterance);
  external void cancel();
  external JSArray<JSObject> getVoices();
}

class VoiceAssistantService {
  static void Function()? _onSpeechComplete;

  static set onSpeechComplete(void Function()? handler) {
    _onSpeechComplete = handler;
  }

  static void _wireUtteranceHandlers(JSSpeechSynthesisUtterance utterance) {
    if (_onSpeechComplete == null) return;
    final onDone = (() => _onSpeechComplete?.call()).toJS;
    utterance.onend = onDone;
    utterance.onerror = onDone;
  }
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

  static List<JSSpeechSynthesisVoice> _availableVoices() {
    try {
      final synth = _speechSynthesis;
      if (synth == null) return [];
      final raw = synth.getVoices();
      final voices = <JSSpeechSynthesisVoice>[];
      for (var i = 0; i < raw.length; i++) {
        voices.add(JSSpeechSynthesisVoice._(raw[i]));
      }
      return voices;
    } catch (_) {
      return [];
    }
  }

  static JSSpeechSynthesisVoice? _voiceStartingWith(
    List<JSSpeechSynthesisVoice> voices,
    String prefix,
  ) {
    for (final voice in voices) {
      if (voice.lang.toLowerCase().startsWith(prefix)) return voice;
    }
    return null;
  }

  static JSSpeechSynthesisVoice? _pickVoice(
    List<JSSpeechSynthesisVoice> voices,
    String lang,
  ) {
    final prefix = lang.split('-').first.toLowerCase();
    return _voiceStartingWith(voices, prefix) ??
        _voiceStartingWith(voices, 'ur') ??
        _voiceStartingWith(voices, 'en');
  }

  static Future<bool> speakText(String text, String langCode) async {
    if (!kIsWeb) return false;

    try {
      final synth = _speechSynthesis;
      if (synth == null) return false;

      synth.cancel();
      final utterance = JSSpeechSynthesisUtterance(text);
      final lang = _languageFor(langCode);
      final voices = _availableVoices();
      var native = true;
      if (voices.isNotEmpty) {
        final prefix = lang.split('-').first.toLowerCase();
        var voice = _voiceStartingWith(voices, prefix);
        if (voice == null) {
          native = false;
          voice = _pickVoice(voices, lang);
        }
        if (voice != null) utterance.voice = voice;
      }
      utterance.rate = _rateForVoice(langCode);
      utterance.pitch = 1.0;
      utterance.lang = lang;
      _wireUtteranceHandlers(utterance);

      synth.speak(utterance);
      return native;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> speakDisease({
    required int classIndex,
    required String langCode,
  }) async {
    if (!kIsWeb) return false;

    try {
      final synth = _speechSynthesis;
      if (synth == null) return false;

      synth.cancel();
      final voice = DiseaseRepository.speechVoice(langCode);
      final utterance = JSSpeechSynthesisUtterance(
        DiseaseRepository.speechText(classIndex, langCode),
      );
      final voices = _availableVoices();
      var native = true;
      if (voices.isNotEmpty) {
        final prefix = voice.split('-').first.toLowerCase();
        final picked =
            _voiceStartingWith(voices, prefix) ?? _pickVoice(voices, voice);
        if (picked == null || !picked.lang.toLowerCase().startsWith(prefix)) {
          native = false;
        }
        if (picked != null) utterance.voice = picked;
      }
      utterance.rate = _rateForVoice(langCode);
      utterance.pitch = 1.0;
      utterance.lang = voice;
      _wireUtteranceHandlers(utterance);
      synth.speak(utterance);
      return native;
    } catch (_) {
      return false;
    }
  }

  static void stopSpeech() {
    if (!kIsWeb) return;
    try {
      _speechSynthesis?.cancel();
    } catch (_) {}
  }
}
