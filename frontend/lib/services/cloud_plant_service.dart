import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/plant.dart';
import '../models/plant_reminder.dart';

class CloudPlantService {
  static const String _usersCollection = 'users';
  static const String _plantsCollection = 'plants';
  static const String _remindersCollection = 'plant_reminders';

  Future<String?> currentUserId() async {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> _plantsRef(String uid) {
    return FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(uid)
        .collection(_plantsCollection);
  }

  CollectionReference<Map<String, dynamic>> _remindersRef(String uid) {
    return FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(uid)
        .collection(_remindersCollection);
  }

  Future<List<Plant>?> getPlants(String uid) async {
    try {
      final snapshot = await _plantsRef(uid).get();
      final plants =
          snapshot.docs.map((doc) => Plant.fromJson(doc.data())).toList();
      plants.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return plants;
    } catch (_) {
      return null;
    }
  }

  Future<bool> savePlant(String uid, Plant plant) async {
    try {
      await _plantsRef(uid).doc(plant.id).set(plant.toJson());
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> savePlants(String uid, List<Plant> plants) async {
    if (plants.isEmpty) return true;
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final plant in plants) {
        batch.set(_plantsRef(uid).doc(plant.id), plant.toJson());
      }
      await batch.commit();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deletePlant(String uid, String id) async {
    try {
      await _plantsRef(uid).doc(id).delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<PlantReminder>?> getReminders(String uid) async {
    try {
      final snapshot = await _remindersRef(uid).get();
      final reminders = snapshot.docs
          .map((doc) => PlantReminder.fromJson(doc.data()))
          .toList();
      reminders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return reminders;
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveReminder(String uid, PlantReminder reminder) async {
    try {
      await _remindersRef(uid).doc(reminder.id).set(reminder.toJson());
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> saveReminders(String uid, List<PlantReminder> reminders) async {
    if (reminders.isEmpty) return true;
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final reminder in reminders) {
        batch.set(_remindersRef(uid).doc(reminder.id), reminder.toJson());
      }
      await batch.commit();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteReminder(String uid, String id) async {
    try {
      await _remindersRef(uid).doc(id).delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteRemindersForPlant(String uid, String plantId) async {
    try {
      final snapshot = await _remindersRef(uid)
          .where('plantId', isEqualTo: plantId)
          .get();
      if (snapshot.docs.isEmpty) return true;
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      return true;
    } catch (_) {
      return false;
    }
  }
}
