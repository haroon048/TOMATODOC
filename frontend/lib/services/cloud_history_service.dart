import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/diagnosis_record.dart';

class CloudHistoryService {
  static const String _usersCollection = 'users';
  static const String _diagnosesCollection = 'diagnoses';

  Future<String?> currentUserId() async {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> _diagnosesRef(String uid) {
    return FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(uid)
        .collection(_diagnosesCollection);
  }

  static bool _isTombstoneDoc(Map<String, dynamic> data) {
    return data['deleted'] == true;
  }

  static String _tombstoneDocId(String recordId) => 'deleted_$recordId';

  Future<List<DiagnosisRecord>?> getRecords(String uid) async {
    try {
      final snapshot = await _diagnosesRef(uid).get();
      final records = snapshot.docs
          .where((doc) => !_isTombstoneDoc(doc.data()))
          .map((doc) => DiagnosisRecord.fromJson(doc.data()))
          .toList();
      records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return records;
    } catch (_) {
      return null;
    }
  }

  Future<Set<String>> getDeletedIds(String uid) async {
    try {
      final snapshot = await _diagnosesRef(uid).get();
      return snapshot.docs
          .where((doc) => _isTombstoneDoc(doc.data()))
          .map((doc) {
            final stored = doc.data()['recordId'];
            if (stored is String && stored.isNotEmpty) return stored;
            final id = doc.id;
            return id.startsWith('deleted_') ? id.substring(8) : id;
          })
          .toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<bool> saveRecord(String uid, DiagnosisRecord record) async {
    try {
      await _diagnosesRef(uid).doc(record.id).set(record.toJson());
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> saveRecords(String uid, List<DiagnosisRecord> records) async {
    if (records.isEmpty) return true;
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final record in records) {
        batch.set(_diagnosesRef(uid).doc(record.id), record.toJson());
      }
      await batch.commit();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteRecord(String uid, String id) async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      batch.delete(_diagnosesRef(uid).doc(id));
      batch.set(_diagnosesRef(uid).doc(_tombstoneDocId(id)), {
        'deleted': true,
        'recordId': id,
        'deletedAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> addDeletedIds(String uid, Set<String> ids) async {
    if (ids.isEmpty) return true;
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final id in ids) {
        batch.set(_diagnosesRef(uid).doc(_tombstoneDocId(id)), {
          'deleted': true,
          'recordId': id,
          'deletedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> clearAll(String uid) async {
    try {
      final snapshot = await _diagnosesRef(uid).get();
      if (snapshot.docs.isEmpty) return true;
      final tombstones = snapshot.docs
          .where((doc) => !_isTombstoneDoc(doc.data()))
          .map((doc) => doc.id)
          .toList();
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      for (final id in tombstones) {
        batch.set(_diagnosesRef(uid).doc(_tombstoneDocId(id)), {
          'deleted': true,
          'recordId': id,
          'deletedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteProfileDoc(String uid) async {
    try {
      await FirebaseFirestore.instance
          .collection(_usersCollection)
          .doc(uid)
          .delete();
      return true;
    } catch (_) {
      return false;
    }
  }
}
