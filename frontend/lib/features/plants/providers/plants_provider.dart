import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../../models/diagnosis_record.dart';
import '../../../models/plant.dart';
import '../../../models/plant_reminder.dart';
import '../../../services/plant_storage_service.dart';
import '../../../services/reminder_notification_service.dart';

class PlantsNotifier extends ChangeNotifier {
  final PlantStorageService _storage;
  final ReminderNotificationService _notifications;

  List<Plant> _plants = [];
  List<PlantReminder> _reminders = [];
  bool _isLoading = true;
  bool _lastNotificationScheduled = false;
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

  PlantsNotifier(
    this._storage, {
    ReminderNotificationService? notifications,
    Stream<String?>? authStateChanges,
  }) : _notifications =
            notifications ?? ReminderNotificationService.instance {
    _currentUserId = _firebaseUid();
    _authSubscription =
        (authStateChanges ?? _firebaseAuthChanges()).listen(_onAuthChanged);
    loadPlants();
  }

  List<Plant> get plants => _plants;

  List<PlantReminder> get reminders => _reminders;

  bool get isLoading => _isLoading;

  bool get lastNotificationScheduled => _lastNotificationScheduled;

  List<PlantReminder> remindersForPlant(String plantId) =>
      _reminders.where((r) => r.plantId == plantId).toList();

  List<PlantReminder> get upcomingReminders {
    final now = DateTime.now();
    final upcoming =
        _reminders.where((r) => !r.dueDate.isBefore(now)).toList();
    upcoming.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return upcoming;
  }

  PlantProgress progressFor(Plant plant, List<DiagnosisRecord> records) =>
      Plant.progressFor(Plant.linkedRecords(plant, records));

  Future<void> _onAuthChanged(String? uid) async {
    if (uid == _currentUserId) return;
    _currentUserId = uid;
    _plants = [];
    _reminders = [];
    _isLoading = true;
    notifyListeners();
    await loadPlants();
  }

  Future<void> loadPlants() async {
    _isLoading = true;
    notifyListeners();
    _plants = await _storage.getPlantsForUser(_currentUserId);
    _reminders = await _storage.getRemindersForUser(_currentUserId);
    _isLoading = false;
    notifyListeners();
    await _rescheduleUpcoming();
  }

  Future<void> _rescheduleUpcoming() async {
    try {
      if (!await _notifications.hasNotificationPermission()) return;
      for (final reminder in upcomingReminders) {
        final plant = _plants
            .where((p) => p.id == reminder.plantId)
            .toList();
        if (plant.isEmpty) continue;
        await _notifications.scheduleReminder(
          reminder: reminder,
          plantName: plant.first.name,
          diseaseName: reminder.note,
        );
      }
    } catch (_) {}
  }

  Future<Plant> addPlant(String name) async {
    final plant = Plant(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      createdAt: DateTime.now(),
    );
    await _storage.savePlant(plant);
    await loadPlants();
    return plant;
  }

  Future<void> deletePlant(String id) async {
    final doomed = _reminders.where((r) => r.plantId == id).toList();
    for (final reminder in doomed) {
      await _notifications.cancelReminder(reminder.notificationId);
    }
    await _storage.deletePlant(id);
    await loadPlants();
  }

  Future<void> linkScans(String plantId, List<String> scanIds) async {
    final index = _plants.indexWhere((p) => p.id == plantId);
    if (index < 0) return;
    final plant = _plants[index];
    final linked = {...plant.scanIds, ...scanIds}.toList();
    await _storage.savePlant(plant.copyWith(scanIds: linked));
    await loadPlants();
  }

  Future<void> unlinkScan(String plantId, String scanId) async {
    final index = _plants.indexWhere((p) => p.id == plantId);
    if (index < 0) return;
    final plant = _plants[index];
    final linked = plant.scanIds.where((id) => id != scanId).toList();
    await _storage.savePlant(plant.copyWith(scanIds: linked));
    await loadPlants();
  }

  Future<PlantReminder> addReminder({
    required Plant plant,
    required DiagnosisRecord record,
    required int days,
    DateTime? now,
  }) async {
    final createdAt = now ?? DateTime.now();
    final reminder = PlantReminder(
      id: createdAt.millisecondsSinceEpoch.toString(),
      plantId: plant.id,
      recordId: record.id,
      dueDate: PlantReminder.dueDateFor(createdAt, days),
      note: record.diseaseName,
      createdAt: createdAt,
    );
    await _storage.saveReminder(reminder);
    _lastNotificationScheduled = false;
    try {
      final granted = await _notifications.ensurePermission();
      if (granted) {
        _lastNotificationScheduled = await _notifications.scheduleReminder(
          reminder: reminder,
          plantName: plant.name,
          diseaseName: record.diseaseName,
        );
      }
    } catch (_) {
      _lastNotificationScheduled = false;
    }
    await loadPlants();
    return reminder;
  }

  Future<void> deleteReminder(String id) async {
    final doomed = _reminders.where((r) => r.id == id).toList();
    for (final reminder in doomed) {
      await _notifications.cancelReminder(reminder.notificationId);
    }
    await _storage.deleteReminder(id);
    await loadPlants();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
