import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/diagnosis_record.dart';
import 'cloud_history_service.dart';

class StorageService {
  final CloudHistoryService _cloud = CloudHistoryService();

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

  Future<void> saveDiagnosisRecord(DiagnosisRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await _readLocalRecords();
    records.insert(0, record);

    final jsonList = records.map((r) => r.toJson()).toList();
    await prefs.setString(AppConstants.keyDiagnosisHistory, json.encode(jsonList));

    final uid = await _cloud.currentUserId();
    if (uid != null) {
      await _cloud.saveRecord(uid, record);
    }
  }

  Future<void> deleteDiagnosisRecord(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await _readLocalRecords();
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
    final uid = await _cloud.currentUserId();
    if (uid != null) {
      await _cloud.deleteRecord(uid, id);
    }
  }

  Future<List<DiagnosisRecord>> getDiagnosisRecords() async {
    final local = await _readLocalRecords();
    final uid = await _cloud.currentUserId();
    if (uid == null) return local;
    final cloud = await _cloud.getRecords(uid);
    if (cloud == null) return local;
    final cloudIds = cloud.map((r) => r.id).toSet();
    final missing = local.where((r) => !cloudIds.contains(r.id)).toList();
    if (missing.isNotEmpty) {
      await _cloud.saveRecords(uid, missing);
    }
    final merged = [...cloud, ...missing];
    merged.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return merged;
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyDiagnosisHistory);
    final uid = await _cloud.currentUserId();
    if (uid != null) {
      await _cloud.clearAll(uid);
    }
  }

  Future<List<DiagnosisRecord>> _readLocalRecords() async {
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
}
