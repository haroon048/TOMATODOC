import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../../models/diagnosis_record.dart';
import '../../../services/storage_service.dart';

class HistoryNotifier extends ChangeNotifier {
  final StorageService _storageService;

  List<DiagnosisRecord> _records = [];
  bool _isLoading = true;
  Object? _error;
  StreamSubscription<String?>? _authSubscription;
  String? _currentUserId;

  static Stream<String?> _firebaseAuthChanges() {
    try {
      return FirebaseAuth.instance
          .authStateChanges()
          .map((user) => user?.uid);
    } catch (_) {
      return const Stream.empty();
    }
  }

  static String? _firebaseUid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  HistoryNotifier(this._storageService, {Stream<String?>? authStateChanges}) {
    _currentUserId = _firebaseUid();
    _authSubscription =
        (authStateChanges ?? _firebaseAuthChanges()).listen(_onAuthChanged);
    loadHistory();
  }

  List<DiagnosisRecord> get records => _records;

  bool get isLoading => _isLoading;

  Object? get error => _error;

  bool get isNotSynced => _storageService.lastSyncFailed;

  Future<void> _onAuthChanged(String? uid) async {
    if (uid == _currentUserId) return;
    _currentUserId = uid;
    _records = [];
    _error = null;
    _isLoading = true;
    notifyListeners();
    await loadHistory();
  }

  Future<void> loadHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _records = await _storageService.getDiagnosisRecordsForUser(
        _currentUserId,
      );
      _isLoading = false;
    } catch (e) {
      _error = e;
      _isLoading = false;
    }
    notifyListeners();
  }

  Future<void> addRecord(DiagnosisRecord record) async {
    await _storageService.saveDiagnosisRecord(record);
    await loadHistory();
  }

  Future<void> deleteRecord(String id) async {
    await _storageService.deleteDiagnosisRecord(id);
    await loadHistory();
  }

  Future<void> clearAll() async {
    await _storageService.clearHistory();
    _records = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
