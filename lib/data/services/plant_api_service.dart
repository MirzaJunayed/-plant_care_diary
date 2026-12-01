import 'dart:convert';

import 'package:http/http.dart' as http;

class PlantApiService {
  PlantApiService({
    http.Client? client,
  }) : _client = client ?? http.Client();

  final http.Client _client;

  static const String baseUrl = String.fromEnvironment(
    'PLANT_API_URL',
    defaultValue: 'http://localhost:8080',
  );

  // GET: Retrieve saved plants
  Future<List<Map<String, dynamic>>> fetchPlants() async {
    final response = await _client
        .get(Uri.parse('$baseUrl/plants'))
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      throw Exception('Unable to load plants');
    }

    final List<dynamic> data =
        jsonDecode(response.body) as List<dynamic>;

    return data.map((item) {
      return Map<String, dynamic>.from(item as Map);
    }).toList();
  }

  // POST: Create a plant
  Future<void> addPlant(Map<String, dynamic> plant) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/plants'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(plant),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 201) {
      throw Exception('Unable to create plant');
    }
  }

  // PUT: Update a plant
  Future<void> savePlant(Map<String, dynamic> plant) async {
    final id = Uri.encodeComponent(plant['id'].toString());

    final response = await _client
        .put(
          Uri.parse('$baseUrl/plants/$id'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(plant),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 404) {
      await addPlant(plant);
      return;
    }

    if (response.statusCode != 200) {
      throw Exception('Unable to update plant');
    }
  }

  void close() {
    _client.close();
  }
}