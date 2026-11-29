import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/assistant/models/chat_message.dart';
import 'package:frontend/features/assistant/providers/assistant_provider.dart';
import 'package:frontend/features/assistant/services/tts_settings_service.dart';
import 'package:frontend/features/assistant/widgets/voice_data_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeTtsSettingsService extends TtsSettingsService {
  final bool willOpen;

  FakeTtsSettingsService(this.willOpen);

  @override
  Future<bool> openTtsSettings() async => willOpen;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TtsSettingsService', () {
    const channel = MethodChannel('tomatodoc/tts_settings');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('returns true when the native side opens settings', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'openTtsSettings');
        return true;
      });
      expect(
        await TtsSettingsService(channel: channel).openTtsSettings(),
        isTrue,
      );
    });

    test('returns false when the native side reports an error', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'UNAVAILABLE');
      });
      expect(
        await TtsSettingsService(channel: channel).openTtsSettings(),
        isFalse,
      );
    });

    test('returns false when no native handler is registered', () async {
      expect(
        await TtsSettingsService(channel: channel).openTtsSettings(),
        isFalse,
      );
    });
  });

  group('AssistantProvider English voice fallback', () {
    test('continueWithEnglishVoice sets the fallback and clears notices',
        () async {
      SharedPreferences.setMockInitialValues({});
      final provider = AssistantProvider(
        ttsSettings: FakeTtsSettingsService(true),
      );
      await provider.speakMessage(
        const ChatMessage(isUser: false, text: 'Early blight ka ilaaj.'),
        langCode: 'ur',
      );
      expect(provider.voiceNotice, isTrue);
      await provider.continueWithEnglishVoice(speakLastReply: true);
      expect(provider.englishVoiceFallback, isTrue);
      expect(provider.voiceNotice, isFalse);
      expect(provider.micIssue, isNull);
      provider.dispose();
    });

    test('openVoiceSettings falls back to app settings when TTS fails',
        () async {
      SharedPreferences.setMockInitialValues({});
      final provider = AssistantProvider(
        ttsSettings: FakeTtsSettingsService(false),
      );
      await provider.openVoiceSettings();
      expect(provider.englishVoiceFallback, isFalse);
      provider.dispose();
    });
  });

  group('VoiceDataDialog', () {
    Future<void> pumpDialog(
      WidgetTester tester, {
      required VoidCallback onOpenSettings,
      required VoidCallback onContinueInEnglish,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => VoiceDataDialog(
                    onOpenSettings: onOpenSettings,
                    onContinueInEnglish: onContinueInEnglish,
                  ),
                ),
                child: const Text('show'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('show'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the title, body and both actions', (tester) async {
      await pumpDialog(
        tester,
        onOpenSettings: () {},
        onContinueInEnglish: () {},
      );
      expect(find.text('Voice not installed'), findsOneWidget);
      expect(find.textContaining('not installed on this phone'), findsOneWidget);
      expect(find.text('Open Settings'), findsOneWidget);
      expect(find.text('Continue in English'), findsOneWidget);
    });

    testWidgets('Continue in English dismisses and calls back',
        (tester) async {
      var continued = false;
      await pumpDialog(
        tester,
        onOpenSettings: () {},
        onContinueInEnglish: () => continued = true,
      );
      await tester.tap(find.text('Continue in English'));
      await tester.pumpAndSettle();
      expect(continued, isTrue);
      expect(find.text('Voice not installed'), findsNothing);
    });

    testWidgets('Open Settings dismisses and calls back', (tester) async {
      var opened = false;
      await pumpDialog(
        tester,
        onOpenSettings: () => opened = true,
        onContinueInEnglish: () {},
      );
      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();
      expect(opened, isTrue);
      expect(find.text('Voice not installed'), findsNothing);
    });
  });
}
