// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../core/constants/api_constants.dart';
import '../core/network/direct_http_client.dart';
import '../models/prediction_result.dart';

class AIService {
  final http.Client? _injectedClient;
  final Duration _receiveTimeout;
  final Duration _firstCallTimeout;
  http.Client? _activeClient;
  bool _isFirstCall = true;

  AIService({
    http.Client? client,
    Duration? receiveTimeout,
    Duration? firstCallTimeout,
  })  : _injectedClient = client,
        _receiveTimeout = receiveTimeout ?? ApiConstants.receiveTimeout,
        _firstCallTimeout = firstCallTimeout ?? ApiConstants.firstCallTimeout;

  void cancelCurrentRequest() {
    _activeClient?.close();
  }

  /// Uploads a tomato leaf image (file or bytes) to the FastAPI backend model
  /// and returns the parsed PredictionResult.
  Future<PredictionResult> predictDisease({
    File? imageFile,
    Uint8List? imageBytes,
    String filename = 'leaf_image.jpg',
    String langCode = 'en',
  }) async {
    // DIRECT client: bypasses any system proxy/VPN on the phone, which can
    // never reach the phone's own loopback (127.0.0.1 via adb reverse).
    final client = _injectedClient ??
        DirectHttpClient.create(
          connectionTimeout: ApiConstants.connectTimeout,
        );
    _activeClient = client;
    final isFirstCall = _isFirstCall;
    _isFirstCall = false;
    final timeout = isFirstCall ? _firstCallTimeout : _receiveTimeout;
    try {
      final uri = Uri.parse(ApiConstants.predictEndpoint).replace(
        queryParameters: {'lang': langCode},
      );
      debugPrint('[AIService] POST $uri');
      final request = http.MultipartRequest('POST', uri);

      final lowerName = filename.toLowerCase();
      String subType = 'jpeg';
      if (lowerName.endsWith('.png')) {
        subType = 'png';
      } else if (lowerName.endsWith('.webp')) {
        subType = 'webp';
      }

      final mediaType = MediaType('image', subType);

      if (imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            imageBytes,
            filename: filename,
            contentType: mediaType,
          ),
        );
      } else if (imageFile != null) {
        if (kIsWeb) {
          final bytes = await imageFile.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: filename,
              contentType: mediaType,
            ),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath(
              'file',
              imageFile.path,
              contentType: mediaType,
            ),
          );
        }
      } else {
        throw Exception('No image provided for analysis.');
      }

      final response = await (() async {
        final streamedResponse = await client.send(request);
        return http.Response.fromStream(streamedResponse);
      })()
          .timeout(timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonMap = json.decode(response.body);
        return PredictionResult.fromJson(jsonMap, langCode);
      } else {
        final errorMsg = _extractErrorMessage(response.body);
        throw Exception(errorMsg ?? 'Server responded with status ${response.statusCode}');
      }
    } on SocketException catch (e) {
      debugPrint('[AIService] SocketException: $e (osError: ${e.osError})');
      throw Exception('Unable to connect to AI server. Please verify backend server is running and device network is active.');
    } on http.ClientException catch (e) {
      debugPrint('[AIService] ClientException: ${e.message}');
      throw Exception('Network error during analysis: ${e.message}');
    } on TimeoutException {
      debugPrint('[AIService] Timeout after $timeout (first call: $isFirstCall)');
      throw Exception(ApiConstants.serverWakingUpMessage);
    } catch (e) {
      debugPrint('[AIService] Error: $e');
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (identical(_activeClient, client)) _activeClient = null;
      client.close();
    }
  }

  String? _extractErrorMessage(String responseBody) {
    try {
      final jsonMap = json.decode(responseBody);
      if (jsonMap is Map && jsonMap.containsKey('detail')) {
        return jsonMap['detail'].toString();
      }
    } catch (_) {}
    return null;
  }
}
