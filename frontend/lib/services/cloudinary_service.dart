import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String cloudName = 'jevhaphy';
  static const String uploadPreset = 'luxora_upload';
  static const String folder = 'tomatodoc';
  static const Duration uploadTimeout = Duration(seconds: 60);

  static Uri get uploadUri =>
      Uri.https('api.cloudinary.com', '/v1_1/$cloudName/image/upload');

  Future<String?> uploadImage(XFile file) async {
    try {
      final request = http.MultipartRequest('POST', uploadUri)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = folder
        ..files.add(await http.MultipartFile.fromPath('file', file.path));
      final streamed = await request.send().timeout(uploadTimeout);
      final body = await streamed.stream
          .bytesToString()
          .timeout(uploadTimeout);
      if (streamed.statusCode != 200) {
        return null;
      }
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final url = decoded['secure_url'];
      if (url is String && url.isNotEmpty) {
        return url;
      }
      return null;
    } on TimeoutException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
