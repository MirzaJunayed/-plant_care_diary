// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Plant Care Diary';

  @override
  String get welcomeMessage => 'Welcome to your garden!';

  @override
  String get welcomeDescription => 'Take care of your plants every day.';

  @override
  String get myPlants => 'My Plants';

  @override
  String get noPlants => 'No plants added yet.';

  @override
  String get plantDetails => 'Plant Details';

  @override
  String get plantInformation => 'Plant Information';

  @override
  String get plantName => 'Plant Name';

  @override
  String get plantType => 'Plant Type';

  @override
  String get wateringSchedule => 'Watering Schedule';

  @override
  String get sunlightRequirements => 'Sunlight Requirements';

  @override
  String get description => 'Description';

  @override
  String get lastWatered => 'Last Watered';

  @override
  String get nextWatering => 'Next Watering';

  @override
  String get notWateredYet => 'Not watered yet';

  @override
  String get markAsWatered => 'Mark as Watered';

  @override
  String get addNewPlant => 'Add New Plant';

  @override
  String get addYourPlant => 'Add Your Plant';

  @override
  String get addPlantDescription =>
      'Enter the information about your new plant.';

  @override
  String get takePlantPhoto => 'Take Plant Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get savePlant => 'Save Plant';

  @override
  String get photoAccessError =>
      'Unable to access photos. Check your browser permissions. You can still add a plant without a photo.';

  @override
  String get apiUnavailable => 'API unavailable. Using local plant data.';

  @override
  String get syncPending => 'Plants loaded. Server synchronization pending.';

  @override
  String get unableToSave => 'Unable to save plant data.';

  @override
  String get plantSaveFailed => 'Plant added, but could not be saved.';

  @override
  String get wateringSaveFailed => 'Watering updated, but could not be saved.';

  @override
  String get wateringSavedLocally => 'Watering saved locally. API unavailable.';

  @override
  String plantSavedToApi(String name) {
    return '$name saved to the local API!';
  }

  @override
  String plantSavedLocally(String name) {
    return '$name saved locally. API unavailable.';
  }

  @override
  String plantWatered(String name) {
    return '$name watered and saved to API!';
  }

  @override
  String requiredField(String field) {
    return 'Please enter $field';
  }

  @override
  String waterInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Water in $days days',
      one: 'Water tomorrow',
      zero: 'Water today',
    );
    return '$_temp0';
  }

  @override
  String get wateringOverview => 'Watering Overview';

  @override
  String get dueToday => 'Due Today';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get notDue => 'Not Due';

  @override
  String get retry => 'Retry';
}
