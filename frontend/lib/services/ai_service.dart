// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../core/constants/api_constants.dart';
import '../models/prediction_result.dart';

class AIService {
  /// Uploads a tomato leaf image (file or bytes) to the FastAPI backend model
  /// and returns the parsed PredictionResult.
  Future<PredictionResult> predictDisease({
    File? imageFile,
    Uint8List? imageBytes,
    String filename = 'leaf_image.jpg',
    String langCode = 'en',
  }) async {
    try {
      final uri = Uri.parse(ApiConstants.predictEndpoint).replace(
        queryParameters: {'lang': langCode},
      );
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

      final streamedResponse = await request.send().timeout(
            ApiConstants.receiveTimeout,
          );

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonMap = json.decode(response.body);
        return PredictionResult.fromJson(jsonMap, langCode);
      } else {
        final errorMsg = _extractErrorMessage(response.body);
        throw Exception(errorMsg ?? 'Server responded with status ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Unable to connect to AI server. Please verify backend server is running and device network is active.');
    } on http.ClientException catch (e) {
      throw Exception('Network error during analysis: ${e.message}');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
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
