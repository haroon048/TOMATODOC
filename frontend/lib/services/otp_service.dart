import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../core/network/direct_http_client.dart';

class OtpException implements Exception {
  final String code;
  final String message;

  const OtpException(this.code, this.message);

  @override
  String toString() => message;
}

String otpErrorLocalizationKey(String? code) {
  switch (code) {
    case 'invalid_code':
      return 'otp_err_invalid';
    case 'code_expired':
      return 'otp_err_expired';
    case 'too_many_attempts':
      return 'otp_err_too_many';
    case 'rate_limited':
      return 'otp_err_rate_limited';
    case 'email_not_configured':
      return 'otp_err_not_configured';
    case 'invalid_email':
      return 'otp_err_invalid_email';
    case 'network':
      return 'otp_err_network';
    default:
      return 'otp_err_general';
  }
}

class OtpService {
  final http.Client? _injectedClient;

  OtpService({http.Client? client}) : _injectedClient = client;

  http.Client _client() {
    return _injectedClient ??
        DirectHttpClient.create(
          connectionTimeout: ApiConstants.connectTimeout,
        );
  }

  Map<String, dynamic> _decode(String body) {
    try {
      final parsed = jsonDecode(body);
      if (parsed is Map<String, dynamic>) return parsed;
    } catch (_) {}
    return {};
  }

  OtpException _fromBody(Map<String, dynamic> body) {
    final code = body['error'] as String?;
    final message = body['message'] as String?;
    return OtpException(
      code ?? 'general',
      message ?? 'Something went wrong. Please try again.',
    );
  }

  Never _networkError() {
    throw const OtpException(
      'network',
      'No internet connection. Please check and try again.',
    );
  }

  Future<int> sendCode(String email) async {
    final client = _client();
    try {
      final response = await client
          .post(
            Uri.parse(ApiConstants.sendCodeEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 90));
      final body = _decode(response.body);
      if (response.statusCode == 200 && body['success'] == true) {
        return (body['resend_after_seconds'] as num?)?.toInt() ?? 60;
      }
      throw _fromBody(body);
    } on OtpException {
      rethrow;
    } on TimeoutException {
      _networkError();
    } on SocketException {
      _networkError();
    } on http.ClientException {
      _networkError();
    } finally {
      if (_injectedClient == null) client.close();
    }
  }

  Future<void> verifyCode(String email, String code) async {
    final client = _client();
    try {
      final response = await client
          .post(
            Uri.parse(ApiConstants.verifyCodeEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'code': code}),
          )
          .timeout(const Duration(seconds: 30));
      final body = _decode(response.body);
      if (response.statusCode == 200 && body['verified'] == true) {
        return;
      }
      throw _fromBody(body);
    } on OtpException {
      rethrow;
    } on TimeoutException {
      _networkError();
    } on SocketException {
      _networkError();
    } on http.ClientException {
      _networkError();
    } finally {
      if (_injectedClient == null) client.close();
    }
  }
}
