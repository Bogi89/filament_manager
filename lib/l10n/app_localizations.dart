import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en')
  ];

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @filament.
  ///
  /// In en, this message translates to:
  /// **'Filament'**
  String get filament;

  /// No description provided for @filaments.
  ///
  /// In en, this message translates to:
  /// **'Filaments'**
  String get filaments;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get cost;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @design.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get design;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @critical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get critical;

  /// No description provided for @criticalFilaments.
  ///
  /// In en, this message translates to:
  /// **'{count} critical filament(s)'**
  String criticalFilaments(int count);

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @searchFilament.
  ///
  /// In en, this message translates to:
  /// **'Search filament...'**
  String get searchFilament;

  /// No description provided for @manufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get manufacturer;

  /// No description provided for @material.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get material;

  /// No description provided for @editFilament.
  ///
  /// In en, this message translates to:
  /// **'Edit filament'**
  String get editFilament;

  /// No description provided for @variant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get variant;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @diameter.
  ///
  /// In en, this message translates to:
  /// **'Diameter'**
  String get diameter;

  /// No description provided for @materialDensity.
  ///
  /// In en, this message translates to:
  /// **'Material density (g/cm³)'**
  String get materialDensity;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @colorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// No description provided for @colorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorWhite;

  /// No description provided for @colorGray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get colorGray;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorBrown;

  /// No description provided for @colorTurquoise.
  ///
  /// In en, this message translates to:
  /// **'Turquoise'**
  String get colorTurquoise;

  /// No description provided for @colorGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colorGold;

  /// No description provided for @colorSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get colorSilver;

  /// No description provided for @colorBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get colorBronze;

  /// No description provided for @colorCopper.
  ///
  /// In en, this message translates to:
  /// **'Copper'**
  String get colorCopper;

  /// No description provided for @colorBeige.
  ///
  /// In en, this message translates to:
  /// **'Beige'**
  String get colorBeige;

  /// No description provided for @colorCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get colorCream;

  /// No description provided for @colorCyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get colorCyan;

  /// No description provided for @colorMagenta.
  ///
  /// In en, this message translates to:
  /// **'Magenta'**
  String get colorMagenta;

  /// No description provided for @colorAnthracite.
  ///
  /// In en, this message translates to:
  /// **'Anthracite'**
  String get colorAnthracite;

  /// No description provided for @colorGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get colorGraphite;

  /// No description provided for @colorKhaki.
  ///
  /// In en, this message translates to:
  /// **'Khaki'**
  String get colorKhaki;

  /// No description provided for @colorOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get colorOlive;

  /// No description provided for @colorLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get colorLime;

  /// No description provided for @colorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorTeal;

  /// No description provided for @colorBurgundy.
  ///
  /// In en, this message translates to:
  /// **'Burgundy'**
  String get colorBurgundy;

  /// No description provided for @colorTerracotta.
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get colorTerracotta;

  /// No description provided for @colorPeach.
  ///
  /// In en, this message translates to:
  /// **'Peach'**
  String get colorPeach;

  /// No description provided for @colorApricot.
  ///
  /// In en, this message translates to:
  /// **'Apricot'**
  String get colorApricot;

  /// No description provided for @colorLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get colorLavender;

  /// No description provided for @colorClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get colorClear;

  /// No description provided for @colorTransparent.
  ///
  /// In en, this message translates to:
  /// **'Transparent'**
  String get colorTransparent;

  /// No description provided for @colorNatural.
  ///
  /// In en, this message translates to:
  /// **'Natural'**
  String get colorNatural;

  /// No description provided for @colorDarkBlue.
  ///
  /// In en, this message translates to:
  /// **'Dark Blue'**
  String get colorDarkBlue;

  /// No description provided for @colorLightBlue.
  ///
  /// In en, this message translates to:
  /// **'Light Blue'**
  String get colorLightBlue;

  /// No description provided for @colorDarkGreen.
  ///
  /// In en, this message translates to:
  /// **'Dark Green'**
  String get colorDarkGreen;

  /// No description provided for @colorLightGreen.
  ///
  /// In en, this message translates to:
  /// **'Light Green'**
  String get colorLightGreen;

  /// No description provided for @colorDarkRed.
  ///
  /// In en, this message translates to:
  /// **'Dark Red'**
  String get colorDarkRed;

  /// No description provided for @colorLightRed.
  ///
  /// In en, this message translates to:
  /// **'Light Red'**
  String get colorLightRed;

  /// No description provided for @colorDarkGray.
  ///
  /// In en, this message translates to:
  /// **'Dark Gray'**
  String get colorDarkGray;

  /// No description provided for @colorLightGray.
  ///
  /// In en, this message translates to:
  /// **'Light Gray'**
  String get colorLightGray;

  /// No description provided for @colorDarkBrown.
  ///
  /// In en, this message translates to:
  /// **'Dark Brown'**
  String get colorDarkBrown;

  /// No description provided for @colorLightBrown.
  ///
  /// In en, this message translates to:
  /// **'Light Brown'**
  String get colorLightBrown;

  /// No description provided for @colorDarkOrange.
  ///
  /// In en, this message translates to:
  /// **'Dark Orange'**
  String get colorDarkOrange;

  /// No description provided for @colorLightOrange.
  ///
  /// In en, this message translates to:
  /// **'Light Orange'**
  String get colorLightOrange;

  /// No description provided for @remainingWeight.
  ///
  /// In en, this message translates to:
  /// **'Remaining weight'**
  String get remainingWeight;

  /// No description provided for @editRemainingWeight.
  ///
  /// In en, this message translates to:
  /// **'Edit remaining weight'**
  String get editRemainingWeight;

  /// No description provided for @remainingWeightGrams.
  ///
  /// In en, this message translates to:
  /// **'Remaining weight (g)'**
  String get remainingWeightGrams;

  /// No description provided for @spools.
  ///
  /// In en, this message translates to:
  /// **'Spools'**
  String get spools;

  /// No description provided for @storageLocation.
  ///
  /// In en, this message translates to:
  /// **'Storage location'**
  String get storageLocation;

  /// No description provided for @storagePosition.
  ///
  /// In en, this message translates to:
  /// **'Position / compartment'**
  String get storagePosition;

  /// No description provided for @storagePlaceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} storage locations'**
  String storagePlaceCount(int count);

  /// No description provided for @spool.
  ///
  /// In en, this message translates to:
  /// **'Spool'**
  String get spool;

  /// No description provided for @editSpool.
  ///
  /// In en, this message translates to:
  /// **'Edit spool'**
  String get editSpool;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @deleteLastSpool.
  ///
  /// In en, this message translates to:
  /// **'Delete last spool'**
  String get deleteLastSpool;

  /// No description provided for @deleteSpool.
  ///
  /// In en, this message translates to:
  /// **'Delete spool'**
  String get deleteSpool;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deletePrintJob.
  ///
  /// In en, this message translates to:
  /// **'Delete print job'**
  String get deletePrintJob;

  /// No description provided for @deletePrintJobConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to delete this print job?'**
  String get deletePrintJobConfirm;

  /// No description provided for @insufficientFilamentStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough filament stock for this change.'**
  String get insufficientFilamentStock;

  /// No description provided for @newSpool.
  ///
  /// In en, this message translates to:
  /// **'New spool'**
  String get newSpool;

  /// No description provided for @addSpool.
  ///
  /// In en, this message translates to:
  /// **'Add spool'**
  String get addSpool;

  /// No description provided for @selectMaterial.
  ///
  /// In en, this message translates to:
  /// **'Select material'**
  String get selectMaterial;

  /// No description provided for @nozzle.
  ///
  /// In en, this message translates to:
  /// **'Nozzle'**
  String get nozzle;

  /// No description provided for @bed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get bed;

  /// No description provided for @spoolNumber.
  ///
  /// In en, this message translates to:
  /// **'Spool {number}'**
  String spoolNumber(int number);

  /// No description provided for @remainingWeightOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{remainingWeight} g of {totalWeight} g'**
  String remainingWeightOfTotal(int remainingWeight, int totalWeight);

  /// No description provided for @deleteAndRemoveFilament.
  ///
  /// In en, this message translates to:
  /// **'Delete & remove filament'**
  String get deleteAndRemoveFilament;

  /// No description provided for @deleteFilamentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete filament?'**
  String get deleteFilamentTitle;

  /// No description provided for @deleteFilamentConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to delete this filament?'**
  String get deleteFilamentConfirmation;

  /// No description provided for @deleteLastSpoolWarning.
  ///
  /// In en, this message translates to:
  /// **'This filament will no longer contain any spools.\n\nDelete filament completely?'**
  String get deleteLastSpoolWarning;

  /// No description provided for @deleteSpoolConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete spool {number}?'**
  String deleteSpoolConfirmation(int number);

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @sortByMaterial.
  ///
  /// In en, this message translates to:
  /// **'By material'**
  String get sortByMaterial;

  /// No description provided for @sortByRemainingWeight.
  ///
  /// In en, this message translates to:
  /// **'By remaining weight'**
  String get sortByRemainingWeight;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get sortByName;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @warningFilament.
  ///
  /// In en, this message translates to:
  /// **'Filament Monitoring'**
  String get warningFilament;

  /// No description provided for @warningBelow.
  ///
  /// In en, this message translates to:
  /// **'Warning below {percent}%'**
  String warningBelow(String percent);

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get backupExport;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get backupImport;

  /// No description provided for @backupSaveDialog.
  ///
  /// In en, this message translates to:
  /// **'Save Backup'**
  String get backupSaveDialog;

  /// No description provided for @backupCreated.
  ///
  /// In en, this message translates to:
  /// **'Backup created'**
  String get backupCreated;

  /// No description provided for @backupLoaded.
  ///
  /// In en, this message translates to:
  /// **'Backup loaded successfully'**
  String get backupLoaded;

  /// No description provided for @backupLoadError.
  ///
  /// In en, this message translates to:
  /// **'Error loading backup'**
  String get backupLoadError;

  /// No description provided for @backupDescription.
  ///
  /// In en, this message translates to:
  /// **'Exports and imports filaments and print jobs.'**
  String get backupDescription;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @errorReportSubject.
  ///
  /// In en, this message translates to:
  /// **'Error Report FilaLog'**
  String get errorReportSubject;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// No description provided for @reportError.
  ///
  /// In en, this message translates to:
  /// **'Report an error'**
  String get reportError;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get rateApp;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @contactSubject.
  ///
  /// In en, this message translates to:
  /// **'Support FilaLog'**
  String get contactSubject;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @firstSteps.
  ///
  /// In en, this message translates to:
  /// **'Getting Started'**
  String get firstSteps;

  /// No description provided for @addFilament.
  ///
  /// In en, this message translates to:
  /// **'Add Filament'**
  String get addFilament;

  /// No description provided for @createPrintJob.
  ///
  /// In en, this message translates to:
  /// **'Create Print Job'**
  String get createPrintJob;

  /// No description provided for @understandStatistics.
  ///
  /// In en, this message translates to:
  /// **'Understanding Statistics'**
  String get understandStatistics;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupAndRestore;

  /// No description provided for @helpFirstStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting Started'**
  String get helpFirstStepsTitle;

  /// No description provided for @helpFirstStepsIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Welcome to FilaLog. This guide will help you get started and explains the most important features of the app.'**
  String get helpFirstStepsIntroduction;

  /// No description provided for @helpFirstStepsFilamentTitle.
  ///
  /// In en, this message translates to:
  /// **'1. Add Filament'**
  String get helpFirstStepsFilamentTitle;

  /// No description provided for @helpFirstStepsFilamentContent.
  ///
  /// In en, this message translates to:
  /// **'First, add your first filament. All other features are based on your filament inventory.'**
  String get helpFirstStepsFilamentContent;

  /// No description provided for @helpFirstStepsPrintTitle.
  ///
  /// In en, this message translates to:
  /// **'2. Create a Print Job'**
  String get helpFirstStepsPrintTitle;

  /// No description provided for @helpFirstStepsPrintContent.
  ///
  /// In en, this message translates to:
  /// **'Next, create a print job. Filament consumption is calculated automatically and deducted from your inventory.'**
  String get helpFirstStepsPrintContent;

  /// No description provided for @helpFirstStepsStatisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'3. Use Statistics'**
  String get helpFirstStepsStatisticsTitle;

  /// No description provided for @helpFirstStepsStatisticsContent.
  ///
  /// In en, this message translates to:
  /// **'The statistics section gives you an overview of your consumption, costs, and print history.'**
  String get helpFirstStepsStatisticsContent;

  /// No description provided for @helpFirstStepsBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'4. Create a Backup'**
  String get helpFirstStepsBackupTitle;

  /// No description provided for @helpFirstStepsBackupContent.
  ///
  /// In en, this message translates to:
  /// **'Create regular backups of your data so that your filament inventory and print history are always protected.'**
  String get helpFirstStepsBackupContent;

  /// No description provided for @helpFirstStepsTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: Start with a few filaments. This helps you get familiar with the app quickly and keeps everything easy to manage.'**
  String get helpFirstStepsTip;

  /// No description provided for @helpAddFilamentTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Filament'**
  String get helpAddFilamentTitle;

  /// No description provided for @helpAddFilamentIntroduction.
  ///
  /// In en, this message translates to:
  /// **'This page explains how to add a new filament correctly and which information is required.'**
  String get helpAddFilamentIntroduction;

  /// No description provided for @helpAddFilamentNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a New Filament'**
  String get helpAddFilamentNewTitle;

  /// No description provided for @helpAddFilamentNewContent.
  ///
  /// In en, this message translates to:
  /// **'Open the filament section and tap the button to add a new filament.'**
  String get helpAddFilamentNewContent;

  /// No description provided for @helpAddFilamentSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Filament'**
  String get helpAddFilamentSelectTitle;

  /// No description provided for @helpAddFilamentSelectContent.
  ///
  /// In en, this message translates to:
  /// **'Select the manufacturer, material, variant, and color. Many values are automatically filled in from the filament catalog.'**
  String get helpAddFilamentSelectContent;

  /// No description provided for @helpAddFilamentSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Print Settings'**
  String get helpAddFilamentSettingsTitle;

  /// No description provided for @helpAddFilamentSettingsContent.
  ///
  /// In en, this message translates to:
  /// **'Check the diameter as well as nozzle and bed temperature. These values are automatically suggested based on the material.'**
  String get helpAddFilamentSettingsContent;

  /// No description provided for @helpAddFilamentStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock and Costs'**
  String get helpAddFilamentStockTitle;

  /// No description provided for @helpAddFilamentStockContent.
  ///
  /// In en, this message translates to:
  /// **'Set the spool weight, current stock, and purchase price. These details are later used for cost calculation and inventory management.'**
  String get helpAddFilamentStockContent;

  /// No description provided for @helpAddFilamentTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: Use the integrated filament catalog whenever possible. This automatically fills in many fields and helps prevent input errors.'**
  String get helpAddFilamentTip;

  /// No description provided for @helpPrintJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a Print Job'**
  String get helpPrintJobTitle;

  /// No description provided for @helpPrintJobIntroduction.
  ///
  /// In en, this message translates to:
  /// **'A print job allows you to document your prints while filament consumption is calculated automatically.'**
  String get helpPrintJobIntroduction;

  /// No description provided for @helpPrintJobNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a New Print Job'**
  String get helpPrintJobNewTitle;

  /// No description provided for @helpPrintJobNewContent.
  ///
  /// In en, this message translates to:
  /// **'Open the \"History\" section and create a new print job.'**
  String get helpPrintJobNewContent;

  /// No description provided for @helpPrintJobFilamentTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Filament'**
  String get helpPrintJobFilamentTitle;

  /// No description provided for @helpPrintJobFilamentContent.
  ///
  /// In en, this message translates to:
  /// **'Select the filament used from your inventory. Only available filaments can be used.'**
  String get helpPrintJobFilamentContent;

  /// No description provided for @helpPrintJobUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Consumption'**
  String get helpPrintJobUsageTitle;

  /// No description provided for @helpPrintJobUsageContent.
  ///
  /// In en, this message translates to:
  /// **'Enter how many grams of filament were used. The inventory will then be updated automatically.'**
  String get helpPrintJobUsageContent;

  /// No description provided for @helpPrintJobInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Print Information'**
  String get helpPrintJobInfoTitle;

  /// No description provided for @helpPrintJobInfoContent.
  ///
  /// In en, this message translates to:
  /// **'Optionally, you can save the print duration, printer, notes, or other information to keep track of your prints later.'**
  String get helpPrintJobInfoContent;

  /// No description provided for @helpPrintJobTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: Enter your print jobs as soon as possible after printing. This keeps your inventory and statistics up to date.'**
  String get helpPrintJobTip;

  /// No description provided for @helpStatisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Understanding Statistics'**
  String get helpStatisticsTitle;

  /// No description provided for @helpStatisticsIntroduction.
  ///
  /// In en, this message translates to:
  /// **'The statistics show you an overview of your filament consumption, your print jobs, and the resulting costs.'**
  String get helpStatisticsIntroduction;

  /// No description provided for @helpStatisticsUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Consumption'**
  String get helpStatisticsUsageTitle;

  /// No description provided for @helpStatisticsUsageContent.
  ///
  /// In en, this message translates to:
  /// **'Here you can see how much filament has been used in total and which materials are used most frequently.'**
  String get helpStatisticsUsageContent;

  /// No description provided for @helpStatisticsCostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get helpStatisticsCostsTitle;

  /// No description provided for @helpStatisticsCostsContent.
  ///
  /// In en, this message translates to:
  /// **'The cost overview calculates your material costs based on the stored filament price and actual consumption.'**
  String get helpStatisticsCostsContent;

  /// No description provided for @helpStatisticsHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Print History'**
  String get helpStatisticsHistoryTitle;

  /// No description provided for @helpStatisticsHistoryContent.
  ///
  /// In en, this message translates to:
  /// **'All completed print jobs are automatically included in your statistics.'**
  String get helpStatisticsHistoryContent;

  /// No description provided for @helpStatisticsAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get helpStatisticsAnalysisTitle;

  /// No description provided for @helpStatisticsAnalysisContent.
  ///
  /// In en, this message translates to:
  /// **'Use the charts and overviews to analyze consumption, costs, and material usage over time.'**
  String get helpStatisticsAnalysisContent;

  /// No description provided for @helpStatisticsTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: The more complete your print jobs are, the more accurate your statistics will be.'**
  String get helpStatisticsTip;

  /// No description provided for @helpBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get helpBackupTitle;

  /// No description provided for @helpBackupIntroduction.
  ///
  /// In en, this message translates to:
  /// **'With a backup, you can save your filaments, print jobs, and settings and restore them later.'**
  String get helpBackupIntroduction;

  /// No description provided for @helpBackupCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a Backup'**
  String get helpBackupCreateTitle;

  /// No description provided for @helpBackupCreateContent.
  ///
  /// In en, this message translates to:
  /// **'Create regular backups of your data to prevent any information from being lost.'**
  String get helpBackupCreateContent;

  /// No description provided for @helpBackupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore a Backup'**
  String get helpBackupRestoreTitle;

  /// No description provided for @helpBackupRestoreContent.
  ///
  /// In en, this message translates to:
  /// **'Select a previously created backup file to restore your data in FilaLog.'**
  String get helpBackupRestoreContent;

  /// No description provided for @helpBackupFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup File'**
  String get helpBackupFileTitle;

  /// No description provided for @helpBackupFileContent.
  ///
  /// In en, this message translates to:
  /// **'Keep your backup files in a safe place, such as a cloud service or an external storage device.'**
  String get helpBackupFileContent;

  /// No description provided for @helpBackupRegularTitle.
  ///
  /// In en, this message translates to:
  /// **'Back Up Regularly'**
  String get helpBackupRegularTitle;

  /// No description provided for @helpBackupRegularContent.
  ///
  /// In en, this message translates to:
  /// **'Create an up-to-date backup especially before making major changes or updating the app.'**
  String get helpBackupRegularContent;

  /// No description provided for @helpBackupTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: With regular backups, you can restore your data at any time without any problems.'**
  String get helpBackupTip;

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s New'**
  String get whatsNew;

  /// No description provided for @version12.
  ///
  /// In en, this message translates to:
  /// **'Version 1.2'**
  String get version12;

  /// No description provided for @version12Description.
  ///
  /// In en, this message translates to:
  /// **'New features and improvements'**
  String get version12Description;

  /// No description provided for @whatsNewVersion120.
  ///
  /// In en, this message translates to:
  /// **'Version 1.2.0'**
  String get whatsNewVersion120;

  /// No description provided for @whatsNewVersion120Content.
  ///
  /// In en, this message translates to:
  /// **'• Filament density is automatically loaded from the catalog and can be adjusted manually\n• Enhanced print cost calculator with additional cost options\n• Add multiple spools with individual weights and prices when creating a filament\n• Select a specific spool for print jobs when multiple spools are available\n• Filament and spool counts are displayed separately\n• Improved color display in the print cost calculator\n• Technical optimizations and improved Android compatibility'**
  String get whatsNewVersion120Content;

  /// No description provided for @version11.
  ///
  /// In en, this message translates to:
  /// **'Version 1.1'**
  String get version11;

  /// No description provided for @version11Description.
  ///
  /// In en, this message translates to:
  /// **'New features and improvements'**
  String get version11Description;

  /// No description provided for @whatsNewVersion111.
  ///
  /// In en, this message translates to:
  /// **'Version 1.1.1'**
  String get whatsNewVersion111;

  /// No description provided for @whatsNewVersion111Content.
  ///
  /// In en, this message translates to:
  /// **'• Storage locations are now fully displayed in the filament overview\n• Improved display of storage locations for individual spools\n• Minor improvements to filament management'**
  String get whatsNewVersion111Content;

  /// No description provided for @whatsNewVersion110.
  ///
  /// In en, this message translates to:
  /// **'Version 1.1.0'**
  String get whatsNewVersion110;

  /// No description provided for @whatsNewVersion110Content.
  ///
  /// In en, this message translates to:
  /// **'• New filament materials and matching spool images\n• Improved automatic temperature recommendations\n• Add and edit filament storage locations\n• Improved filament management and color display\n• Updated filament catalog with corrected color codes\n• Bug fixes and stability improvements'**
  String get whatsNewVersion110Content;

  /// No description provided for @version10.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0'**
  String get version10;

  /// No description provided for @firstOfficialRelease.
  ///
  /// In en, this message translates to:
  /// **'First Official Release'**
  String get firstOfficialRelease;

  /// No description provided for @versionHistory.
  ///
  /// In en, this message translates to:
  /// **'Version History'**
  String get versionHistory;

  /// No description provided for @whatsNewIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Here you can find the new features and improvements introduced in each version of FilaLog.'**
  String get whatsNewIntroduction;

  /// No description provided for @whatsNewVersion100.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get whatsNewVersion100;

  /// No description provided for @whatsNewVersion100Content.
  ///
  /// In en, this message translates to:
  /// **'• First official release\n• Filament management\n• Print history\n• Cost calculation\n• Statistics\n• Backup & Restore\n• User account\n• Guest mode\n• Help section\n• Legal information'**
  String get whatsNewVersion100Content;

  /// No description provided for @whatsNewTip.
  ///
  /// In en, this message translates to:
  /// **'New features will be added here after each update, so you can always keep track of all changes.'**
  String get whatsNewTip;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// No description provided for @legalLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get legalLastUpdated;

  /// No description provided for @legalLastUpdatedValue.
  ///
  /// In en, this message translates to:
  /// **'August 2026'**
  String get legalLastUpdatedValue;

  /// No description provided for @legalAllRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'All rights reserved.'**
  String get legalAllRightsReserved;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyUpdated.
  ///
  /// In en, this message translates to:
  /// **'August 2026'**
  String get privacyPolicyUpdated;

  /// No description provided for @privacyPolicyResponsible.
  ///
  /// In en, this message translates to:
  /// **'Data Controller'**
  String get privacyPolicyResponsible;

  /// No description provided for @privacyPolicyResponsibleLabel.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get privacyPolicyResponsibleLabel;

  /// No description provided for @privacyPolicyResponsibleName.
  ///
  /// In en, this message translates to:
  /// **'Robin Pniok'**
  String get privacyPolicyResponsibleName;

  /// No description provided for @privacyPolicyContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyPolicyContact;

  /// No description provided for @privacyPolicyContactMissing.
  ///
  /// In en, this message translates to:
  /// **'Diebesweg 8b\n58507 Lüdenscheid\nGermany\nEmail: support@filalog.de'**
  String get privacyPolicyContactMissing;

  /// No description provided for @privacyPolicyStoredDataTitle.
  ///
  /// In en, this message translates to:
  /// **'What data is stored?'**
  String get privacyPolicyStoredDataTitle;

  /// No description provided for @privacyPolicyLocalDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Locally stored data'**
  String get privacyPolicyLocalDataTitle;

  /// No description provided for @privacyPolicyLocalDataContent.
  ///
  /// In en, this message translates to:
  /// **'Filaments, print jobs, settings, and statistics are stored locally on your device.'**
  String get privacyPolicyLocalDataContent;

  /// No description provided for @privacyPolicyNoSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'No data sharing'**
  String get privacyPolicyNoSharingTitle;

  /// No description provided for @privacyPolicyNoSharingContent.
  ///
  /// In en, this message translates to:
  /// **'No personal data is shared with third parties unless this is required for the use of the app.'**
  String get privacyPolicyNoSharingContent;

  /// No description provided for @privacyPolicyAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode & User Account'**
  String get privacyPolicyAccountTitle;

  /// No description provided for @privacyPolicyGuestModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get privacyPolicyGuestModeTitle;

  /// No description provided for @privacyPolicyGuestModeContent.
  ///
  /// In en, this message translates to:
  /// **'The app can be used in guest mode without registration. The data remains stored exclusively on the device.'**
  String get privacyPolicyGuestModeContent;

  /// No description provided for @privacyPolicyUserAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'User Account'**
  String get privacyPolicyUserAccountTitle;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @termsOfServiceScope.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get termsOfServiceScope;

  /// No description provided for @termsOfServiceAppUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Use of the App'**
  String get termsOfServiceAppUsageTitle;

  /// No description provided for @termsOfServiceAppUsageContent.
  ///
  /// In en, this message translates to:
  /// **'These Terms of Service apply to the use of FilaLog on all supported platforms.'**
  String get termsOfServiceAppUsageContent;

  /// No description provided for @termsOfServiceAgreementTitle.
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get termsOfServiceAgreementTitle;

  /// No description provided for @termsOfServiceAgreementContent.
  ///
  /// In en, this message translates to:
  /// **'By using the app, you agree to these Terms of Service.'**
  String get termsOfServiceAgreementContent;

  /// No description provided for @termsOfServiceUserObligations.
  ///
  /// In en, this message translates to:
  /// **'User Obligations'**
  String get termsOfServiceUserObligations;

  /// No description provided for @termsOfServiceResponsibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Responsibility'**
  String get termsOfServiceResponsibilityTitle;

  /// No description provided for @termsOfServiceResponsibilityContent.
  ///
  /// In en, this message translates to:
  /// **'The user is responsible for the data they enter into the app.'**
  String get termsOfServiceResponsibilityContent;

  /// No description provided for @termsOfServiceMisuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Misuse'**
  String get termsOfServiceMisuseTitle;

  /// No description provided for @termsOfServiceMisuseContent.
  ///
  /// In en, this message translates to:
  /// **'The app must not be misused or used to carry out unlawful activities.'**
  String get termsOfServiceMisuseContent;

  /// No description provided for @termsOfServiceLicensesRights.
  ///
  /// In en, this message translates to:
  /// **'Licenses & Usage Rights'**
  String get termsOfServiceLicensesRights;

  /// No description provided for @termsOfServiceCopyrightTitle.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get termsOfServiceCopyrightTitle;

  /// No description provided for @termsOfServiceCopyrightContent.
  ///
  /// In en, this message translates to:
  /// **'All rights to the app, its design, and its content remain with the developer.'**
  String get termsOfServiceCopyrightContent;

  /// No description provided for @termsOfServiceNoDistributionTitle.
  ///
  /// In en, this message translates to:
  /// **'No Distribution'**
  String get termsOfServiceNoDistributionTitle;

  /// No description provided for @termsOfServiceNoDistributionContent.
  ///
  /// In en, this message translates to:
  /// **'The app may not be copied, modified, or redistributed without express permission, unless permitted by law.'**
  String get termsOfServiceNoDistributionContent;

  /// No description provided for @termsOfServiceChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get termsOfServiceChanges;

  /// No description provided for @termsOfServiceUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates to the Terms'**
  String get termsOfServiceUpdatesTitle;

  /// No description provided for @termsOfServiceUpdatesContent.
  ///
  /// In en, this message translates to:
  /// **'The Terms of Service may be updated when new features are introduced or when required by changes in applicable law.'**
  String get termsOfServiceUpdatesContent;

  /// No description provided for @termsOfServiceFinalProvisions.
  ///
  /// In en, this message translates to:
  /// **'Final Provisions'**
  String get termsOfServiceFinalProvisions;

  /// No description provided for @termsOfServiceApplicableLawTitle.
  ///
  /// In en, this message translates to:
  /// **'Applicable Law'**
  String get termsOfServiceApplicableLawTitle;

  /// No description provided for @termsOfServiceApplicableLawContent.
  ///
  /// In en, this message translates to:
  /// **'The applicable law at the provider\'s place of business shall apply, to the extent permitted by law.'**
  String get termsOfServiceApplicableLawContent;

  /// No description provided for @privacyPolicyUserAccountContent.
  ///
  /// In en, this message translates to:
  /// **'When using a user account, data is synchronized across supported devices via the cloud.'**
  String get privacyPolicyUserAccountContent;

  /// No description provided for @privacyPolicyRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Rights'**
  String get privacyPolicyRightsTitle;

  /// No description provided for @privacyPolicyRightsLabel.
  ///
  /// In en, this message translates to:
  /// **'Data Protection Rights'**
  String get privacyPolicyRightsLabel;

  /// No description provided for @privacyPolicyRightsContent.
  ///
  /// In en, this message translates to:
  /// **'You have the right to access, correct, delete, and restrict the processing of your personal data within the scope of applicable data protection laws.'**
  String get privacyPolicyRightsContent;

  /// No description provided for @privacyPolicyQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions About Data Protection'**
  String get privacyPolicyQuestionsTitle;

  /// No description provided for @privacyPolicyQuestionsContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyPolicyQuestionsContactTitle;

  /// No description provided for @privacyPolicyQuestionsContactContent.
  ///
  /// In en, this message translates to:
  /// **'If you have questions about data protection, you can contact us using the contact details provided in the legal notice.'**
  String get privacyPolicyQuestionsContactContent;

  /// No description provided for @imprint.
  ///
  /// In en, this message translates to:
  /// **'Legal Notice'**
  String get imprint;

  /// No description provided for @imprintProviderDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider Information'**
  String get imprintProviderDetailsTitle;

  /// No description provided for @imprintAppNameLabel.
  ///
  /// In en, this message translates to:
  /// **'App Name'**
  String get imprintAppNameLabel;

  /// No description provided for @imprintAppNameValue.
  ///
  /// In en, this message translates to:
  /// **'FilaLog'**
  String get imprintAppNameValue;

  /// No description provided for @imprintDeveloperLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get imprintDeveloperLabel;

  /// No description provided for @imprintDeveloperValue.
  ///
  /// In en, this message translates to:
  /// **'Robin Pniok'**
  String get imprintDeveloperValue;

  /// No description provided for @imprintAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get imprintAddressLabel;

  /// No description provided for @imprintAddressValue.
  ///
  /// In en, this message translates to:
  /// **'Diebesweg 8b\n58507 Lüdenscheid\nGermany'**
  String get imprintAddressValue;

  /// No description provided for @imprintContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get imprintContactTitle;

  /// No description provided for @imprintEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get imprintEmailLabel;

  /// No description provided for @imprintEmailValue.
  ///
  /// In en, this message translates to:
  /// **'support@filalog.de'**
  String get imprintEmailValue;

  /// No description provided for @imprintWebsiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get imprintWebsiteLabel;

  /// No description provided for @imprintWebsiteValue.
  ///
  /// In en, this message translates to:
  /// **'https://filalog.de'**
  String get imprintWebsiteValue;

  /// No description provided for @imprintCompanyInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Information'**
  String get imprintCompanyInformationTitle;

  /// No description provided for @imprintCompanyFormLabel.
  ///
  /// In en, this message translates to:
  /// **'Legal Form'**
  String get imprintCompanyFormLabel;

  /// No description provided for @imprintCompanyFormValue.
  ///
  /// In en, this message translates to:
  /// **'Sole proprietorship'**
  String get imprintCompanyFormValue;

  /// No description provided for @imprintBusinessPurposeLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Purpose'**
  String get imprintBusinessPurposeLabel;

  /// No description provided for @imprintBusinessPurposeValue.
  ///
  /// In en, this message translates to:
  /// **'Development and provision of the FilaLog software application for managing 3D printing filament and related functions.'**
  String get imprintBusinessPurposeValue;

  /// No description provided for @imprintLegalNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal Information'**
  String get imprintLegalNotesTitle;

  /// No description provided for @imprintLiabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Liability'**
  String get imprintLiabilityLabel;

  /// No description provided for @imprintLiabilityContent.
  ///
  /// In en, this message translates to:
  /// **'For more information, please visit the \"Liability\" page.'**
  String get imprintLiabilityContent;

  /// No description provided for @imprintCopyrightLabel.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get imprintCopyrightLabel;

  /// No description provided for @imprintCopyrightContent.
  ///
  /// In en, this message translates to:
  /// **'For more information, please visit the \"Copyright\" page.'**
  String get imprintCopyrightContent;

  /// No description provided for @premiumSubscription.
  ///
  /// In en, this message translates to:
  /// **'Premium & Subscription'**
  String get premiumSubscription;

  /// No description provided for @premiumMembershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium Membership'**
  String get premiumMembershipTitle;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// No description provided for @premiumContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog can be tested free of charge for seven days. After that, a Premium membership is required to continue using the app.'**
  String get premiumContent;

  /// No description provided for @premiumTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Trial Period'**
  String get premiumTrialTitle;

  /// No description provided for @premiumTrialContent.
  ///
  /// In en, this message translates to:
  /// **'All features are available without restrictions during the seven-day trial period.'**
  String get premiumTrialContent;

  /// No description provided for @premiumBillingTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get premiumBillingTitle;

  /// No description provided for @premiumPaymentProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Processing'**
  String get premiumPaymentProcessingTitle;

  /// No description provided for @premiumPaymentProcessingContent.
  ///
  /// In en, this message translates to:
  /// **'For the web version, payments are processed through Paddle. On Android, payments are processed through Google Play.'**
  String get premiumPaymentProcessingContent;

  /// No description provided for @premiumPlatformsTitle.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get premiumPlatformsTitle;

  /// No description provided for @premiumPlatformsContent.
  ///
  /// In en, this message translates to:
  /// **'For the web version, Premium can be purchased through the official FilaLog website using Paddle. On Android, Premium is purchased through Google Play.'**
  String get premiumPlatformsContent;

  /// No description provided for @premiumTrialAndPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Trial Period & Premium'**
  String get premiumTrialAndPremiumTitle;

  /// No description provided for @premiumSevenDayTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'7-Day Trial'**
  String get premiumSevenDayTrialTitle;

  /// No description provided for @premiumSevenDayTrialContent.
  ///
  /// In en, this message translates to:
  /// **'New users can test FilaLog free of charge for seven days.'**
  String get premiumSevenDayTrialContent;

  /// No description provided for @premiumAfterTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'After the Trial'**
  String get premiumAfterTrialTitle;

  /// No description provided for @premiumAfterTrialContent.
  ///
  /// In en, this message translates to:
  /// **'After the trial period ends, a Premium membership is required to continue using FilaLog.'**
  String get premiumAfterTrialContent;

  /// No description provided for @premiumMembershipTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get premiumMembershipTermsTitle;

  /// No description provided for @premiumDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription Periods'**
  String get premiumDurationTitle;

  /// No description provided for @premiumDurationContent.
  ///
  /// In en, this message translates to:
  /// **'For the web version, Premium is offered as an annual subscription for €19.99 per year. On Android, monthly and annual subscriptions are available through Google Play.'**
  String get premiumDurationContent;

  /// No description provided for @premiumCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellation'**
  String get premiumCancellationTitle;

  /// No description provided for @premiumCancellationContent.
  ///
  /// In en, this message translates to:
  /// **'The membership can be cancelled at any time effective at the end of the current subscription period.'**
  String get premiumCancellationContent;

  /// No description provided for @withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Right of Withdrawal'**
  String get withdrawal;

  /// No description provided for @withdrawalRightTitle.
  ///
  /// In en, this message translates to:
  /// **'Right of Withdrawal'**
  String get withdrawalRightTitle;

  /// No description provided for @withdrawalPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal Period'**
  String get withdrawalPeriodTitle;

  /// No description provided for @withdrawalPeriodContent.
  ///
  /// In en, this message translates to:
  /// **'Consumers generally have the right to withdraw from a contract within fourteen days.'**
  String get withdrawalPeriodContent;

  /// No description provided for @withdrawalReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'No Reason Required'**
  String get withdrawalReasonTitle;

  /// No description provided for @withdrawalReasonContent.
  ///
  /// In en, this message translates to:
  /// **'The right of withdrawal may be exercised within the statutory withdrawal period without stating any reason.'**
  String get withdrawalReasonContent;

  /// No description provided for @withdrawalExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercising the Right of Withdrawal'**
  String get withdrawalExerciseTitle;

  /// No description provided for @withdrawalDeclarationTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Declaration'**
  String get withdrawalDeclarationTitle;

  /// No description provided for @withdrawalDeclarationContent.
  ///
  /// In en, this message translates to:
  /// **'To exercise the right of withdrawal, a clear declaration expressing the decision to withdraw from the contract is required.'**
  String get withdrawalDeclarationContent;

  /// No description provided for @withdrawalDeadlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting the Deadline'**
  String get withdrawalDeadlineTitle;

  /// No description provided for @withdrawalDeadlineContent.
  ///
  /// In en, this message translates to:
  /// **'To meet the withdrawal deadline, it is sufficient to send the declaration before the withdrawal period expires.'**
  String get withdrawalDeadlineContent;

  /// No description provided for @withdrawalPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium & Digital Services'**
  String get withdrawalPremiumTitle;

  /// No description provided for @withdrawalDigitalServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Service'**
  String get withdrawalDigitalServiceTitle;

  /// No description provided for @withdrawalDigitalServiceContent.
  ///
  /// In en, this message translates to:
  /// **'The Premium membership provides access to additional digital features and services offered by FilaLog.'**
  String get withdrawalDigitalServiceContent;

  /// No description provided for @withdrawalEarlyExpiryTitle.
  ///
  /// In en, this message translates to:
  /// **'Early Start of the Service'**
  String get withdrawalEarlyExpiryTitle;

  /// No description provided for @withdrawalEarlyExpiryContent.
  ///
  /// In en, this message translates to:
  /// **'An early start of the provision of digital services or a possible loss of the right of withdrawal is subject to the applicable legal requirements and the information provided when the contract is concluded.'**
  String get withdrawalEarlyExpiryContent;

  /// No description provided for @withdrawalInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Further Information'**
  String get withdrawalInformationTitle;

  /// No description provided for @withdrawalPurchaseInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Information at Checkout'**
  String get withdrawalPurchaseInfoTitle;

  /// No description provided for @withdrawalPurchaseInfoContent.
  ///
  /// In en, this message translates to:
  /// **'Before completing a Premium membership, the legally required information regarding the right of withdrawal and the processing of the contract is provided for the respective purchase.'**
  String get withdrawalPurchaseInfoContent;

  /// No description provided for @refundPolicy.
  ///
  /// In en, this message translates to:
  /// **'Refund Policy'**
  String get refundPolicy;

  /// No description provided for @refundGeneralTitle.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get refundGeneralTitle;

  /// No description provided for @refundGeneralContent.
  ///
  /// In en, this message translates to:
  /// **'Payments for FilaLog Premium are processed by the respective payment provider. Refunds are subject to the applicable terms of that provider as well as mandatory statutory consumer rights.'**
  String get refundGeneralContent;

  /// No description provided for @refundWebTitle.
  ///
  /// In en, this message translates to:
  /// **'Web Version via Paddle'**
  String get refundWebTitle;

  /// No description provided for @refundWebContent.
  ///
  /// In en, this message translates to:
  /// **'For Premium subscriptions purchased through the FilaLog web version, payments are processed by Paddle. Refund requests can be submitted through Paddle\'s buyer support. Statutory consumer rights remain unaffected.'**
  String get refundWebContent;

  /// No description provided for @refundAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Android via Google Play'**
  String get refundAndroidTitle;

  /// No description provided for @refundAndroidContent.
  ///
  /// In en, this message translates to:
  /// **'For Premium subscriptions purchased through the Android app, payments are processed through Google Play. Refunds are subject to the terms and procedures of Google Play. Statutory consumer rights remain unaffected.'**
  String get refundAndroidContent;

  /// No description provided for @refundCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription Cancellation'**
  String get refundCancellationTitle;

  /// No description provided for @refundCancellationContent.
  ///
  /// In en, this message translates to:
  /// **'Cancelling a subscription stops its automatic renewal. Amounts already paid are not automatically refunded when a subscription is cancelled. Any potential refund is assessed separately from the cancellation.'**
  String get refundCancellationContent;

  /// No description provided for @refundWithdrawalTitle.
  ///
  /// In en, this message translates to:
  /// **'Right of Withdrawal'**
  String get refundWithdrawalTitle;

  /// No description provided for @refundWithdrawalContent.
  ///
  /// In en, this message translates to:
  /// **'This refund policy does not restrict any statutory rights of withdrawal or other consumer rights. Further information is available in FilaLog\'s separate Right of Withdrawal notice.'**
  String get refundWithdrawalContent;

  /// No description provided for @refundSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions and Support'**
  String get refundSupportTitle;

  /// No description provided for @refundSupportContent.
  ///
  /// In en, this message translates to:
  /// **'If you have questions about a purchase or refund, you can contact support@filalog.de.'**
  String get refundSupportContent;

  /// No description provided for @consumerInformation.
  ///
  /// In en, this message translates to:
  /// **'Consumer Information'**
  String get consumerInformation;

  /// No description provided for @consumerProviderTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get consumerProviderTitle;

  /// No description provided for @consumerResponsibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Responsible Party'**
  String get consumerResponsibleTitle;

  /// No description provided for @consumerResponsibleContent.
  ///
  /// In en, this message translates to:
  /// **'Information about the provider can be found in the legal notice.'**
  String get consumerResponsibleContent;

  /// No description provided for @consumerContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get consumerContactTitle;

  /// No description provided for @consumerContactContent.
  ///
  /// In en, this message translates to:
  /// **'Questions can be submitted at any time using the contact details provided in the legal notice.'**
  String get consumerContactContent;

  /// No description provided for @consumerContractTitle.
  ///
  /// In en, this message translates to:
  /// **'Contract Information'**
  String get consumerContractTitle;

  /// No description provided for @consumerPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium Membership'**
  String get consumerPremiumTitle;

  /// No description provided for @consumerPremiumContent.
  ///
  /// In en, this message translates to:
  /// **'Before completing a Premium membership, all essential information regarding the price, duration and payment method is provided.'**
  String get consumerPremiumContent;

  /// No description provided for @consumerContractConclusionTitle.
  ///
  /// In en, this message translates to:
  /// **'Conclusion of Contract'**
  String get consumerContractConclusionTitle;

  /// No description provided for @consumerContractConclusionContent.
  ///
  /// In en, this message translates to:
  /// **'The contract is concluded only after the respective purchase process has been successfully completed.'**
  String get consumerContractConclusionContent;

  /// No description provided for @consumerSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get consumerSupportTitle;

  /// No description provided for @consumerHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get consumerHelpTitle;

  /// No description provided for @consumerHelpContent.
  ///
  /// In en, this message translates to:
  /// **'If you have any questions or problems, support is available through the official contact options.'**
  String get consumerHelpContent;

  /// No description provided for @liability.
  ///
  /// In en, this message translates to:
  /// **'Liability'**
  String get liability;

  /// No description provided for @liabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Liability'**
  String get liabilityTitle;

  /// No description provided for @liabilityContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Liability for Content'**
  String get liabilityContentTitle;

  /// No description provided for @liabilityCareTitle.
  ///
  /// In en, this message translates to:
  /// **'Due Care'**
  String get liabilityCareTitle;

  /// No description provided for @liabilityCareContent.
  ///
  /// In en, this message translates to:
  /// **'The content provided by FilaLog is created with due care and reviewed regularly.'**
  String get liabilityCareContent;

  /// No description provided for @liabilityNoWarrantyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Warranty'**
  String get liabilityNoWarrantyTitle;

  /// No description provided for @liabilityNoWarrantyContent.
  ///
  /// In en, this message translates to:
  /// **'Despite careful preparation, no guarantee can be given regarding the accuracy, completeness or timeliness of all information provided.'**
  String get liabilityNoWarrantyContent;

  /// No description provided for @liabilityExternalContentTitle.
  ///
  /// In en, this message translates to:
  /// **'External Content'**
  String get liabilityExternalContentTitle;

  /// No description provided for @liabilityExternalLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Links and External Services'**
  String get liabilityExternalLinksTitle;

  /// No description provided for @liabilityExternalLinksContent.
  ///
  /// In en, this message translates to:
  /// **'The respective operators are responsible for the content of external websites or services referenced within FilaLog.'**
  String get liabilityExternalLinksContent;

  /// No description provided for @liabilityUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice on Use'**
  String get liabilityUsageTitle;

  /// No description provided for @liabilityGeneralInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'General Information'**
  String get liabilityGeneralInformationTitle;

  /// No description provided for @liabilityGeneralInformationContent.
  ///
  /// In en, this message translates to:
  /// **'The information provided in FilaLog is intended to support the management and organization of filament and 3D printing-related data.'**
  String get liabilityGeneralInformationContent;

  /// No description provided for @copyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get copyright;

  /// No description provided for @copyrightRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get copyrightRightsTitle;

  /// No description provided for @copyrightAppTitle.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get copyrightAppTitle;

  /// No description provided for @copyrightAppContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog and all associated content, designs and source code are protected by copyright.'**
  String get copyrightAppContent;

  /// No description provided for @copyrightUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get copyrightUsageTitle;

  /// No description provided for @copyrightUsageContent.
  ///
  /// In en, this message translates to:
  /// **'Reproduction, publication or distribution is not permitted without express permission.'**
  String get copyrightUsageContent;

  /// No description provided for @copyrightGraphicsContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Graphics & Content'**
  String get copyrightGraphicsContentTitle;

  /// No description provided for @copyrightOwnContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Original Content'**
  String get copyrightOwnContentTitle;

  /// No description provided for @copyrightOwnContentContent.
  ///
  /// In en, this message translates to:
  /// **'Original graphics, texts and logos are protected by the developer\'s copyright.'**
  String get copyrightOwnContentContent;

  /// No description provided for @copyrightThirdPartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Third-Party Content'**
  String get copyrightThirdPartyTitle;

  /// No description provided for @copyrightThirdPartyContent.
  ///
  /// In en, this message translates to:
  /// **'Third-party content is used in accordance with the respective applicable licenses.'**
  String get copyrightThirdPartyContent;

  /// No description provided for @copyrightLicenseNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'License Notice'**
  String get copyrightLicenseNoticeTitle;

  /// No description provided for @copyrightOpenSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source'**
  String get copyrightOpenSourceTitle;

  /// No description provided for @copyrightOpenSourceContent.
  ///
  /// In en, this message translates to:
  /// **'Open-source components are used in accordance with their respective licenses.'**
  String get copyrightOpenSourceContent;

  /// No description provided for @imageCredits.
  ///
  /// In en, this message translates to:
  /// **'Image Credits'**
  String get imageCredits;

  /// No description provided for @imageCreditsGraphicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Graphics Used'**
  String get imageCreditsGraphicsTitle;

  /// No description provided for @imageCreditsOwnGraphicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Original Graphics'**
  String get imageCreditsOwnGraphicsTitle;

  /// No description provided for @imageCreditsOwnGraphicsContent.
  ///
  /// In en, this message translates to:
  /// **'All self-created graphics, logos and illustrations are protected by the developer\'s copyright.'**
  String get imageCreditsOwnGraphicsContent;

  /// No description provided for @imageCreditsAppIconsTitle.
  ///
  /// In en, this message translates to:
  /// **'App Icons'**
  String get imageCreditsAppIconsTitle;

  /// No description provided for @imageCreditsAppIconsContent.
  ///
  /// In en, this message translates to:
  /// **'The icons used are from the official Flutter Material Icons.'**
  String get imageCreditsAppIconsContent;

  /// No description provided for @imageCreditsColorsDesignTitle.
  ///
  /// In en, this message translates to:
  /// **'Colors & Design'**
  String get imageCreditsColorsDesignTitle;

  /// No description provided for @imageCreditsInterfaceTitle.
  ///
  /// In en, this message translates to:
  /// **'User Interface'**
  String get imageCreditsInterfaceTitle;

  /// No description provided for @imageCreditsInterfaceContent.
  ///
  /// In en, this message translates to:
  /// **'The design of FilaLog was independently developed.'**
  String get imageCreditsInterfaceContent;

  /// No description provided for @imageCreditsBrandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get imageCreditsBrandsTitle;

  /// No description provided for @imageCreditsBrandsContent.
  ///
  /// In en, this message translates to:
  /// **'Brand names and manufacturer designations remain the property of their respective owners.'**
  String get imageCreditsBrandsContent;

  /// No description provided for @imageCreditsNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get imageCreditsNoticeTitle;

  /// No description provided for @imageCreditsUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get imageCreditsUpdateTitle;

  /// No description provided for @imageCreditsUpdateContent.
  ///
  /// In en, this message translates to:
  /// **'If additional images or external graphics are used in the future, the corresponding image credits will be added here.'**
  String get imageCreditsUpdateContent;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed.'**
  String get signInFailed;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an existing account.'**
  String get signInSubtitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your user account.'**
  String get loginSubtitle;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address. We will send you a link to reset your password.'**
  String get resetPasswordSubtitle;

  /// No description provided for @sendingResetLink.
  ///
  /// In en, this message translates to:
  /// **'Sending link...'**
  String get sendingResetLink;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Link'**
  String get sendResetLink;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'Link sent'**
  String get resetLinkSent;

  /// No description provided for @resetPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'We have sent you an email to reset your password.'**
  String get resetPasswordSent;

  /// No description provided for @resetPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed.'**
  String get resetPasswordFailed;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get signingIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new user account.'**
  String get createAccountSubtitle;

  /// No description provided for @registerAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerAppBarTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'New User Account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your personal user account.'**
  String get registerSubtitle;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat Password'**
  String get repeatPassword;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerButton;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed.'**
  String get registrationFailed;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email address is already in use.'**
  String get emailAlreadyInUse;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is too weak.'**
  String get weakPassword;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'The email address is invalid.'**
  String get invalidEmail;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of the current account.'**
  String get signOutSubtitle;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account and stored data.'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'Your FilaLog account, filaments, print jobs and associated account data will be permanently deleted. This action cannot be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountSubscriptionWarning.
  ///
  /// In en, this message translates to:
  /// **'Important: Deleting your account does not automatically cancel an existing subscription. Cancel your subscription separately through Google Play or Paddle to prevent future renewals. You can still delete your account.'**
  String get deleteAccountSubscriptionWarning;

  /// No description provided for @deleteAccountGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Manage Google Play subscriptions'**
  String get deleteAccountGooglePlay;

  /// No description provided for @deleteAccountPaddle.
  ///
  /// In en, this message translates to:
  /// **'Manage Paddle subscription'**
  String get deleteAccountPaddle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete account'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountInProgress.
  ///
  /// In en, this message translates to:
  /// **'Deleting account…'**
  String get deleteAccountInProgress;

  /// No description provided for @deleteAccountReauthentication.
  ///
  /// In en, this message translates to:
  /// **'For security reasons, you need to sign in again before your account can be deleted.'**
  String get deleteAccountReauthentication;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Account deletion could not be completed. Please try again or contact support.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountCancelled.
  ///
  /// In en, this message translates to:
  /// **'Account deletion cancelled'**
  String get deleteAccountCancelled;

  /// No description provided for @deleteAccountPending.
  ///
  /// In en, this message translates to:
  /// **'Your account deletion is being processed. Please do not try to sign in again.'**
  String get deleteAccountPending;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountNoSubscriptionCancellation.
  ///
  /// In en, this message translates to:
  /// **'I understand that I must cancel any existing subscription separately.'**
  String get deleteAccountNoSubscriptionCancellation;

  /// No description provided for @deleteAccountDataLossAcknowledgement.
  ///
  /// In en, this message translates to:
  /// **'I understand that my account data will be permanently deleted.'**
  String get deleteAccountDataLossAcknowledgement;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign out failed: {error}'**
  String signOutFailed(String error);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'FilaLog'**
  String get appName;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @technology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get technology;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank You'**
  String get thankYou;

  /// No description provided for @thankYouMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you for using FilaLog.'**
  String get thankYouMessage;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-Source Licenses'**
  String get openSourceLicenses;

  /// No description provided for @feedbackMailGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello,\n\n'**
  String get feedbackMailGreeting;

  /// No description provided for @feedbackMailDescription.
  ///
  /// In en, this message translates to:
  /// **'I have the following feedback or suggestion for improvement:\n\n'**
  String get feedbackMailDescription;

  /// No description provided for @errorReportMailGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello,\n\n'**
  String get errorReportMailGreeting;

  /// No description provided for @errorReportMailDescription.
  ///
  /// In en, this message translates to:
  /// **'I found the following error.\n\n'**
  String get errorReportMailDescription;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App Version:'**
  String get appVersionLabel;

  /// No description provided for @deviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Device:'**
  String get deviceLabel;

  /// No description provided for @browserLabel.
  ///
  /// In en, this message translates to:
  /// **'Browser (Web):'**
  String get browserLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description:'**
  String get descriptionLabel;

  /// No description provided for @stepsToReproduceLabel.
  ///
  /// In en, this message translates to:
  /// **'Steps to Reproduce:'**
  String get stepsToReproduceLabel;

  /// No description provided for @supportMailGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello,\n\n'**
  String get supportMailGreeting;

  /// No description provided for @supportMailDescription.
  ///
  /// In en, this message translates to:
  /// **'I need help with the following topic.\n\n'**
  String get supportMailDescription;

  /// No description provided for @thankYouMail.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get thankYouMail;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @totalInventory.
  ///
  /// In en, this message translates to:
  /// **'Total Inventory'**
  String get totalInventory;

  /// No description provided for @inventoryValue.
  ///
  /// In en, this message translates to:
  /// **'Inventory Value'**
  String get inventoryValue;

  /// No description provided for @noFilamentsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No filaments available'**
  String get noFilamentsAvailable;

  /// No description provided for @printJobs.
  ///
  /// In en, this message translates to:
  /// **'Print Jobs'**
  String get printJobs;

  /// No description provided for @statisticsPrints.
  ///
  /// In en, this message translates to:
  /// **'Prints'**
  String get statisticsPrints;

  /// No description provided for @statisticsMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get statisticsMaterials;

  /// No description provided for @statisticsConsumption.
  ///
  /// In en, this message translates to:
  /// **'Consumption'**
  String get statisticsConsumption;

  /// No description provided for @printed.
  ///
  /// In en, this message translates to:
  /// **'Printed'**
  String get printed;

  /// No description provided for @totalPrintCosts.
  ///
  /// In en, this message translates to:
  /// **'Total Print Costs'**
  String get totalPrintCosts;

  /// No description provided for @averageCostPerPrint.
  ///
  /// In en, this message translates to:
  /// **'Avg. Cost per Print'**
  String get averageCostPerPrint;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @calculatePrint.
  ///
  /// In en, this message translates to:
  /// **'Calculate print'**
  String get calculatePrint;

  /// No description provided for @newManufacturer.
  ///
  /// In en, this message translates to:
  /// **'New manufacturer'**
  String get newManufacturer;

  /// No description provided for @manufacturerName.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer name'**
  String get manufacturerName;

  /// No description provided for @newMaterial.
  ///
  /// In en, this message translates to:
  /// **'New material'**
  String get newMaterial;

  /// No description provided for @materialName.
  ///
  /// In en, this message translates to:
  /// **'Material name'**
  String get materialName;

  /// No description provided for @newVariant.
  ///
  /// In en, this message translates to:
  /// **'New variant'**
  String get newVariant;

  /// No description provided for @variantName.
  ///
  /// In en, this message translates to:
  /// **'Variant name'**
  String get variantName;

  /// No description provided for @newColor.
  ///
  /// In en, this message translates to:
  /// **'New color'**
  String get newColor;

  /// No description provided for @colorName.
  ///
  /// In en, this message translates to:
  /// **'Color name'**
  String get colorName;

  /// No description provided for @searchManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Search manufacturer...'**
  String get searchManufacturer;

  /// No description provided for @searchMaterial.
  ///
  /// In en, this message translates to:
  /// **'Search material...'**
  String get searchMaterial;

  /// No description provided for @searchVariant.
  ///
  /// In en, this message translates to:
  /// **'Search variant...'**
  String get searchVariant;

  /// No description provided for @searchColor.
  ///
  /// In en, this message translates to:
  /// **'Search color...'**
  String get searchColor;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @fillAllRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields.'**
  String get fillAllRequiredFields;

  /// No description provided for @temperatures.
  ///
  /// In en, this message translates to:
  /// **'Temperatures'**
  String get temperatures;

  /// No description provided for @inventoryAndCost.
  ///
  /// In en, this message translates to:
  /// **'Inventory & Cost'**
  String get inventoryAndCost;

  /// No description provided for @spoolWeight.
  ///
  /// In en, this message translates to:
  /// **'Spool weight'**
  String get spoolWeight;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom...'**
  String get custom;

  /// No description provided for @weightInGrams.
  ///
  /// In en, this message translates to:
  /// **'Weight in g'**
  String get weightInGrams;

  /// No description provided for @printSettings.
  ///
  /// In en, this message translates to:
  /// **'Print Settings'**
  String get printSettings;

  /// No description provided for @printSaved.
  ///
  /// In en, this message translates to:
  /// **'Print saved'**
  String get printSaved;

  /// No description provided for @addPrinter.
  ///
  /// In en, this message translates to:
  /// **'Add printer'**
  String get addPrinter;

  /// No description provided for @editPrinter.
  ///
  /// In en, this message translates to:
  /// **'Edit printer'**
  String get editPrinter;

  /// No description provided for @printerName.
  ///
  /// In en, this message translates to:
  /// **'Printer name'**
  String get printerName;

  /// No description provided for @averageWatt.
  ///
  /// In en, this message translates to:
  /// **'Average power'**
  String get averageWatt;

  /// No description provided for @enterPrinterNameAndWatt.
  ///
  /// In en, this message translates to:
  /// **'Please enter a printer name and power.'**
  String get enterPrinterNameAndWatt;

  /// No description provided for @managePrinters.
  ///
  /// In en, this message translates to:
  /// **'Manage printers'**
  String get managePrinters;

  /// No description provided for @noCustomPrinters.
  ///
  /// In en, this message translates to:
  /// **'No custom printers available.'**
  String get noCustomPrinters;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deletePrinter.
  ///
  /// In en, this message translates to:
  /// **'Delete printer'**
  String get deletePrinter;

  /// No description provided for @confirmDeletePrinter.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete printer {printerName}?'**
  String confirmDeletePrinter(String printerName);

  /// No description provided for @searchPrinter.
  ///
  /// In en, this message translates to:
  /// **'Search printer...'**
  String get searchPrinter;

  /// No description provided for @calculateCosts.
  ///
  /// In en, this message translates to:
  /// **'Calculate costs'**
  String get calculateCosts;

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @projectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectName;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @selectFilament.
  ///
  /// In en, this message translates to:
  /// **'Select filament'**
  String get selectFilament;

  /// No description provided for @selectPrinter.
  ///
  /// In en, this message translates to:
  /// **'Select printer'**
  String get selectPrinter;

  /// No description provided for @calculation.
  ///
  /// In en, this message translates to:
  /// **'Calculation'**
  String get calculation;

  /// No description provided for @watt.
  ///
  /// In en, this message translates to:
  /// **'Watts'**
  String get watt;

  /// No description provided for @objectWeight.
  ///
  /// In en, this message translates to:
  /// **'Object weight'**
  String get objectWeight;

  /// No description provided for @printTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Print time in minutes'**
  String get printTimeMinutes;

  /// No description provided for @spoolPrice.
  ///
  /// In en, this message translates to:
  /// **'Spool price'**
  String get spoolPrice;

  /// No description provided for @electricityCostPerKwh.
  ///
  /// In en, this message translates to:
  /// **'Electricity cost per kWh'**
  String get electricityCostPerKwh;

  /// No description provided for @subtractFromStock.
  ///
  /// In en, this message translates to:
  /// **'Deduct from inventory'**
  String get subtractFromStock;

  /// No description provided for @filamentCost.
  ///
  /// In en, this message translates to:
  /// **'Filament cost'**
  String get filamentCost;

  /// No description provided for @electricityCost.
  ///
  /// In en, this message translates to:
  /// **'Electricity cost'**
  String get electricityCost;

  /// No description provided for @totalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get totalCost;

  /// No description provided for @usageByMaterial.
  ///
  /// In en, this message translates to:
  /// **'Usage by material'**
  String get usageByMaterial;

  /// No description provided for @usageByMonth.
  ///
  /// In en, this message translates to:
  /// **'Usage by month'**
  String get usageByMonth;

  /// No description provided for @costsByMaterial.
  ///
  /// In en, this message translates to:
  /// **'Costs by material'**
  String get costsByMaterial;

  /// No description provided for @costsByMonth.
  ///
  /// In en, this message translates to:
  /// **'Costs by month'**
  String get costsByMonth;

  /// No description provided for @overallOverview.
  ///
  /// In en, this message translates to:
  /// **'Overall overview'**
  String get overallOverview;

  /// No description provided for @printTime.
  ///
  /// In en, this message translates to:
  /// **'Print time'**
  String get printTime;

  /// No description provided for @costs.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get costs;

  /// No description provided for @welcomeTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Try for 7 days free'**
  String get welcomeTrialTitle;

  /// No description provided for @welcomeTrialDescription.
  ///
  /// In en, this message translates to:
  /// **'Try FilaLog free for 7 days and decide afterwards whether you want to continue with Premium.'**
  String get welcomeTrialDescription;

  /// No description provided for @welcomePerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get welcomePerMonth;

  /// No description provided for @welcomePerYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get welcomePerYear;

  /// No description provided for @welcomeCheaper.
  ///
  /// In en, this message translates to:
  /// **'Better value'**
  String get welcomeCheaper;

  /// No description provided for @welcomeTrialFooter.
  ///
  /// In en, this message translates to:
  /// **'After the trial period, you can decide whether you want to continue using FilaLog Premium.'**
  String get welcomeTrialFooter;

  /// No description provided for @averagePerPrint.
  ///
  /// In en, this message translates to:
  /// **'Average per print'**
  String get averagePerPrint;

  /// No description provided for @topMaterial.
  ///
  /// In en, this message translates to:
  /// **'Top material'**
  String get topMaterial;

  /// No description provided for @usageByMaterialWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Usage by material (g)'**
  String get usageByMaterialWithUnit;

  /// No description provided for @usageByMonthWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Usage by month (g)'**
  String get usageByMonthWithUnit;

  /// No description provided for @costsByMaterialWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Costs by material (€)'**
  String get costsByMaterialWithUnit;

  /// No description provided for @costsByMonthWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Costs by month (€)'**
  String get costsByMonthWithUnit;

  /// No description provided for @noPrintData.
  ///
  /// In en, this message translates to:
  /// **'No print data available.'**
  String get noPrintData;

  /// No description provided for @sortByDateNewest.
  ///
  /// In en, this message translates to:
  /// **'Date (newest → oldest)'**
  String get sortByDateNewest;

  /// No description provided for @sortByDateOldest.
  ///
  /// In en, this message translates to:
  /// **'Date (oldest → newest)'**
  String get sortByDateOldest;

  /// No description provided for @sortByCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get sortByCost;

  /// No description provided for @sortByWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get sortByWeight;

  /// No description provided for @sortByProjectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get sortByProjectName;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @printHistory.
  ///
  /// In en, this message translates to:
  /// **'Print History'**
  String get printHistory;

  /// No description provided for @searchProject.
  ///
  /// In en, this message translates to:
  /// **'Search project...'**
  String get searchProject;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFilters;

  /// No description provided for @noPrintsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No print jobs available.'**
  String get noPrintsAvailable;

  /// No description provided for @historyJobs.
  ///
  /// In en, this message translates to:
  /// **'{count} job(s)'**
  String historyJobs(int count);

  /// No description provided for @guestMode.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestMode;

  /// No description provided for @guestModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Try FilaLog free for 7 days without registration.'**
  String get guestModeDescription;

  /// No description provided for @guestModeDataInfo.
  ///
  /// In en, this message translates to:
  /// **'All data created during this period will be retained and can later be transferred to a user account.'**
  String get guestModeDataInfo;

  /// No description provided for @startAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Start as Guest'**
  String get startAsGuest;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get login;

  /// No description provided for @loginDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your existing user account.'**
  String get loginDescription;

  /// No description provided for @loginDataInfo.
  ///
  /// In en, this message translates to:
  /// **'Your data is automatically synchronized and available on Android and in the web version.'**
  String get loginDataInfo;

  /// No description provided for @registerAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerAccount;

  /// No description provided for @registerAccountDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a new user account and keep your data permanently secure.'**
  String get registerAccountDescription;

  /// No description provided for @registerAccountDataInfo.
  ///
  /// In en, this message translates to:
  /// **'Your existing data from Guest Mode will be automatically transferred and will then be available on all supported devices.'**
  String get registerAccountDataInfo;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account Created'**
  String get accountCreated;

  /// No description provided for @accountSuccessfullyCreated.
  ///
  /// In en, this message translates to:
  /// **'Account Successfully Created'**
  String get accountSuccessfullyCreated;

  /// No description provided for @accountCreatedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your user account has been successfully created.'**
  String get accountCreatedDescription;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailAlmostDone.
  ///
  /// In en, this message translates to:
  /// **'Almost done'**
  String get verifyEmailAlmostDone;

  /// No description provided for @verifyEmailInstructions.
  ///
  /// In en, this message translates to:
  /// **'We sent you a verification email.\n\nPlease open the link in the email to activate your account.'**
  String get verifyEmailInstructions;

  /// No description provided for @verifyEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email has not been verified yet.'**
  String get verifyEmailNotVerified;

  /// No description provided for @verifyEmailCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'The email verification could not be checked. Please try again.'**
  String get verifyEmailCheckFailed;

  /// No description provided for @verifyEmailResent.
  ///
  /// In en, this message translates to:
  /// **'Verification email has been sent again.'**
  String get verifyEmailResent;

  /// No description provided for @verifyEmailSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The verification email could not be sent.'**
  String get verifyEmailSendFailed;

  /// No description provided for @verifyEmailChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get verifyEmailChecking;

  /// No description provided for @verifyEmailCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get verifyEmailCheckAgain;

  /// No description provided for @verifyEmailSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get verifyEmailSending;

  /// No description provided for @verifyEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get verifyEmailResend;

  /// No description provided for @accountCreatedEmailVerificationInfo.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your email address now. You can then sign in and start using FilaLog.'**
  String get accountCreatedEmailVerificationInfo;

  /// No description provided for @emailConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email Confirmed'**
  String get emailConfirmed;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'The password must be at least 8 characters long.'**
  String get passwordTooShort;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please repeat your password.'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @trialExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your trial has ended'**
  String get trialExpiredTitle;

  /// No description provided for @trialExpiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have tested FilaLog free of charge for 7 days.'**
  String get trialExpiredSubtitle;

  /// No description provided for @trialExpiredLoginHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your FilaLog account to activate Premium.'**
  String get trialExpiredLoginHint;

  /// No description provided for @trialExpiredPremiumHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your Premium subscription now and continue using all features without restrictions.'**
  String get trialExpiredPremiumHint;

  /// No description provided for @trialExpiredLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get trialExpiredLoginButton;

  /// No description provided for @trialExpiredRegisterButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get trialExpiredRegisterButton;

  /// No description provided for @trialExpiredLoginRequiredInfo.
  ///
  /// In en, this message translates to:
  /// **'A Premium subscription can only be clearly assigned to your FilaLog account after you sign in.'**
  String get trialExpiredLoginRequiredInfo;

  /// No description provided for @trialExpiredMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get trialExpiredMonthlyTitle;

  /// No description provided for @trialExpiredMonthlyPrice.
  ///
  /// In en, this message translates to:
  /// **'€2.49'**
  String get trialExpiredMonthlyPrice;

  /// No description provided for @trialExpiredMonthlyPeriod.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get trialExpiredMonthlyPeriod;

  /// No description provided for @trialExpiredYearlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get trialExpiredYearlyTitle;

  /// No description provided for @trialExpiredYearlyPrice.
  ///
  /// In en, this message translates to:
  /// **'€19.99'**
  String get trialExpiredYearlyPrice;

  /// No description provided for @trialExpiredYearlyPeriod.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get trialExpiredYearlyPeriod;

  /// No description provided for @trialExpiredYearlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get trialExpiredYearlyBadge;

  /// No description provided for @trialExpiredWebCheckoutOpened.
  ///
  /// In en, this message translates to:
  /// **'Paddle has been opened. Complete the subscription there.'**
  String get trialExpiredWebCheckoutOpened;

  /// No description provided for @trialExpiredWebCheckoutOpenedInfo.
  ///
  /// In en, this message translates to:
  /// **'The Paddle checkout has been opened. Complete the subscription there. Premium access will then be activated automatically.'**
  String get trialExpiredWebCheckoutOpenedInfo;

  /// No description provided for @trialExpiredPurchaseSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your purchase!'**
  String get trialExpiredPurchaseSuccessTitle;

  /// No description provided for @trialExpiredPurchaseSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your Premium access has been activated successfully. You will now be redirected to the dashboard.'**
  String get trialExpiredPurchaseSuccessMessage;

  /// No description provided for @trialExpiredWebCheckoutStartError.
  ///
  /// In en, this message translates to:
  /// **'The Premium subscription could not be started.'**
  String get trialExpiredWebCheckoutStartError;

  /// No description provided for @trialExpiredWebManagementInfo.
  ///
  /// In en, this message translates to:
  /// **'Payment and management of the web subscription are handled through Paddle.'**
  String get trialExpiredWebManagementInfo;

  /// No description provided for @trialExpiredAndroidManagementInfo.
  ///
  /// In en, this message translates to:
  /// **'Payment and management of the Android subscription are handled through Google Play.'**
  String get trialExpiredAndroidManagementInfo;

  /// No description provided for @trialExpiredRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get trialExpiredRestorePurchases;

  /// No description provided for @trialExpiredAndroidUnavailableInfo.
  ///
  /// In en, this message translates to:
  /// **'Google Play Billing is currently being set up.'**
  String get trialExpiredAndroidUnavailableInfo;

  /// No description provided for @trialExpiredRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Google Play purchases could not be restored.'**
  String get trialExpiredRestoreError;

  /// No description provided for @premiumSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium Subscription'**
  String get premiumSettingsTitle;

  /// No description provided for @premiumSettingsTrialActive.
  ///
  /// In en, this message translates to:
  /// **'Your free trial is active.'**
  String get premiumSettingsTrialActive;

  /// No description provided for @premiumSettingsTrialInfo.
  ///
  /// In en, this message translates to:
  /// **'You can activate Premium now and continue using FilaLog without interruption.'**
  String get premiumSettingsTrialInfo;

  /// No description provided for @premiumSettingsActive.
  ///
  /// In en, this message translates to:
  /// **'FilaLog Premium is active.'**
  String get premiumSettingsActive;

  /// No description provided for @premiumSettingsActiveInfo.
  ///
  /// In en, this message translates to:
  /// **'You already have access to all Premium features.'**
  String get premiumSettingsActiveInfo;

  /// No description provided for @premiumSettingsPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Premium has been activated successfully.'**
  String get premiumSettingsPurchaseSuccess;

  /// No description provided for @premiumSettingsLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to purchase a Premium subscription.'**
  String get premiumSettingsLoginRequired;

  /// No description provided for @premiumSettingsPurchaseStartError.
  ///
  /// In en, this message translates to:
  /// **'The Google Play purchase could not be started.'**
  String get premiumSettingsPurchaseStartError;

  /// No description provided for @v12Color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get v12Color;

  /// No description provided for @v12Variant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get v12Variant;

  /// No description provided for @v12PrintData.
  ///
  /// In en, this message translates to:
  /// **'Print data'**
  String get v12PrintData;

  /// No description provided for @v12Weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get v12Weight;

  /// No description provided for @v12PrintTime.
  ///
  /// In en, this message translates to:
  /// **'Print time'**
  String get v12PrintTime;

  /// No description provided for @v12Costs.
  ///
  /// In en, this message translates to:
  /// **'Costs (€)'**
  String get v12Costs;

  /// No description provided for @v12Date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get v12Date;

  /// No description provided for @v12ProductionCosts.
  ///
  /// In en, this message translates to:
  /// **'Production costs'**
  String get v12ProductionCosts;

  /// No description provided for @v12TotalProductionCost.
  ///
  /// In en, this message translates to:
  /// **'Total production cost'**
  String get v12TotalProductionCost;

  /// No description provided for @v12SalesCalculation.
  ///
  /// In en, this message translates to:
  /// **'Sales calculation'**
  String get v12SalesCalculation;

  /// No description provided for @v12NetSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Net selling price'**
  String get v12NetSellingPrice;

  /// No description provided for @v12GrossSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Gross selling price'**
  String get v12GrossSellingPrice;

  /// No description provided for @v12CostBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Cost breakdown'**
  String get v12CostBreakdown;

  /// No description provided for @v12EditPrintJob.
  ///
  /// In en, this message translates to:
  /// **'Edit print job'**
  String get v12EditPrintJob;

  /// No description provided for @v12ProjectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get v12ProjectName;

  /// No description provided for @v12WeightG.
  ///
  /// In en, this message translates to:
  /// **'Weight (g)'**
  String get v12WeightG;

  /// No description provided for @v12PrintTimeMin.
  ///
  /// In en, this message translates to:
  /// **'Print time (min)'**
  String get v12PrintTimeMin;

  /// No description provided for @v12Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get v12Cancel;

  /// No description provided for @v12Save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get v12Save;

  /// No description provided for @v12PrintDetails.
  ///
  /// In en, this message translates to:
  /// **'Print details'**
  String get v12PrintDetails;

  /// No description provided for @v12Edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get v12Edit;

  /// No description provided for @v12PrintedOn.
  ///
  /// In en, this message translates to:
  /// **'Printed on'**
  String get v12PrintedOn;

  /// No description provided for @v12FilamentCost.
  ///
  /// In en, this message translates to:
  /// **'Filament cost'**
  String get v12FilamentCost;

  /// No description provided for @v12ElectricityCost.
  ///
  /// In en, this message translates to:
  /// **'Electricity cost'**
  String get v12ElectricityCost;

  /// No description provided for @v12PrinterDepreciation.
  ///
  /// In en, this message translates to:
  /// **'Printer depreciation'**
  String get v12PrinterDepreciation;

  /// No description provided for @v12Maintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get v12Maintenance;

  /// No description provided for @v12AdditionalWear.
  ///
  /// In en, this message translates to:
  /// **'Additional wear'**
  String get v12AdditionalWear;

  /// No description provided for @v12Preparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get v12Preparation;

  /// No description provided for @v12PostProcessing.
  ///
  /// In en, this message translates to:
  /// **'Post-processing'**
  String get v12PostProcessing;

  /// No description provided for @v12PackagingLabor.
  ///
  /// In en, this message translates to:
  /// **'Packaging labor'**
  String get v12PackagingLabor;

  /// No description provided for @v12FailedPrints.
  ///
  /// In en, this message translates to:
  /// **'Failed prints'**
  String get v12FailedPrints;

  /// No description provided for @v12SupportAndWaste.
  ///
  /// In en, this message translates to:
  /// **'Support and waste'**
  String get v12SupportAndWaste;

  /// No description provided for @v12AdditionalMaterials.
  ///
  /// In en, this message translates to:
  /// **'Additional materials'**
  String get v12AdditionalMaterials;

  /// No description provided for @v12PackagingAndShipping.
  ///
  /// In en, this message translates to:
  /// **'Packaging and shipping'**
  String get v12PackagingAndShipping;

  /// No description provided for @v12Overhead.
  ///
  /// In en, this message translates to:
  /// **'Overhead'**
  String get v12Overhead;

  /// No description provided for @v12ProfitMarkup.
  ///
  /// In en, this message translates to:
  /// **'Profit markup'**
  String get v12ProfitMarkup;

  /// No description provided for @v12PlatformFees.
  ///
  /// In en, this message translates to:
  /// **'Platform fees'**
  String get v12PlatformFees;

  /// No description provided for @v12Vat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get v12Vat;

  /// No description provided for @v12ActualProfit.
  ///
  /// In en, this message translates to:
  /// **'Actual profit'**
  String get v12ActualProfit;

  /// No description provided for @v12AdditionalProductionCosts.
  ///
  /// In en, this message translates to:
  /// **'Additional production costs'**
  String get v12AdditionalProductionCosts;

  /// No description provided for @v12InvalidSellingFees.
  ///
  /// In en, this message translates to:
  /// **'Invalid selling fees. Please check the percentage.'**
  String get v12InvalidSellingFees;

  /// No description provided for @v12DeleteJobStockQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this print job and return the consumed filament to its original spools?'**
  String get v12DeleteJobStockQuestion;

  /// No description provided for @v12DeleteJobNoRefund.
  ///
  /// In en, this message translates to:
  /// **'A safe stock refund is unavailable for this print job. You can delete it without changing inventory.'**
  String get v12DeleteJobNoRefund;

  /// No description provided for @v12DeleteWithoutRefund.
  ///
  /// In en, this message translates to:
  /// **'Delete only'**
  String get v12DeleteWithoutRefund;

  /// No description provided for @v12DeleteAndRefund.
  ///
  /// In en, this message translates to:
  /// **'Delete & refund stock'**
  String get v12DeleteAndRefund;

  /// No description provided for @v12StockRefundUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to refund stock. The print job was not deleted.'**
  String get v12StockRefundUnavailable;

  /// No description provided for @selectSpool.
  ///
  /// In en, this message translates to:
  /// **'Select spool'**
  String get selectSpool;

  /// No description provided for @selectSpoolRequired.
  ///
  /// In en, this message translates to:
  /// **'Select spool (required)'**
  String get selectSpoolRequired;

  /// No description provided for @chooseSpoolFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a spool first.'**
  String get chooseSpoolFirst;

  /// No description provided for @checkAllSpoolDetails.
  ///
  /// In en, this message translates to:
  /// **'Please check the details of all spools.'**
  String get checkAllSpoolDetails;

  /// No description provided for @overallRemainingSpoolWeight.
  ///
  /// In en, this message translates to:
  /// **'Total remaining weight'**
  String get overallRemainingSpoolWeight;

  /// No description provided for @overallSpoolPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Total purchase price'**
  String get overallSpoolPurchasePrice;

  /// No description provided for @whatsNewVersion121.
  ///
  /// In en, this message translates to:
  /// **'Version 1.2.1'**
  String get whatsNewVersion121;

  /// No description provided for @whatsNewVersion121Content.
  ///
  /// In en, this message translates to:
  /// **'• Improved app usage tracking for technical diagnostics\n• Optimizations when starting in guest mode\n• Stability improvements and minor bug fixes'**
  String get whatsNewVersion121Content;

  /// No description provided for @accountDeletionErrorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Your identity could not be verified. Please check your sign-in details.'**
  String get accountDeletionErrorAuthentication;

  /// No description provided for @accountDeletionErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Identity verification was cancelled.'**
  String get accountDeletionErrorCancelled;

  /// No description provided for @accountDeletionErrorSession.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in session has changed. Please reopen this page.'**
  String get accountDeletionErrorSession;

  /// No description provided for @accountDeletionErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Identity verification is currently unavailable. Please try again.'**
  String get accountDeletionErrorUnavailable;

  /// No description provided for @accountDeletionErrorRecovery.
  ///
  /// In en, this message translates to:
  /// **'The secure transition could not be completed. Please restart FilaLog.'**
  String get accountDeletionErrorRecovery;

  /// No description provided for @accountDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeletionTitle;

  /// No description provided for @accountDeletionHeading.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your FilaLog account'**
  String get accountDeletionHeading;

  /// No description provided for @accountDeletionIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get accountDeletionIrreversible;

  /// No description provided for @accountDeletionDataTitle.
  ///
  /// In en, this message translates to:
  /// **'The following data will be deleted'**
  String get accountDeletionDataTitle;

  /// No description provided for @accountDeletionDataAccount.
  ///
  /// In en, this message translates to:
  /// **'Your FilaLog account'**
  String get accountDeletionDataAccount;

  /// No description provided for @accountDeletionDataInventory.
  ///
  /// In en, this message translates to:
  /// **'Your saved filament inventory and spools'**
  String get accountDeletionDataInventory;

  /// No description provided for @accountDeletionDataJobs.
  ///
  /// In en, this message translates to:
  /// **'Your saved print jobs'**
  String get accountDeletionDataJobs;

  /// No description provided for @accountDeletionRetention.
  ///
  /// In en, this message translates to:
  /// **'Purchase and payment records, aggregated usage statistics and records safeguarding deletion may be retained. Older guest statistics that cannot be linked to your account are not automatically removed by account deletion.'**
  String get accountDeletionRetention;

  /// No description provided for @accountDeletionPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Important Premium notice'**
  String get accountDeletionPremiumTitle;

  /// No description provided for @accountDeletionPremiumNotice.
  ///
  /// In en, this message translates to:
  /// **'Deleting your FilaLog account does not automatically cancel an existing Premium subscription.\n\nIf you want to avoid further paid renewals, you must cancel your subscription separately through the relevant provider:\n\n• Google Play subscription: through subscription management in the Google Play Store.\n• Paddle subscription: through Paddle’s subscription management.\n\nWithout separate cancellation, your subscription may continue to renew and incur charges. We recommend cancelling your subscription before deleting your account.'**
  String get accountDeletionPremiumNotice;

  /// No description provided for @accountDeletionNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No signed-in account available.'**
  String get accountDeletionNoAccount;

  /// No description provided for @accountDeletionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get accountDeletionCancel;

  /// No description provided for @accountDeletionAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get accountDeletionAuthTitle;

  /// No description provided for @accountDeletionAuthDescription.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity before deleting your account.'**
  String get accountDeletionAuthDescription;

  /// No description provided for @accountDeletionPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountDeletionPassword;

  /// No description provided for @accountDeletionPasswordMethod.
  ///
  /// In en, this message translates to:
  /// **'Email and password'**
  String get accountDeletionPasswordMethod;

  /// No description provided for @accountDeletionGoogleMethod.
  ///
  /// In en, this message translates to:
  /// **'Verify with Google'**
  String get accountDeletionGoogleMethod;

  /// No description provided for @accountDeletionNoMethod.
  ///
  /// In en, this message translates to:
  /// **'No supported sign-in method available.'**
  String get accountDeletionNoMethod;

  /// No description provided for @accountDeletionHandoff.
  ///
  /// In en, this message translates to:
  /// **'Preparing secure transition …'**
  String get accountDeletionHandoff;

  /// No description provided for @accountDeletionProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing account deletion …'**
  String get accountDeletionProcessing;

  /// No description provided for @accountDeletionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Account deletion completed.'**
  String get accountDeletionCompleted;

  /// No description provided for @accountDeletionRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery initiated.'**
  String get accountDeletionRecovery;

  /// No description provided for @accountDeletionConfirm.
  ///
  /// In en, this message translates to:
  /// **'I have read the notices and want to permanently delete my account.'**
  String get accountDeletionConfirm;

  /// No description provided for @accountDeletionSubmit.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete account'**
  String get accountDeletionSubmit;

  /// No description provided for @accountDeletionOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The account deletion page could not be opened. Please try again.'**
  String get accountDeletionOpenFailed;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
