import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/diagnosis_record.dart';
import '../../../services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

class HistoryNotifier extends StateNotifier<AsyncValue<List<DiagnosisRecord>>> {
  final StorageService _storageService;

  HistoryNotifier(this._storageService) : super(const AsyncValue.loading()) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    state = const AsyncValue.loading();
    try {
      final records = await _storageService.getDiagnosisRecords();
      state = AsyncValue.data(records);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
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
    state = const AsyncValue.data([]);
  }
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, AsyncValue<List<DiagnosisRecord>>>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return HistoryNotifier(storageService);
});
