import 'package:flutter/services.dart';

class TtsSettingsService {
  final MethodChannel _channel;

  TtsSettingsService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('tomatodoc/tts_settings');

  Future<bool> openTtsSettings() async {
    try {
      final opened = await _channel.invokeMethod<bool>('openTtsSettings');
      return opened == true;
    } catch (_) {
      return false;
    }
  }
}
