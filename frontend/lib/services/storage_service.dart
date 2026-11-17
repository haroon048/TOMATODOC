import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/diagnosis_record.dart';

class StorageService {
  /// Copy a diagnosis photo into the app's own documents folder so it
  /// survives after the camera/gallery temp file is deleted.
  /// Returns the persisted path ('' on Web or when there is no image).
  Future<String> persistHistoryPhoto({
    File? imageFile,
    Uint8List? imageBytes,
    required String id,
  }) async {
    if (kIsWeb) return '';
    try {
      final dir = await getApplicationDocumentsDirectory();
      final historyDir = Directory('${dir.path}/history');
      if (!await historyDir.exists()) {
        await historyDir.create(recursive: true);
      }
      final target = File('${historyDir.path}/$id.jpg');
      if (imageFile != null && await imageFile.exists()) {
        await imageFile.copy(target.path);
        return target.path;
      }
      if (imageBytes != null && imageBytes.isNotEmpty) {
        await target.writeAsBytes(imageBytes);
        return target.path;
      }
    } catch (_) {}
    return imageFile?.path ?? '';
  }

  /// Save a diagnosis record to history
  Future<void> saveDiagnosisRecord(DiagnosisRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await getDiagnosisRecords();
    records.insert(0, record); // prepend newest first

    final jsonList = records.map((r) => r.toJson()).toList();
    await prefs.setString(AppConstants.keyDiagnosisHistory, json.encode(jsonList));
  }

  /// Delete one diagnosis record (and its persisted photo, if any)
  Future<void> deleteDiagnosisRecord(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await getDiagnosisRecords();
    final removed = records.where((r) => r.id == id).toList();
    records.removeWhere((r) => r.id == id);
    final jsonList = records.map((r) => r.toJson()).toList();
    await prefs.setString(AppConstants.keyDiagnosisHistory, json.encode(jsonList));
    for (final record in removed) {
      try {
        final file = File(record.imagePath);
        final dir = await getApplicationDocumentsDirectory();
        if (record.imagePath.startsWith(dir.path) && await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
  }

  /// Retrieve all saved diagnosis records
  Future<List<DiagnosisRecord>> getDiagnosisRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConstants.keyDiagnosisHistory);
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final List<dynamic> decoded = json.decode(jsonStr);
      return decoded.map((item) => DiagnosisRecord.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Clear all diagnosis records
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyDiagnosisHistory);
  }
}
