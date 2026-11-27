import 'package:flutter/foundation.dart';
import '../../../models/diagnosis_record.dart';
import '../../../services/storage_service.dart';

class HistoryNotifier extends ChangeNotifier {
  final StorageService _storageService;

  List<DiagnosisRecord> _records = [];
  bool _isLoading = true;
  Object? _error;

  HistoryNotifier(this._storageService) {
    loadHistory();
  }

  List<DiagnosisRecord> get records => _records;

  bool get isLoading => _isLoading;

  Object? get error => _error;

  Future<void> loadHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _records = await _storageService.getDiagnosisRecords();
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
}
