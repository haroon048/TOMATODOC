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

  bool _lastSyncFailed = false;

  bool get lastSyncFailed => _lastSyncFailed;

  static String historyKeyForUser(String? uid) {
    if (uid == null) {
      return '${AppConstants.keyDiagnosisHistory}_guest';
    }
    return '${AppConstants.keyDiagnosisHistory}_$uid';
  }

  static String deletedIdsKeyForUser(String? uid) {
    if (uid == null) {
      return '${AppConstants.keyDiagnosisHistory}_deleted_guest';
    }
    return '${AppConstants.keyDiagnosisHistory}_deleted_$uid';
  }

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

  Future<String?> _currentUid() => _cloud.currentUserId();

  Future<SharedPreferences> _prefsWithLegacyRemoved() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyDiagnosisHistory);
    return prefs;
  }

  Future<List<DiagnosisRecord>> _readLocalRecords(
    SharedPreferences prefs,
    String? uid,
  ) async {
    final jsonStr = prefs.getString(historyKeyForUser(uid));
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> decoded = json.decode(jsonStr);
      return decoded.map((item) => DiagnosisRecord.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeLocalRecords(
    SharedPreferences prefs,
    String? uid,
    List<DiagnosisRecord> records,
  ) async {
    final jsonList = records.map((r) => r.toJson()).toList();
    await prefs.setString(historyKeyForUser(uid), json.encode(jsonList));
  }

  Future<Set<String>> _readDeletedIds(
    SharedPreferences prefs,
    String? uid,
  ) async {
    final jsonStr = prefs.getString(deletedIdsKeyForUser(uid));
    if (jsonStr == null || jsonStr.isEmpty) return <String>{};
    try {
      final List<dynamic> decoded = json.decode(jsonStr);
      return decoded.whereType<String>().toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> _writeDeletedIds(
    SharedPreferences prefs,
    String? uid,
    Set<String> ids,
  ) async {
    await prefs.setString(
      deletedIdsKeyForUser(uid),
      json.encode(ids.toList()),
    );
  }

  Future<void> _deleteLocalPhoto(DiagnosisRecord record) async {
    if (kIsWeb) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(record.imagePath);
      if (record.imagePath.startsWith(dir.path) && await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Future<void> saveDiagnosisRecord(DiagnosisRecord record) async {
    final prefs = await _prefsWithLegacyRemoved();
    final uid = await _currentUid();
    final records = await _readLocalRecords(prefs, uid);
    records.removeWhere((r) => r.id == record.id);
    records.insert(0, record);
    await _writeLocalRecords(prefs, uid, records);
    final deleted = await _readDeletedIds(prefs, uid);
    if (deleted.remove(record.id)) {
      await _writeDeletedIds(prefs, uid, deleted);
    }
    if (uid != null) {
      final ok = await _cloud.saveRecord(uid, record);
      _lastSyncFailed = !ok;
    } else {
      _lastSyncFailed = false;
    }
  }

  Future<void> deleteDiagnosisRecord(String id) async {
    final prefs = await _prefsWithLegacyRemoved();
    final uid = await _currentUid();
    final records = await _readLocalRecords(prefs, uid);
    final removed = records.where((r) => r.id == id).toList();
    records.removeWhere((r) => r.id == id);
    await _writeLocalRecords(prefs, uid, records);
    for (final record in removed) {
      await _deleteLocalPhoto(record);
    }
    final deleted = await _readDeletedIds(prefs, uid);
    deleted.add(id);
    await _writeDeletedIds(prefs, uid, deleted);
    if (uid != null) {
      final ok = await _cloud.deleteRecord(uid, id);
      if (!ok) {
        final uploaded = await _cloud.addDeletedIds(uid, deleted);
        _lastSyncFailed = !uploaded;
      } else {
        _lastSyncFailed = false;
      }
    } else {
      _lastSyncFailed = false;
    }
  }

  Future<List<DiagnosisRecord>> getDiagnosisRecords() async {
    return getDiagnosisRecordsForUser(await _currentUid());
  }

  Future<List<DiagnosisRecord>> getDiagnosisRecordsForUser(String? uid) async {
    final prefs = await _prefsWithLegacyRemoved();
    final local = await _readLocalRecords(prefs, uid);
    final localDeleted = await _readDeletedIds(prefs, uid);
    final purgedLocal = local.where((r) => localDeleted.contains(r.id)).toList();
    for (final record in purgedLocal) {
      await _deleteLocalPhoto(record);
    }
    final keptLocal = local.where((r) => !localDeleted.contains(r.id)).toList();
    if (uid == null) {
      _lastSyncFailed = false;
      if (purgedLocal.isNotEmpty) {
        await _writeLocalRecords(prefs, uid, keptLocal);
      }
      return keptLocal;
    }
    final cloud = await _cloud.getRecords(uid);
    if (cloud == null) {
      _lastSyncFailed = true;
      if (purgedLocal.isNotEmpty) {
        await _writeLocalRecords(prefs, uid, keptLocal);
      }
      return keptLocal;
    }
    final cloudDeleted = await _cloud.getDeletedIds(uid);
    final deleted = <String>{...localDeleted, ...cloudDeleted};
    if (localDeleted.length != deleted.length) {
      await _writeDeletedIds(prefs, uid, deleted);
    }
    if (localDeleted.isNotEmpty) {
      await _cloud.addDeletedIds(uid, localDeleted);
    }
    final keptCloud = cloud.where((r) => !deleted.contains(r.id)).toList();
    final cloudIds = keptCloud.map((r) => r.id).toSet();
    final missing = keptLocal.where((r) => !cloudIds.contains(r.id)).toList();
    bool uploadOk = true;
    if (missing.isNotEmpty) {
      uploadOk = await _cloud.saveRecords(uid, missing);
    }
    _lastSyncFailed = !uploadOk;
    final merged = [...keptCloud, ...missing];
    merged.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _writeLocalRecords(prefs, uid, merged);
    return merged;
  }

  Future<void> clearHistory() async {
    final prefs = await _prefsWithLegacyRemoved();
    final uid = await _currentUid();
    final records = await _readLocalRecords(prefs, uid);
    final ids = records.map((r) => r.id).toSet();
    if (uid != null) {
      final cloud = await _cloud.getRecords(uid);
      if (cloud != null) {
        ids.addAll(cloud.map((r) => r.id));
      }
    }
    for (final record in records) {
      await _deleteLocalPhoto(record);
    }
    await prefs.remove(historyKeyForUser(uid));
    final deleted = await _readDeletedIds(prefs, uid);
    deleted.addAll(ids);
    await _writeDeletedIds(prefs, uid, deleted);
    if (uid != null) {
      final cloudOk = await _cloud.clearAll(uid);
      bool tombstoneOk = true;
      if (cloudOk) {
        tombstoneOk = await _cloud.addDeletedIds(uid, deleted);
      }
      _lastSyncFailed = !cloudOk || !tombstoneOk;
    } else {
      _lastSyncFailed = false;
    }
  }

  Future<void> clearLocalHistoryForUser(String uid) async {
    final prefs = await _prefsWithLegacyRemoved();
    final records = await _readLocalRecords(prefs, uid);
    for (final record in records) {
      await _deleteLocalPhoto(record);
    }
    await prefs.remove(historyKeyForUser(uid));
    await prefs.remove(deletedIdsKeyForUser(uid));
  }
}
