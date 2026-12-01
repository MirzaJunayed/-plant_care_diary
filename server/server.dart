import 'dart:convert';
import 'dart:io';

// Local database file
final File databaseFile = File(
  '${File.fromUri(Platform.script).parent.path}/plants.json',
);

// Read saved plants
Future<List<dynamic>> loadPlants() async {
  if (!await databaseFile.exists()) {
    await databaseFile.writeAsString('[]');
  }

  final content = await databaseFile.readAsString();

  return jsonDecode(content) as List<dynamic>;
}

// Save plants to the database
Future<void> savePlants(List<dynamic> plants) async {
  const encoder = JsonEncoder.withIndent('  ');

  await databaseFile.writeAsString(
    encoder.convert(plants),
    flush: true,
  );
}

// Send JSON response
Future<void> sendJson(
  HttpResponse response,
  Object data, {
  int statusCode = 200,
}) async {
  response.statusCode = statusCode;
  response.headers.contentType = ContentType.json;
  response.write(jsonEncode(data));

  await response.close();
}

// Start the local API
Future<void> main() async {
  final server = await HttpServer.bind(
    InternetAddress.loopbackIPv4,
    8080,
  );

  stdout.writeln('Plant Care Diary API is running!');
  stdout.writeln('http://localhost:8080/plants');

  await for (final request in server) {
    final response = request.response;

    // Allow Flutter Web to access the local API
    response.headers.set(
      'Access-Control-Allow-Origin',
      '*',
    );

    response.headers.set(
      'Access-Control-Allow-Methods',
      'GET, POST, PUT, DELETE, OPTIONS',
    );

    response.headers.set(
      'Access-Control-Allow-Headers',
      'Content-Type',
    );

    try {
      if (request.method == 'OPTIONS') {
        response.statusCode = 204;
        await response.close();
        continue;
      }

      final segments = request.uri.pathSegments;

      if (segments.isEmpty ||
          segments.first != 'plants' ||
          segments.length > 2) {
        await sendJson(
          response,
          {'error': 'Endpoint not found'},
          statusCode: 404,
        );
        continue;
      }

      final plants = await loadPlants();

      // GET: Retrieve all plants
      if (request.method == 'GET' &&
          segments.length == 1) {
        await sendJson(response, plants);
        continue;
      }

      // POST: Create a new plant
      if (request.method == 'POST' &&
          segments.length == 1) {
        final body = await utf8.decoder.bind(request).join();

        final plant =
            jsonDecode(body) as Map<String, dynamic>;

        if (plant['name'] is! String ||
            (plant['name'] as String).trim().isEmpty) {
          await sendJson(
            response,
            {'error': 'Plant name is required'},
            statusCode: 400,
          );
          continue;
        }

        plant['id'] ??=
            DateTime.now().microsecondsSinceEpoch.toString();

        if (plants.any((item) => item['id'] == plant['id'])) {
          await sendJson(
            response,
            {'error': 'Plant ID already exists'},
            statusCode: 409,
          );
          continue;
        }

        plants.add(plant);

        await savePlants(plants);

        await sendJson(
          response,
          plant,
          statusCode: 201,
        );

        continue;
      }

      if (segments.length == 2) {
        final id = segments[1];

        final index = plants.indexWhere(
          (plant) => plant['id'].toString() == id,
        );

        if (index == -1) {
          await sendJson(
            response,
            {'error': 'Plant not found'},
            statusCode: 404,
          );
          continue;
        }

        // GET: Retrieve one plant
        if (request.method == 'GET') {
          await sendJson(response, plants[index]);
          continue;
        }

        // PUT: Update a plant
        if (request.method == 'PUT') {
          final body =
              await utf8.decoder.bind(request).join();

          final updates =
              jsonDecode(body) as Map<String, dynamic>;

          final updatedPlant = {
            ...Map<String, dynamic>.from(plants[index] as Map),
            ...updates,
            'id': id,
          };

          plants[index] = updatedPlant;

          await savePlants(plants);

          await sendJson(response, updatedPlant);
          continue;
        }

        // DELETE: Remove a plant
        if (request.method == 'DELETE') {
          plants.removeAt(index);

          await savePlants(plants);

          await sendJson(
            response,
            {'message': 'Plant deleted successfully'},
          );

          continue;
        }
      }

      await sendJson(
        response,
        {'error': 'Method not allowed'},
        statusCode: 405,
      );
    } on FormatException {
      await sendJson(
        response,
        {'error': 'Invalid JSON'},
        statusCode: 400,
      );
    } catch (e) {
      stderr.writeln('Server error: $e');

      await sendJson(
        response,
        {'error': 'Internal server error'},
        statusCode: 500,
      );
    }
  }
}