import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/plant.dart';

class PlantStorage {
  static const String _storageKey = 'saved_plants';
  static const String _pendingKey = 'plants_pending_sync';

  // SAVE PLANTS LOCALLY
  static Future<void> savePlants(List<Plant> plants) async {
    final prefs = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(
      plants.map((plant) => plant.toJson()).toList(),
    );

    final success = await prefs.setString(
      _storageKey,
      encodedData,
    );

    if (!success) {
      throw Exception('Unable to save plants locally.');
    }
  }

  // LOAD PLANTS LOCALLY
  static Future<List<Plant>?> loadPlants() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_storageKey);

    if (savedData == null) {
      return null;
    }

    final decodedData = jsonDecode(savedData) as List;

    return decodedData.map((item) {
      return Plant.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // CHECK FOR UNSYNCHRONIZED CHANGES
  static Future<bool> hasPendingSync() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_pendingKey) ?? false;
  }

  // UPDATE SYNCHRONIZATION STATUS
  static Future<void> setPendingSync(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    final success = await prefs.setBool(
      _pendingKey,
      value,
    );

    if (!success) {
      throw Exception('Unable to save synchronization status.');
    }
  }
}