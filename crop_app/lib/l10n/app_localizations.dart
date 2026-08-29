import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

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
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('mr'),
    Locale('ta'),
    Locale('te')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CropShield AI'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Detect Early. Treat Precisely. Farm Smarter.'**
  String get tagline;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @heatmap.
  ///
  /// In en, this message translates to:
  /// **'Heatmap'**
  String get heatmap;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @startDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Start Diagnosis'**
  String get startDiagnosis;

  /// No description provided for @scanCrop.
  ///
  /// In en, this message translates to:
  /// **'Scan Crop'**
  String get scanCrop;

  /// No description provided for @diagnoseDisease.
  ///
  /// In en, this message translates to:
  /// **'Diagnose disease'**
  String get diagnoseDisease;

  /// No description provided for @pastScans.
  ///
  /// In en, this message translates to:
  /// **'Past scans'**
  String get pastScans;

  /// No description provided for @nearbyOutbreaks.
  ///
  /// In en, this message translates to:
  /// **'Nearby outbreaks'**
  String get nearbyOutbreaks;

  /// No description provided for @myCrops.
  ///
  /// In en, this message translates to:
  /// **'My Crops'**
  String get myCrops;

  /// No description provided for @manageFields.
  ///
  /// In en, this message translates to:
  /// **'Manage fields'**
  String get manageFields;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @captureLeaf.
  ///
  /// In en, this message translates to:
  /// **'Capture Leaf'**
  String get captureLeaf;

  /// No description provided for @pointCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Point camera at the affected leaf.\nEnsure good lighting and fill the frame.'**
  String get pointCameraHint;

  /// No description provided for @analyzingImage.
  ///
  /// In en, this message translates to:
  /// **'Analyzing image...'**
  String get analyzingImage;

  /// No description provided for @runningOnDeviceAI.
  ///
  /// In en, this message translates to:
  /// **'Running on-device AI model'**
  String get runningOnDeviceAI;

  /// No description provided for @diagnosisResult.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis Result'**
  String get diagnosisResult;

  /// No description provided for @treatmentAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Treatment Advisory'**
  String get treatmentAdvisory;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @infectedArea.
  ///
  /// In en, this message translates to:
  /// **'Infected Area'**
  String get infectedArea;

  /// No description provided for @ofLeafSurface.
  ///
  /// In en, this message translates to:
  /// **'of leaf surface'**
  String get ofLeafSurface;

  /// No description provided for @aboutThisDisease.
  ///
  /// In en, this message translates to:
  /// **'About This Disease'**
  String get aboutThisDisease;

  /// No description provided for @viewTreatmentAdvisory.
  ///
  /// In en, this message translates to:
  /// **'View Treatment Advisory'**
  String get viewTreatmentAdvisory;

  /// No description provided for @newScan.
  ///
  /// In en, this message translates to:
  /// **'New Scan'**
  String get newScan;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @lowConfidenceWarning.
  ///
  /// In en, this message translates to:
  /// **'Low confidence result. Please retake the photo or consult a local expert.'**
  String get lowConfidenceWarning;

  /// No description provided for @diagnosisFailed.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis Failed'**
  String get diagnosisFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @recommendedTreatments.
  ///
  /// In en, this message translates to:
  /// **'Recommended Treatments'**
  String get recommendedTreatments;

  /// No description provided for @organicRemedies.
  ///
  /// In en, this message translates to:
  /// **'Organic Remedies'**
  String get organicRemedies;

  /// No description provided for @chemicalRemedies.
  ///
  /// In en, this message translates to:
  /// **'Chemical Remedies'**
  String get chemicalRemedies;

  /// No description provided for @dosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get dosage;

  /// No description provided for @applicationInstructions.
  ///
  /// In en, this message translates to:
  /// **'Application Instructions'**
  String get applicationInstructions;

  /// No description provided for @preventionTips.
  ///
  /// In en, this message translates to:
  /// **'Prevention Tips'**
  String get preventionTips;

  /// No description provided for @aiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is AI-assisted advice. Always confirm with your local agricultural expert or KVK before applying any treatment.'**
  String get aiDisclaimer;

  /// No description provided for @dosageCalculator.
  ///
  /// In en, this message translates to:
  /// **'Dosage Calculator'**
  String get dosageCalculator;

  /// No description provided for @enterFieldSize.
  ///
  /// In en, this message translates to:
  /// **'Enter Field Size'**
  String get enterFieldSize;

  /// No description provided for @fieldSize.
  ///
  /// In en, this message translates to:
  /// **'Field Size'**
  String get fieldSize;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @acres.
  ///
  /// In en, this message translates to:
  /// **'Acres'**
  String get acres;

  /// No description provided for @hectares.
  ///
  /// In en, this message translates to:
  /// **'Hectares'**
  String get hectares;

  /// No description provided for @sqMeters.
  ///
  /// In en, this message translates to:
  /// **'Sq. Meters'**
  String get sqMeters;

  /// No description provided for @calculateDosage.
  ///
  /// In en, this message translates to:
  /// **'Calculate Dosage'**
  String get calculateDosage;

  /// No description provided for @requiredDosage.
  ///
  /// In en, this message translates to:
  /// **'Required Dosage'**
  String get requiredDosage;

  /// No description provided for @mixWithWater.
  ///
  /// In en, this message translates to:
  /// **'Mix with appropriate amount of water as per instructions.'**
  String get mixWithWater;

  /// No description provided for @noRemediesFound.
  ///
  /// In en, this message translates to:
  /// **'No specific remedies found in database'**
  String get noRemediesFound;

  /// No description provided for @consultExpert.
  ///
  /// In en, this message translates to:
  /// **'Consult your local agricultural expert for advice.'**
  String get consultExpert;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @voiceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Voice Language'**
  String get voiceLanguage;

  /// No description provided for @display.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get display;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @useDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Use dark theme'**
  String get useDarkTheme;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get textSize;

  /// No description provided for @dataPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data & Privacy'**
  String get dataPrivacy;

  /// No description provided for @clearScanHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear Scan History'**
  String get clearScanHistory;

  /// No description provided for @removeAllSavedScans.
  ///
  /// In en, this message translates to:
  /// **'Remove all saved scans'**
  String get removeAllSavedScans;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineMode;

  /// No description provided for @alwaysEnabledForCoreFeatures.
  ///
  /// In en, this message translates to:
  /// **'Always enabled for core features'**
  String get alwaysEnabledForCoreFeatures;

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

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @howWeProtectYourData.
  ///
  /// In en, this message translates to:
  /// **'How we protect your data'**
  String get howWeProtectYourData;

  /// No description provided for @noScansYet.
  ///
  /// In en, this message translates to:
  /// **'No scans yet'**
  String get noScansYet;

  /// No description provided for @startScanningToSeeHistory.
  ///
  /// In en, this message translates to:
  /// **'Start scanning crops to see history'**
  String get startScanningToSeeHistory;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get clearHistory;

  /// No description provided for @clearHistoryConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all scan history? This action cannot be undone.'**
  String get clearHistoryConfirmation;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @diseaseHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Disease Heatmap'**
  String get diseaseHeatmap;

  /// No description provided for @heatmapComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Heatmap coming soon'**
  String get heatmapComingSoon;

  /// No description provided for @regionalOutbreaksWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Regional disease outbreaks will appear here'**
  String get regionalOutbreaksWillAppear;

  /// No description provided for @lowRisk.
  ///
  /// In en, this message translates to:
  /// **'Low Risk'**
  String get lowRisk;

  /// No description provided for @mediumRisk.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get mediumRisk;

  /// No description provided for @highRisk.
  ///
  /// In en, this message translates to:
  /// **'High Risk'**
  String get highRisk;

  /// No description provided for @voiceGuidance.
  ///
  /// In en, this message translates to:
  /// **'Voice Guidance'**
  String get voiceGuidance;

  /// No description provided for @playVoice.
  ///
  /// In en, this message translates to:
  /// **'Play Voice'**
  String get playVoice;

  /// No description provided for @stopVoice.
  ///
  /// In en, this message translates to:
  /// **'Stop Voice'**
  String get stopVoice;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get listening;

  /// No description provided for @tapToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap to speak'**
  String get tapToSpeak;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @bengali.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get bengali;

  /// No description provided for @telugu.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get telugu;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get tamil;

  /// No description provided for @marathi.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get marathi;

  /// No description provided for @gujarati.
  ///
  /// In en, this message translates to:
  /// **'Gujarati'**
  String get gujarati;

  /// No description provided for @kannada.
  ///
  /// In en, this message translates to:
  /// **'Kannada'**
  String get kannada;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'bn',
        'en',
        'gu',
        'hi',
        'kn',
        'mr',
        'ta',
        'te'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'mr':
      return AppLocalizationsMr();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
