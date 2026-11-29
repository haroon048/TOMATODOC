import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/assistant/providers/assistant_provider.dart';

void main() {
  group('listenLocaleCandidates', () {
    test('maps every app language to the right STT locale', () {
      expect(AssistantProvider.listenLocaleCandidates('en'), ['en-US']);
      expect(AssistantProvider.listenLocaleCandidates('ur'), ['ur-PK']);
      expect(AssistantProvider.listenLocaleCandidates('ur_roman'), ['ur-PK']);
      expect(AssistantProvider.listenLocaleCandidates('pa'), ['pa-PK']);
      expect(AssistantProvider.listenLocaleCandidates('ps'), [
        'ps-AF',
        'ps-PK',
      ]);
      expect(AssistantProvider.listenLocaleCandidates('sd'), ['sd-PK']);
    });

    test('unknown language falls back to ur-PK', () {
      expect(AssistantProvider.listenLocaleCandidates('xx'), ['ur-PK']);
    });
  });

  group('resolveListenLocale', () {
    test('uses the exact locale when the device offers it', () {
      expect(
        AssistantProvider.resolveListenLocale('ur', ['en-US', 'ur-PK']),
        'ur-PK',
      );
      expect(
        AssistantProvider.resolveListenLocale('ps', ['en-US', 'ps-PK']),
        'ps-PK',
      );
      expect(
        AssistantProvider.resolveListenLocale('en', ['ur-PK', 'en-US']),
        'en-US',
      );
    });

    test(
      'uses a same-language region variant when the exact one is missing',
      () {
        expect(
          AssistantProvider.resolveListenLocale('ur', ['ur-IN', 'en-US']),
          'ur-IN',
        );
        expect(
          AssistantProvider.resolveListenLocale('sd', ['sd-IN', 'en-US']),
          'sd-IN',
        );
      },
    );

    test('falls back to ur-PK before en-US when the language is missing', () {
      expect(
        AssistantProvider.resolveListenLocale('ps', ['ur-PK', 'en-US']),
        'ur-PK',
      );
      expect(
        AssistantProvider.resolveListenLocale('pa', ['ur-PK', 'en-US']),
        'ur-PK',
      );
    });

    test(
      'falls back to en-US when neither the language nor ur-PK is offered',
      () {
        expect(
          AssistantProvider.resolveListenLocale('pa', ['en-US', 'de-DE']),
          'en-US',
        );
      },
    );

    test('uses the first offered locale only as a last resort', () {
      expect(
        AssistantProvider.resolveListenLocale('sd', ['de-DE', 'fr-FR']),
        'de-DE',
      );
    });

    test('returns the desired locale when the device offers nothing', () {
      expect(AssistantProvider.resolveListenLocale('ur', []), 'ur-PK');
      expect(AssistantProvider.resolveListenLocale('ps', []), 'ps-AF');
    });
  });
}
