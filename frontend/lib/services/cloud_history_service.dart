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

  Future<List<DiagnosisRecord>?> getRecords(String uid) async {
    try {
      final snapshot = await _diagnosesRef(uid).get();
      final records = snapshot.docs
          .map((doc) => DiagnosisRecord.fromJson(doc.data()))
          .toList();
      records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return records;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRecord(String uid, DiagnosisRecord record) async {
    try {
      await _diagnosesRef(uid).doc(record.id).set(record.toJson());
    } catch (_) {}
  }

  Future<void> saveRecords(String uid, List<DiagnosisRecord> records) async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final record in records) {
        batch.set(_diagnosesRef(uid).doc(record.id), record.toJson());
      }
      await batch.commit();
    } catch (_) {}
  }

  Future<void> deleteRecord(String uid, String id) async {
    try {
      await _diagnosesRef(uid).doc(id).delete();
    } catch (_) {}
  }

  Future<void> clearAll(String uid) async {
    try {
      final snapshot = await _diagnosesRef(uid).get();
      if (snapshot.docs.isEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (_) {}
  }
}
