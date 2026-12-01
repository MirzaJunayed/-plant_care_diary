import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:plant_care_diary/domain/models/plant.dart';
import 'package:plant_care_diary/data/services/plant_api_service.dart';
import 'package:plant_care_diary/data/services/image_picker_service.dart';

void main() {
  const samplePlant = Plant(
    id: 'test-1',
    name: 'Monstera',
    type: 'Indoor plant',
    wateringSchedule: 'Water every 7 days',
    sunlight: 'Indirect sunlight',
    description: 'A tropical green plant.',
    wateringIntervalDays: 7,
  );

  // ==========================================
  // PLANT MODEL TESTS
  // ==========================================

  group('Plant model tests', () {
    // TEST 1
    test('Plant converts correctly to JSON', () {
      final json = samplePlant.toJson();

      expect(json['id'], 'test-1');
      expect(json['name'], 'Monstera');
      expect(json['type'], 'Indoor plant');
      expect(json['wateringIntervalDays'], 7);
      expect(json['sunlight'], 'Indirect sunlight');
    });

    // TEST 2
    test('Plant restores correctly from JSON', () {
      final original = samplePlant.copyWith(
        lastWateredAt: DateTime(2026, 12, 1),
      );

      final restored = Plant.fromJson(
        original.toJson(),
      );

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.type, original.type);
      expect(restored.description, original.description);
      expect(restored.wateringIntervalDays, 7);
      expect(restored.lastWateredAt, original.lastWateredAt);
    });

    // TEST 3
    test('Plant photo is preserved during JSON conversion', () {
      final photo = Uint8List.fromList(
        [10, 20, 30, 40, 50],
      );

      final plantWithPhoto = samplePlant.copyWith(
        imageBytes: photo,
      );

      final restored = Plant.fromJson(
        plantWithPhoto.toJson(),
      );

      expect(restored.imageBytes, orderedEquals(photo));
    });

    // TEST 4
    test('Next watering date is calculated correctly', () {
      final plant = samplePlant.copyWith(
        lastWateredAt: DateTime(2026, 12, 1),
        wateringIntervalDays: 7,
      );

      expect(
        plant.nextWateringDate,
        DateTime(2026, 12, 8),
      );
    });

    // TEST 5
    test('Overdue plant requires watering', () {
      final plant = samplePlant.copyWith(
        lastWateredAt: DateTime.now().subtract(
          const Duration(days: 10),
        ),
        wateringIntervalDays: 7,
      );

      expect(plant.isWateringDue, isTrue);
    });

    // TEST 6
    test('copyWith updates plant without changing original', () {
      final updated = samplePlant.copyWith(
        wateringIntervalDays: 3,
        wateringSchedule: 'Water in 3 days',
        lastWateredAt: DateTime(2026, 12, 1),
      );

      expect(updated.wateringIntervalDays, 3);
      expect(updated.wateringSchedule, 'Water in 3 days');
      expect(updated.id, samplePlant.id);
      expect(updated.name, samplePlant.name);

      expect(samplePlant.wateringIntervalDays, 7);
      expect(samplePlant.lastWateredAt, isNull);
    });
  });

  // ==========================================
  // LOCAL API TESTS
  // ==========================================

  group('Plant API service tests', () {
    // TEST 7
    test('API successfully retrieves plants', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/plants');

        return http.Response(
          jsonEncode([samplePlant.toJson()]),
          200,
          headers: {
            'Content-Type': 'application/json',
          },
        );
      });

      final api = PlantApiService(client: client);
      addTearDown(api.close);

      final plants = await api.fetchPlants();

      expect(plants.length, 1);
      expect(plants.first['name'], 'Monstera');
      expect(plants.first['id'], 'test-1');
    });

    // TEST 8
    test('API handles server failure', () async {
      final client = MockClient((request) async {
        return http.Response(
          'Internal server error',
          500,
        );
      });

      final api = PlantApiService(client: client);
      addTearDown(api.close);

      await expectLater(
        api.fetchPlants(),
        throwsA(isA<Exception>()),
      );
    });
  });

  // ==========================================
  // DEVICE FEATURE TESTS
  // ==========================================

  group('Image picker service tests', () {
    // TEST 9
    test('Fake image picker returns selected photo', () async {
      final photo = Uint8List.fromList(
        [1, 2, 3, 4, 5],
      );

      final service = FakeImagePickerService(
        imageBytes: photo,
      );

      final result = await service.chooseFromGallery();

      expect(result, orderedEquals(photo));
    });

    // TEST 10
    test('Fake image picker simulates permission denial', () async {
      final service = FakeImagePickerService(
        permissionDenied: true,
      );

      await expectLater(
        service.takePhoto(),
        throwsA(isA<Exception>()),
      );
    });
  });
}