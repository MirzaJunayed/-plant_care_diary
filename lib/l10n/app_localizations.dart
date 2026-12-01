import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant Care Diary'**
  String get appTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your garden!'**
  String get welcomeMessage;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Take care of your plants every day.'**
  String get welcomeDescription;

  /// No description provided for @myPlants.
  ///
  /// In en, this message translates to:
  /// **'My Plants'**
  String get myPlants;

  /// No description provided for @noPlants.
  ///
  /// In en, this message translates to:
  /// **'No plants added yet.'**
  String get noPlants;

  /// No description provided for @plantDetails.
  ///
  /// In en, this message translates to:
  /// **'Plant Details'**
  String get plantDetails;

  /// No description provided for @plantInformation.
  ///
  /// In en, this message translates to:
  /// **'Plant Information'**
  String get plantInformation;

  /// No description provided for @plantName.
  ///
  /// In en, this message translates to:
  /// **'Plant Name'**
  String get plantName;

  /// No description provided for @plantType.
  ///
  /// In en, this message translates to:
  /// **'Plant Type'**
  String get plantType;

  /// No description provided for @wateringSchedule.
  ///
  /// In en, this message translates to:
  /// **'Watering Schedule'**
  String get wateringSchedule;

  /// No description provided for @sunlightRequirements.
  ///
  /// In en, this message translates to:
  /// **'Sunlight Requirements'**
  String get sunlightRequirements;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @lastWatered.
  ///
  /// In en, this message translates to:
  /// **'Last Watered'**
  String get lastWatered;

  /// No description provided for @nextWatering.
  ///
  /// In en, this message translates to:
  /// **'Next Watering'**
  String get nextWatering;

  /// No description provided for @notWateredYet.
  ///
  /// In en, this message translates to:
  /// **'Not watered yet'**
  String get notWateredYet;

  /// No description provided for @markAsWatered.
  ///
  /// In en, this message translates to:
  /// **'Mark as Watered'**
  String get markAsWatered;

  /// No description provided for @addNewPlant.
  ///
  /// In en, this message translates to:
  /// **'Add New Plant'**
  String get addNewPlant;

  /// No description provided for @addYourPlant.
  ///
  /// In en, this message translates to:
  /// **'Add Your Plant'**
  String get addYourPlant;

  /// No description provided for @addPlantDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the information about your new plant.'**
  String get addPlantDescription;

  /// No description provided for @takePlantPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Plant Photo'**
  String get takePlantPhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @savePlant.
  ///
  /// In en, this message translates to:
  /// **'Save Plant'**
  String get savePlant;

  /// No description provided for @photoAccessError.
  ///
  /// In en, this message translates to:
  /// **'Unable to access photos. Check your browser permissions. You can still add a plant without a photo.'**
  String get photoAccessError;

  /// No description provided for @apiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'API unavailable. Using local plant data.'**
  String get apiUnavailable;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Plants loaded. Server synchronization pending.'**
  String get syncPending;

  /// No description provided for @unableToSave.
  ///
  /// In en, this message translates to:
  /// **'Unable to save plant data.'**
  String get unableToSave;

  /// No description provided for @plantSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Plant added, but could not be saved.'**
  String get plantSaveFailed;

  /// No description provided for @wateringSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Watering updated, but could not be saved.'**
  String get wateringSaveFailed;

  /// No description provided for @wateringSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Watering saved locally. API unavailable.'**
  String get wateringSavedLocally;

  /// No description provided for @plantSavedToApi.
  ///
  /// In en, this message translates to:
  /// **'{name} saved to the local API!'**
  String plantSavedToApi(String name);

  /// No description provided for @plantSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'{name} saved locally. API unavailable.'**
  String plantSavedLocally(String name);

  /// No description provided for @plantWatered.
  ///
  /// In en, this message translates to:
  /// **'{name} watered and saved to API!'**
  String plantWatered(String name);

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Please enter {field}'**
  String requiredField(String field);

  /// No description provided for @waterInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Water today} =1{Water tomorrow} other{Water in {days} days}}'**
  String waterInDays(int days);

  /// No description provided for @wateringOverview.
  ///
  /// In en, this message translates to:
  /// **'Watering Overview'**
  String get wateringOverview;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get dueToday;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @notDue.
  ///
  /// In en, this message translates to:
  /// **'Not Due'**
  String get notDue;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
