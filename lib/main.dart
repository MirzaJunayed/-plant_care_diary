import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'data/services/image_picker_service.dart';
import 'data/fake_plants.dart';
import 'data/plant_storage.dart';
import 'data/services/plant_api_service.dart';
import 'domain/models/plant.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const PlantCareApp());
}

// ==========================================
// MAIN APP
// ==========================================

class PlantCareApp extends StatelessWidget {
  const PlantCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      onGenerateTitle: (context) =>
          AppLocalizations.of(context)!.appTitle,

      localizationsDelegates:
          AppLocalizations.localizationsDelegates,

      supportedLocales:
          AppLocalizations.supportedLocales,

      locale: const Locale('en'),

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF101710),
        useMaterial3: true,
      ),

      home: const HomeScreen(),
    );
  }
}

// ==========================================
// SAVE RESULT
// ==========================================

enum SaveResult {
  server,
  localOnly,
  failed,
}

// ==========================================
// SCREEN 1: HOME
// ==========================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PlantApiService plantApi = PlantApiService();

  List<Plant> plants = [];

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadPlants();
  }

  // ==========================================
  // LOAD PLANTS FROM LOCAL STORAGE AND API
  // ==========================================

  Future<void> loadPlants() async {
    List<Plant>? localPlants;
    bool pendingSync = false;

    // Read existing browser storage
    try {
      localPlants = await PlantStorage.loadPlants();
      pendingSync = await PlantStorage.hasPendingSync();
    } catch (e) {
      debugPrint('Local storage loading error: $e');
    }

    try {
      // Retrieve plants from the local API
      final remoteData = await plantApi.fetchPlants();

      final remotePlants = remoteData.map((item) {
        return Plant.fromJson(item);
      }).toList();

      // Merge saved plants without duplicate IDs
      final mergedPlants = <String, Plant>{
        for (final plant in localPlants ?? <Plant>[])
          plant.id: plant,
        for (final plant in remotePlants)
          plant.id: plant,
      };

      // Preserve locally saved changes
      if (pendingSync) {
        for (final plant in localPlants ?? <Plant>[]) {
          mergedPlants[plant.id] = plant;
        }
      }

      // Add default plants on first launch
      if (mergedPlants.isEmpty && localPlants == null) {
        for (final plant in fakePlants) {
          mergedPlants[plant.id] = plant;
        }
      }

      if (!mounted) return;

      setState(() {
        plants = mergedPlants.values.toList();
      });

      // Synchronize plants with the server
      final result = await savePlants();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      final l10n = AppLocalizations.of(context)!;

      if (result != SaveResult.server) {
        showMessage(
          result == SaveResult.localOnly
              ? l10n.syncPending
              : l10n.unableToSave,
        );
      }
    } catch (e) {
      debugPrint('API loading error: $e');

      if (!mounted) return;

      setState(() {
        plants = localPlants ?? List<Plant>.from(fakePlants);
        isLoading = false;
      });

      final l10n = AppLocalizations.of(context)!;

      showMessage(l10n.apiUnavailable);
    }
  }

  // ==========================================
  // SAVE PLANTS LOCALLY AND THROUGH API
  // ==========================================

  Future<SaveResult> savePlants() async {
    bool localSaved = false;

    final snapshot = List<Plant>.from(plants);

    // Save browser backup
    try {
      await PlantStorage.setPendingSync(true);

      await PlantStorage.savePlants(snapshot);

      localSaved = true;
    } catch (e) {
      debugPrint('Local storage error: $e');
    }

    // Save plants to local server
    try {
      for (final plant in snapshot) {
        await plantApi.savePlant(plant.toJson());
      }
    } catch (e) {
      debugPrint('API saving error: $e');

      return localSaved
          ? SaveResult.localOnly
          : SaveResult.failed;
    }

    // Server synchronization completed
    try {
      await PlantStorage.setPendingSync(false);
    } catch (e) {
      debugPrint('Synchronization status error: $e');
    }

    debugPrint('All plants saved to the local API.');

    return SaveResult.server;
  }

  // ==========================================
  // SHOW CONFIRMATION MESSAGE
  // ==========================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // ==========================================
  // PLANT ICON
  // ==========================================

  IconData getPlantIcon(String name) {
    switch (name.toLowerCase()) {
      case 'monstera':
        return Icons.local_florist;

      case 'snake plant':
        return Icons.spa;

      case 'peace lily':
        return Icons.filter_vintage;

      case 'aloe vera':
        return Icons.eco;

      default:
        return Icons.local_florist;
    }
  }

  // ==========================================
  // ADD NEW PLANT
  // ==========================================

  Future<void> openAddPlantScreen() async {
    if (isLoading || isSaving) return;

    final Plant? newPlant = await Navigator.push<Plant>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddPlantScreen(),
      ),
    );

    if (!mounted || newPlant == null) return;

    setState(() {
      plants.add(newPlant);
      isSaving = true;
    });

    final result = await savePlants();

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    final l10n = AppLocalizations.of(context)!;

    switch (result) {
      case SaveResult.server:
        showMessage(
          l10n.plantSavedToApi(newPlant.name),
        );
        break;

      case SaveResult.localOnly:
        showMessage(
          l10n.plantSavedLocally(newPlant.name),
        );
        break;

      case SaveResult.failed:
        showMessage(
          l10n.plantSaveFailed,
        );
        break;
    }
  }

  // ==========================================
  // OPEN PLANT DETAILS
  // ==========================================

  Future<void> openPlantDetails(
    Plant plant,
    int index,
  ) async {
    if (isLoading || isSaving) return;

    final updatedPlant = await Navigator.push<Plant>(
      context,
      MaterialPageRoute(
        builder: (context) => PlantDetailsScreen(
          plant: plant,
          icon: getPlantIcon(plant.name),
        ),
      ),
    );

    if (!mounted || updatedPlant == null) return;

    setState(() {
      plants[index] = updatedPlant;
      isSaving = true;
    });

    final result = await savePlants();

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    final l10n = AppLocalizations.of(context)!;

    switch (result) {
      case SaveResult.server:
        showMessage(
          l10n.plantWatered(updatedPlant.name),
        );
        break;

      case SaveResult.localOnly:
        showMessage(
          l10n.wateringSavedLocally,
        );
        break;

      case SaveResult.failed:
        showMessage(
          l10n.wateringSaveFailed,
        );
        break;
    }
  }

  // ==========================================
  // CLOSE API CLIENT
  // ==========================================

  @override
  void dispose() {
    plantApi.close();
    super.dispose();
  }

  // ==========================================
  // HOME SCREEN DESIGN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('🌱 ${l10n.appTitle}'),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              l10n.welcomeMessage,
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 8),

            Text(
              l10n.welcomeDescription,
            ),

            const SizedBox(height: 24),

            if (isSaving)
              const LinearProgressIndicator(),

            Text(
              l10n.myPlants,
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 12),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : plants.isEmpty
                      ? Center(
                          child: Text(l10n.noPlants),
                        )
                      : ListView.builder(
                          itemCount: plants.length,

                          itemBuilder: (context, index) {
                            final plant = plants[index];

                            return PlantCard(
                              plant: plant,
                              icon: getPlantIcon(plant.name),

                              onTap: () {
                                openPlantDetails(
                                  plant,
                                  index,
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: isLoading || isSaving
            ? null
            : openAddPlantScreen,

        tooltip: l10n.addNewPlant,

        backgroundColor: Colors.green.shade300,
        foregroundColor: Colors.black,

        child: const Icon(Icons.add),
      ),
    );
  }
}

// ==========================================
// PLANT CARD
// ==========================================

class PlantCard extends StatelessWidget {
  final Plant plant;
  final IconData icon;
  final VoidCallback onTap;

  const PlantCard({
    super.key,
    required this.plant,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF1A2119),

      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: plant.imageBytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),

                child: Image.memory(
                  plant.imageBytes!,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              )
            : Icon(
                icon,
                size: 35,
                color: Colors.green.shade300,
              ),

        title: Text(plant.name),

        subtitle: Text(
          '${plant.type}\n${plant.wateringSchedule}',
        ),

        isThreeLine: true,

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),

        onTap: onTap,
      ),
    );
  }
}

// ==========================================
// SCREEN 2: PLANT DETAILS
// ==========================================

class PlantDetailsScreen extends StatelessWidget {
  final Plant plant;
  final IconData icon;

  const PlantDetailsScreen({
    super.key,
    required this.plant,
    required this.icon,
  });

  // ==========================================
  // FORMAT DATE
  // ==========================================

  String formatDate(
    BuildContext context,
    DateTime? date,
  ) {
    final l10n = AppLocalizations.of(context)!;

    if (date == null) {
      return l10n.notWateredYet;
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  // ==========================================
  // MARK AS WATERED
  // ==========================================

  void markAsWatered(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final now = DateTime.now();

    final updatedPlant = plant.copyWith(
      lastWateredAt: now,

      wateringSchedule: l10n.waterInDays(
        plant.wateringIntervalDays,
      ),
    );

    Navigator.pop(context, updatedPlant);
  }

  // ==========================================
  // DETAILS SCREEN DESIGN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.plantDetails),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [
            const SizedBox(height: 20),

            Center(
              child: plant.imageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),

                      child: Image.memory(
                        plant.imageBytes!,
                        width: 180,
                        height: 180,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(
                      icon,
                      size: 110,
                      color: Colors.green.shade300,
                    ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Text(
                plant.name,

                style: Theme.of(context)
                    .textTheme
                    .headlineMedium,
              ),
            ),

            const SizedBox(height: 8),

            Center(
              child: Text(plant.type),
            ),

            const SizedBox(height: 30),

            Text(
              l10n.plantInformation,
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 15),

            // WATERING SCHEDULE

            Card(
              child: ListTile(
                leading: const Icon(Icons.water_drop),

                title: Text(l10n.wateringSchedule),

                subtitle: Text(
                  plant.wateringSchedule,
                ),
              ),
            ),

            // LAST WATERED

            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),

                title: Text(l10n.lastWatered),

                subtitle: Text(
                  formatDate(
                    context,
                    plant.lastWateredAt,
                  ),
                ),
              ),
            ),

            // NEXT WATERING

            Card(
              child: ListTile(
                leading: const Icon(Icons.event),

                title: Text(l10n.nextWatering),

                subtitle: Text(
                  formatDate(
                    context,
                    plant.nextWateringDate,
                  ),
                ),
              ),
            ),

            // SUNLIGHT REQUIREMENTS

            Card(
              child: ListTile(
                leading: const Icon(Icons.wb_sunny),

                title: Text(l10n.sunlightRequirements),

                subtitle: Text(plant.sunlight),
              ),
            ),

            // DESCRIPTION

            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),

                title: Text(l10n.description),

                subtitle: Text(plant.description),
              ),
            ),

            const SizedBox(height: 25),

            // MARK AS WATERED BUTTON

            SizedBox(
              width: double.infinity,

              child: FilledButton.icon(
                onPressed: () {
                  markAsWatered(context);
                },

                icon: const Icon(Icons.water_drop),

                label: Text(l10n.markAsWatered),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// SCREEN 3: ADD NEW PLANT
// ==========================================

class AddPlantScreen extends StatefulWidget {
  final ImagePickerService? imagePickerService;

  const AddPlantScreen({
    super.key,
    this.imagePickerService,
  });

  @override
  State<AddPlantScreen> createState() =>
      _AddPlantScreenState();
}

class _AddPlantScreenState extends State<AddPlantScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final typeController = TextEditingController();
  final wateringController = TextEditingController();
  final sunlightController = TextEditingController();
  final descriptionController = TextEditingController();

  late final ImagePickerService picker =
      widget.imagePickerService ?? RealImagePickerService();

  Uint8List? selectedImage;

  // ==========================================
  // CAMERA AND GALLERY
  // ==========================================

  Future<void> pickImage({
    required bool useCamera,
  }) async {
    try {
      final bytes = useCamera
          ? await picker.takePhoto()
          : await picker.chooseFromGallery();

      if (bytes == null || !mounted) return;

      setState(() {
        selectedImage = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.photoAccessError),
        ),
      );
    }
  }

  // ==========================================
  // SAVE PLANT
  // ==========================================

  void savePlant() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final newPlant = Plant(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .toString(),

      name: nameController.text.trim(),

      type: typeController.text.trim(),

      wateringSchedule: wateringController.text.trim(),

      sunlight: sunlightController.text.trim(),

      description: descriptionController.text.trim(),

      imageBytes: selectedImage,

      wateringIntervalDays: 7,
    );

    Navigator.pop(context, newPlant);
  }

  // ==========================================
  // INPUT FIELD
  // ==========================================

  Widget buildInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
  }) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: TextFormField(
        controller: controller,
        maxLines: maxLines,

        decoration: InputDecoration(
          labelText: label,

          prefixIcon: Icon(icon),

          filled: true,

          fillColor: const Color(0xFF1A2119),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return l10n.requiredField(label);
          }

          return null;
        },
      ),
    );
  }

  // ==========================================
  // DISPOSE CONTROLLERS
  // ==========================================

  @override
  void dispose() {
    nameController.dispose();
    typeController.dispose();
    wateringController.dispose();
    sunlightController.dispose();
    descriptionController.dispose();

    super.dispose();
  }

  // ==========================================
  // ADD PLANT SCREEN DESIGN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addNewPlant),
      ),

      body: Form(
        key: formKey,

        child: ListView(
          padding: const EdgeInsets.all(20),

          children: [
            const Center(
              child: Icon(
                Icons.eco,
                size: 90,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              l10n.addYourPlant,

              style: Theme.of(context)
                  .textTheme
                  .headlineSmall,
            ),

            const SizedBox(height: 8),

            Text(
              l10n.addPlantDescription,
            ),

            const SizedBox(height: 25),

            // IMAGE PREVIEW

            if (selectedImage != null)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),

                  child: Image.memory(
                    selectedImage!,
                    width: 200,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            const SizedBox(height: 15),

            // CAMERA BUTTON

            OutlinedButton.icon(
              onPressed: () {
                pickImage(useCamera: true);
              },

              icon: const Icon(Icons.camera_alt),

              label: Text(l10n.takePlantPhoto),
            ),

            const SizedBox(height: 10),

            // GALLERY BUTTON

            OutlinedButton.icon(
              onPressed: () {
                pickImage(useCamera: false);
              },

              icon: const Icon(Icons.photo_library),

              label: Text(l10n.chooseFromGallery),
            ),

            const SizedBox(height: 25),

            buildInputField(
              label: l10n.plantName,
              controller: nameController,
              icon: Icons.local_florist,
            ),

            buildInputField(
              label: l10n.plantType,
              controller: typeController,
              icon: Icons.category,
            ),

            buildInputField(
              label: l10n.wateringSchedule,
              controller: wateringController,
              icon: Icons.water_drop,
            ),

            buildInputField(
              label: l10n.sunlightRequirements,
              controller: sunlightController,
              icon: Icons.wb_sunny,
            ),

            buildInputField(
              label: l10n.description,
              controller: descriptionController,
              icon: Icons.description,
              maxLines: 3,
            ),

            const SizedBox(height: 15),

            // SAVE PLANT BUTTON

            SizedBox(
              width: double.infinity,

              child: FilledButton.icon(
                onPressed: savePlant,

                icon: const Icon(Icons.save),

                label: Padding(
                  padding: const EdgeInsets.all(14),

                  child: Text(
                    l10n.savePlant,

                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}