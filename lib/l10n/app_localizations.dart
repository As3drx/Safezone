import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @changeToArablic.
  ///
  /// In en, this message translates to:
  /// **'Change to Arabic'**
  String get changeToArablic;

  /// No description provided for @changeToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Change to English'**
  String get changeToEnglish;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Hello World!'**
  String get welcomeMessage;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @profileInformation.
  ///
  /// In en, this message translates to:
  /// **'Profile Information'**
  String get profileInformation;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @criticalSafetyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Critical Safety Alerts'**
  String get criticalSafetyAlerts;

  /// No description provided for @communityUpdates.
  ///
  /// In en, this message translates to:
  /// **'Community Updates'**
  String get communityUpdates;

  /// No description provided for @reportStatusUpdates.
  ///
  /// In en, this message translates to:
  /// **'Report Status Updates'**
  String get reportStatusUpdates;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @aboutSafeZone.
  ///
  /// In en, this message translates to:
  /// **'About SafeZone'**
  String get aboutSafeZone;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'Share Message'**
  String get shareMessage;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @shareHint.
  ///
  /// In en, this message translates to:
  /// **'Share safety updates, warnings, or ask for help...'**
  String get shareHint;

  /// No description provided for @locationOptional.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get locationOptional;

  /// No description provided for @sharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing...'**
  String get sharing;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages'**
  String get noMessages;

  /// No description provided for @dangerMap.
  ///
  /// In en, this message translates to:
  /// **'Danger Map'**
  String get dangerMap;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @criticalHigh.
  ///
  /// In en, this message translates to:
  /// **'Critical/High'**
  String get criticalHigh;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @noReportsYet.
  ///
  /// In en, this message translates to:
  /// **'No reports'**
  String get noReportsYet;

  /// No description provided for @goToMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Go to my location'**
  String get goToMyLocation;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @useThisLocation.
  ///
  /// In en, this message translates to:
  /// **'Use This Location'**
  String get useThisLocation;

  /// No description provided for @reportDanger.
  ///
  /// In en, this message translates to:
  /// **'Report Danger'**
  String get reportDanger;

  /// No description provided for @reportDangerousArea.
  ///
  /// In en, this message translates to:
  /// **'Report Dangerous Area'**
  String get reportDangerousArea;

  /// No description provided for @helpKeepCommunitySafe.
  ///
  /// In en, this message translates to:
  /// **'Help keep your community safe'**
  String get helpKeepCommunitySafe;

  /// No description provided for @typeOfThreat.
  ///
  /// In en, this message translates to:
  /// **'Type of Threat *'**
  String get typeOfThreat;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @locationDescription.
  ///
  /// In en, this message translates to:
  /// **'Location Description *'**
  String get locationDescription;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Near the old bridge, 500m from Main Street'**
  String get locationHint;

  /// No description provided for @gpsCoordinates.
  ///
  /// In en, this message translates to:
  /// **'GPS Coordinates'**
  String get gpsCoordinates;

  /// No description provided for @gpsCoordinatesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap location button to get coordinates'**
  String get gpsCoordinatesHint;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get pickOnMap;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description *'**
  String get description;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Provide details: what you observed, size, condition, markings, etc.'**
  String get descriptionHint;

  /// No description provided for @additionalRiskFactors.
  ///
  /// In en, this message translates to:
  /// **'Additional Risk Factors'**
  String get additionalRiskFactors;

  /// No description provided for @nearPeople.
  ///
  /// In en, this message translates to:
  /// **'Near people/residential area'**
  String get nearPeople;

  /// No description provided for @nearSchool.
  ///
  /// In en, this message translates to:
  /// **'Near a school/hospital'**
  String get nearSchool;

  /// No description provided for @deviceVisible.
  ///
  /// In en, this message translates to:
  /// **'Device is visible/exposed'**
  String get deviceVisible;

  /// No description provided for @multipleDevices.
  ///
  /// In en, this message translates to:
  /// **'Multiple devices (several pieces)'**
  String get multipleDevices;

  /// No description provided for @suspiciousComponents.
  ///
  /// In en, this message translates to:
  /// **'Suspicious components'**
  String get suspiciousComponents;

  /// No description provided for @photosOptional.
  ///
  /// In en, this message translates to:
  /// **'Photos (Optional, max 5)'**
  String get photosOptional;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @addPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Tap buttons above to add photos'**
  String get addPhotosHint;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get submitReport;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submitting;

  /// No description provided for @landmine.
  ///
  /// In en, this message translates to:
  /// **'Landmine'**
  String get landmine;

  /// No description provided for @unexplodedOrdnance.
  ///
  /// In en, this message translates to:
  /// **'Unexploded Ordnance'**
  String get unexplodedOrdnance;

  /// No description provided for @humanRemains.
  ///
  /// In en, this message translates to:
  /// **'Human Remains'**
  String get humanRemains;

  /// No description provided for @abandonedMilitaryEquipment.
  ///
  /// In en, this message translates to:
  /// **'Abandoned Military Equipment'**
  String get abandonedMilitaryEquipment;

  /// No description provided for @damagedInfrastructure.
  ///
  /// In en, this message translates to:
  /// **'Damaged Infrastructure'**
  String get damagedInfrastructure;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @welcomeToSafeZone.
  ///
  /// In en, this message translates to:
  /// **'Welcome to SafeZone'**
  String get welcomeToSafeZone;

  /// No description provided for @usernameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Username or Email'**
  String get usernameOrEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @thisFieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get thisFieldIsRequired;

  /// No description provided for @dontHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Create one'**
  String get dontHaveAnAccount;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get createNewAccount;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @phoneNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (Optional)'**
  String get phoneNumberOptional;

  /// No description provided for @passwordMinChars.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinChars;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @reportSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Report Sent Successfully'**
  String get reportSentSuccessfully;

  /// No description provided for @submissionFailed.
  ///
  /// In en, this message translates to:
  /// **'Submission failed'**
  String get submissionFailed;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
