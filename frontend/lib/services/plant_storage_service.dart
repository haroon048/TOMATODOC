import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/plant.dart';
import '../models/plant_reminder.dart';
import 'cloud_plant_service.dart';

class PlantStorageService {
  final CloudPlantService _cloud = CloudPlantService();

  static String plantsKeyForUser(String? uid) {
    if (uid == null) {
      return '${AppConstants.keyMyPlants}_guest';
    }
    return '${AppConstants.keyMyPlants}_$uid';
  }

  static String remindersKeyForUser(String? uid) {
    if (uid == null) {
      return '${AppConstants.keyPlantReminders}_guest';
    }
    return '${AppConstants.keyPlantReminders}_$uid';
  }

  Future<String?> _currentUid() => _cloud.currentUserId();

  Future<SharedPreferences> _prefsWithLegacyRemoved() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyMyPlants);
    await prefs.remove(AppConstants.keyPlantReminders);
    return prefs;
  }

  Future<List<Plant>> _readLocalPlants(
    SharedPreferences prefs,
    String? uid,
  ) async {
    final jsonStr = prefs.getString(plantsKeyForUser(uid));
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> decoded = json.decode(jsonStr);
      return decoded.map((item) => Plant.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeLocalPlants(
    SharedPreferences prefs,
    String? uid,
    List<Plant> plants,
  ) async {
    final jsonList = plants.map((p) => p.toJson()).toList();
    await prefs.setString(plantsKeyForUser(uid), json.encode(jsonList));
  }

  Future<List<PlantReminder>> _readLocalReminders(
    SharedPreferences prefs,
    String? uid,
  ) async {
    final jsonStr = prefs.getString(remindersKeyForUser(uid));
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> decoded = json.decode(jsonStr);
      return decoded.map((item) => PlantReminder.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeLocalReminders(
    SharedPreferences prefs,
    String? uid,
    List<PlantReminder> reminders,
  ) async {
    final jsonList = reminders.map((r) => r.toJson()).toList();
    await prefs.setString(remindersKeyForUser(uid), json.encode(jsonList));
  }

  Future<List<Plant>> getPlants() async {
    return getPlantsForUser(await _currentUid());
  }

  static List<Plant> mergePlants(List<Plant> local, List<Plant> cloud) {
    final localById = {for (final plant in local) plant.id: plant};
    final merged = <Plant>[];
    for (final cloudPlant in cloud) {
      final localPlant = localById[cloudPlant.id];
      if (localPlant == null) {
        merged.add(cloudPlant);
      } else if (localPlant.updatedAt.isAfter(cloudPlant.updatedAt)) {
        merged.add(localPlant);
      } else {
        merged.add(cloudPlant);
      }
    }
    final cloudIds = cloud.map((plant) => plant.id).toSet();
    merged.addAll(local.where((plant) => !cloudIds.contains(plant.id)));
    merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return merged;
  }

  Future<List<Plant>> getPlantsForUser(String? uid) async {
    final prefs = await _prefsWithLegacyRemoved();
    final local = await _readLocalPlants(prefs, uid);
    if (uid == null) return local;
    final cloud = await _cloud.getPlants(uid);
    if (cloud == null) return local;
    final merged = mergePlants(local, cloud);
    final cloudById = {for (final plant in cloud) plant.id: plant};
    final toUpload = merged.where((plant) {
      final cloudPlant = cloudById[plant.id];
      return cloudPlant == null ||
          plant.updatedAt.isAfter(cloudPlant.updatedAt);
    }).toList();
    if (toUpload.isNotEmpty) {
      await _cloud.savePlants(uid, toUpload);
    }
    await _writeLocalPlants(prefs, uid, merged);
    return merged;
  }

  Future<void> savePlant(Plant plant) async {
    final stamped = plant.copyWith(updatedAt: DateTime.now());
    final prefs = await _prefsWithLegacyRemoved();
    final uid = await _currentUid();
    final plants = await _readLocalPlants(prefs, uid);
    plants.removeWhere((p) => p.id == stamped.id);
    plants.insert(0, stamped);
    plants.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _writeLocalPlants(prefs, uid, plants);
    if (uid != null) {
      await _cloud.savePlant(uid, stamped);
    }
  }

  Future<void> deletePlant(String id) async {
    final prefs = await _prefsWithLegacyRemoved();
    final uid = await _currentUid();
    final plants = await _readLocalPlants(prefs, uid);
    plants.removeWhere((p) => p.id == id);
    await _writeLocalPlants(prefs, uid, plants);
    final reminders = await _readLocalReminders(prefs, uid);
    reminders.removeWhere((r) => r.plantId == id);
    await _writeLocalReminders(prefs, uid, reminders);
    if (uid != null) {
      await _cloud.deletePlant(uid, id);
      await _cloud.deleteRemindersForPlant(uid, id);
    }
  }

  Future<List<PlantReminder>> getReminders() async {
    return getRemindersForUser(await _currentUid());
  }

  Future<List<PlantReminder>> getRemindersForUser(String? uid) async {
    final prefs = await _prefsWithLegacyRemoved();
    final local = await _readLocalReminders(prefs, uid);
    if (uid == null) return local;
    final cloud = await _cloud.getReminders(uid);
    if (cloud == null) return local;
    final cloudIds = cloud.map((r) => r.id).toSet();
    final missing = local.where((r) => !cloudIds.contains(r.id)).toList();
    if (missing.isNotEmpty) {
      await _cloud.saveReminders(uid, missing);
    }
    final merged = [...cloud, ...missing];
    merged.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    await _writeLocalReminders(prefs, uid, merged);
    return merged;
  }

  Future<void> saveReminder(PlantReminder reminder) async {
    final prefs = await _prefsWithLegacyRemoved();
    final uid = await _currentUid();
    final reminders = await _readLocalReminders(prefs, uid);
    reminders.removeWhere((r) => r.id == reminder.id);
    reminders.add(reminder);
    reminders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    await _writeLocalReminders(prefs, uid, reminders);
    if (uid != null) {
      await _cloud.saveReminder(uid, reminder);
    }
  }

  Future<void> deleteReminder(String id) async {
    final prefs = await _prefsWithLegacyRemoved();
    final uid = await _currentUid();
    final reminders = await _readLocalReminders(prefs, uid);
    reminders.removeWhere((r) => r.id == id);
    await _writeLocalReminders(prefs, uid, reminders);
    if (uid != null) {
      await _cloud.deleteReminder(uid, id);
    }
  }

  Future<void> clearLocalPlantsForUser(String uid) async {
    final prefs = await _prefsWithLegacyRemoved();
    await prefs.remove(plantsKeyForUser(uid));
    await prefs.remove(remindersKeyForUser(uid));
  }
}
