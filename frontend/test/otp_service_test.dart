import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/otp_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('OtpService', () {
    MockClient successClient() {
      return MockClient((request) async {
        if (request.url.path.endsWith('/auth/send-code')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Verification code sent.',
              'resend_after_seconds': 45,
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({'success': true, 'verified': true}),
          200,
        );
      });
    }

    test('sendCode returns resend seconds on success', () async {
      final service = OtpService(client: successClient());
      expect(await service.sendCode('user@example.com'), 45);
    });

    test('sendCode maps backend error codes', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': 'rate_limited',
            'message': 'Please wait a moment.',
            'resend_after_seconds': 30,
          }),
          429,
        );
      });
      final service = OtpService(client: client);
      try {
        await service.sendCode('user@example.com');
        fail('expected OtpException');
      } on OtpException catch (e) {
        expect(e.code, 'rate_limited');
        expect(e.message, 'Please wait a moment.');
      }
    });

    test('sendCode maps network failure to network code', () async {
      final client = MockClient((request) async {
        throw const SocketException('no route');
      });
      final service = OtpService(client: client);
      try {
        await service.sendCode('user@example.com');
        fail('expected OtpException');
      } on OtpException catch (e) {
        expect(e.code, 'network');
      }
    });

    test('sendCode maps a non-JSON error to general', () async {
      final client = MockClient((request) async {
        return http.Response('Service Unavailable', 503);
      });
      final service = OtpService(client: client);
      try {
        await service.sendCode('user@example.com');
        fail('expected OtpException');
      } on OtpException catch (e) {
        expect(e.code, 'general');
      }
    });

    test('verifyCode completes on verified response', () async {
      final service = OtpService(client: successClient());
      await service.verifyCode('user@example.com', '123456');
    });

    test('verifyCode maps wrong-code errors', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': 'invalid_code',
            'message': 'Wrong code. Please try again.',
            'attempts_remaining': 3,
          }),
          400,
        );
      });
      final service = OtpService(client: client);
      try {
        await service.verifyCode('user@example.com', '000000');
        fail('expected OtpException');
      } on OtpException catch (e) {
        expect(e.code, 'invalid_code');
      }
    });

    test('verifyCode maps expired-code errors', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': 'code_expired',
            'message': 'This code has expired.',
          }),
          400,
        );
      });
      final service = OtpService(client: client);
      try {
        await service.verifyCode('user@example.com', '123456');
        fail('expected OtpException');
      } on OtpException catch (e) {
        expect(e.code, 'code_expired');
      }
    });
  });

  group('otpErrorLocalizationKey', () {
    test('maps every known code', () {
      expect(otpErrorLocalizationKey('invalid_code'), 'otp_err_invalid');
      expect(otpErrorLocalizationKey('code_expired'), 'otp_err_expired');
      expect(
        otpErrorLocalizationKey('too_many_attempts'),
        'otp_err_too_many',
      );
      expect(otpErrorLocalizationKey('rate_limited'), 'otp_err_rate_limited');
      expect(
        otpErrorLocalizationKey('email_not_configured'),
        'otp_err_not_configured',
      );
      expect(
        otpErrorLocalizationKey('invalid_email'),
        'otp_err_invalid_email',
      );
      expect(otpErrorLocalizationKey('network'), 'otp_err_network');
    });

    test('falls back to general for unknown codes', () {
      expect(otpErrorLocalizationKey('weird'), 'otp_err_general');
      expect(otpErrorLocalizationKey(null), 'otp_err_general');
    });
  });
}
