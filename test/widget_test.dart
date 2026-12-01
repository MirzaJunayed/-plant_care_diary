import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:plant_care_diary/main.dart';
import 'package:plant_care_diary/domain/models/plant.dart';
import 'package:plant_care_diary/data/services/image_picker_service.dart';
import 'package:plant_care_diary/l10n/app_localizations.dart';

void main() {
  // ==========================================
  // SAMPLE PLANT
  // ==========================================

  const samplePlant = Plant(
    id: 'widget-test-1',
    name: 'Monstera',
    type: 'Indoor plant',
    wateringSchedule: 'Water every 7 days',
    sunlight: 'Indirect sunlight',
    description: 'A tropical green plant.',
    wateringIntervalDays: 7,
  );

  // ==========================================
  // TEST APPLICATION
  // ==========================================

  Widget createTestApp(Widget screen) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      localizationsDelegates:
          AppLocalizations.localizationsDelegates,

      supportedLocales:
          AppLocalizations.supportedLocales,

      locale: const Locale('en'),

      home: screen,
    );
  }

  // ==========================================
  // CONFIGURE TEST SCREEN SIZE
  // ==========================================

  void configureScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  // ==========================================
  // FIND FORM FIELD BY LABEL
  // ==========================================

  Finder findField(String label) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.labelText == label,
    );
  }

  // ==========================================
  // WIDGET TEST 1
  // PLANT DETAILS SCREEN
  // ==========================================

  testWidgets(
    'Plant Details displays correct plant information',
    (WidgetTester tester) async {
      configureScreen(tester);

      await tester.pumpWidget(
        createTestApp(
          const PlantDetailsScreen(
            plant: samplePlant,
            icon: Icons.local_florist,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Plant Details'), findsOneWidget);
      expect(find.text('Monstera'), findsOneWidget);
      expect(find.text('Indoor plant'), findsOneWidget);
      expect(find.text('Plant Information'), findsOneWidget);
      expect(find.text('Water every 7 days'), findsOneWidget);
      expect(find.text('Watering Schedule'), findsOneWidget);
    },
  );

  // ==========================================
  // WIDGET TEST 2
  // FORM VALIDATION
  // ==========================================

  testWidgets(
    'Add Plant form validates empty fields',
    (WidgetTester tester) async {
      configureScreen(tester);

      await tester.pumpWidget(
        createTestApp(
          AddPlantScreen(
            imagePickerService: FakeImagePickerService(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final saveButton = find.widgetWithText(
        FilledButton,
        'Save Plant',
      );

      await tester.ensureVisible(saveButton);

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Please enter Plant Name'),
        findsOneWidget,
      );

      expect(
        find.text('Please enter Plant Type'),
        findsOneWidget,
      );

      expect(
        find.text('Please enter Watering Schedule'),
        findsOneWidget,
      );

      expect(
        find.text('Please enter Sunlight Requirements'),
        findsOneWidget,
      );

      expect(
        find.text('Please enter Description'),
        findsOneWidget,
      );

      expect(
        find.text('Add New Plant'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );

  // ==========================================
  // WIDGET TEST 3
  // CANCELLED PHOTO SELECTION
  // ==========================================

  testWidgets(
    'Cancelled photo selection keeps Add Plant usable',
    (WidgetTester tester) async {
      configureScreen(tester);

      await tester.pumpWidget(
        createTestApp(
          AddPlantScreen(
            imagePickerService: FakeImagePickerService(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.text('Choose from Gallery'),
      );

      await tester.pumpAndSettle();

      // No image appears after cancellation.
      expect(find.byType(Image), findsNothing);

      // Add Plant screen remains available.
      expect(
        find.text('Add New Plant'),
        findsOneWidget,
      );

      final nameField = findField('Plant Name');

      await tester.ensureVisible(nameField);

      await tester.enterText(
        nameField,
        'Test Plant',
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Test Plant'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );

  // ==========================================
  // WIDGET TEST 4
  // PERMISSION DENIAL AND FALLBACK
  // ==========================================

  testWidgets(
    'Photo permission denial allows plant saving without photo',
    (WidgetTester tester) async {
      configureScreen(tester);

      Plant? savedPlant;

      await tester.pumpWidget(
        createTestApp(
          Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      savedPlant = await Navigator.push<Plant>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddPlantScreen(
                            imagePickerService:
                                FakeImagePickerService(
                              permissionDenied: true,
                            ),
                          ),
                        ),
                      );
                    },

                    child: const Text('Open Add Plant'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(
        find.text('Open Add Plant'),
      );

      await tester.pumpAndSettle();

      // Simulate denied photo permission.
      await tester.tap(
        find.text('Choose from Gallery'),
      );

      await tester.pumpAndSettle();

      // Verify the localized permission error message.
      expect(
        find.text(
          'Unable to access photos. Check your browser '
          'permissions. You can still add a plant without a photo.',
        ),
        findsOneWidget,
      );

      expect(find.byType(Image), findsNothing);

      // Complete the form without a photo.
      Future<void> enterField(
        String label,
        String value,
      ) async {
        final field = findField(label);

        await tester.ensureVisible(field);

        await tester.enterText(field, value);

        await tester.pumpAndSettle();
      }

      await enterField(
        'Plant Name',
        'Test Aloe',
      );

      await enterField(
        'Plant Type',
        'Indoor plant',
      );

      await enterField(
        'Watering Schedule',
        'Water every 7 days',
      );

      await enterField(
        'Sunlight Requirements',
        'Bright sunlight',
      );

      await enterField(
        'Description',
        'Plant saved without a photo.',
      );

      // Hide the simulated keyboard.
      tester.testTextInput.hide();

      await tester.pumpAndSettle();

      final saveButton = find.widgetWithText(
        FilledButton,
        'Save Plant',
      );

      await tester.ensureVisible(saveButton);

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Verify successful form submission.
      expect(savedPlant, isNotNull);
      expect(savedPlant!.name, 'Test Aloe');
      expect(savedPlant!.imageBytes, isNull);

      expect(
        find.text('Open Add Plant'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );
}