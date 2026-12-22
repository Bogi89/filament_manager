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
  /// **'Backup saved.'**
  String get backupCreated;

  /// No description provided for @backupLoaded.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully.'**
  String get backupLoaded;

  /// No description provided for @backupLoadError.
  ///
  /// In en, this message translates to:
  /// **'The backup file could not be read.'**
  String get backupLoadError;

  /// No description provided for @backupDescription.
  ///
  /// In en, this message translates to:
  /// **'Backs up filaments, spools and print jobs as a JSON file. Importing completely replaces your current inventory. Account data and app settings are not included.'**
  String get backupDescription;

  /// No description provided for @backupBrowserDownload.
  ///
  /// In en, this message translates to:
  /// **'The download was handed over to the browser. Check whether the backup file was saved.'**
  String get backupBrowserDownload;

  /// No description provided for @backupExportError.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be exported. Check your inventory and available storage.'**
  String get backupExportError;

  /// No description provided for @backupUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Backup is currently unavailable. Wait until your inventory and sign-in are ready. If syncing failed, reload your inventory.'**
  String get backupUnavailable;

  /// No description provided for @backupWorking.
  ///
  /// In en, this message translates to:
  /// **'Processing backup…'**
  String get backupWorking;

  /// No description provided for @backupReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your entire inventory?'**
  String get backupReplaceTitle;

  /// No description provided for @backupReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'This import replaces all current filaments, spools and print jobs. Inventories are not merged. Even an empty backup replaces your current inventory.'**
  String get backupReplaceWarning;

  /// No description provided for @backupCurrentCounts.
  ///
  /// In en, this message translates to:
  /// **'Current: {filamentCount} filaments, {jobCount} print jobs.'**
  String backupCurrentCounts(int filamentCount, int jobCount);

  /// No description provided for @backupIncomingCounts.
  ///
  /// In en, this message translates to:
  /// **'Backup: {filamentCount} filaments, {jobCount} print jobs.'**
  String backupIncomingCounts(int filamentCount, int jobCount);

  /// No description provided for @backupExportBeforeReplace.
  ///
  /// In en, this message translates to:
  /// **'Create a current backup before replacing your inventory. The import cannot simply be undone.'**
  String get backupExportBeforeReplace;

  /// No description provided for @backupReplaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace inventory'**
  String get backupReplaceAction;

  /// No description provided for @backupFileSizeError.
  ///
  /// In en, this message translates to:
  /// **'The backup file is too large. The maximum is 10 MiB per file.'**
  String get backupFileSizeError;

  /// No description provided for @backupInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid or damaged backup file. Your inventory has not been changed.'**
  String get backupInvalidFile;

  /// No description provided for @backupCloudSizeError.
  ///
  /// In en, this message translates to:
  /// **'The backup is too large for cloud storage. The import was stopped before saving.'**
  String get backupCloudSizeError;

  /// No description provided for @backupRestoreNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Restoration could not be confirmed. Check your sign-in and inventory. If a cloud error occurred, syncing may still be pending. Do not import the file again before checking your inventory.'**
  String get backupRestoreNotConfirmed;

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
  /// **'A backup lets you save your filaments, spools and print jobs. Account data and app settings are not included.'**
  String get helpBackupIntroduction;

  /// No description provided for @helpBackupCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a Backup'**
  String get helpBackupCreateTitle;

  /// No description provided for @helpBackupCreateContent.
  ///
  /// In en, this message translates to:
  /// **'Export a JSON file regularly. In the browser, check that the file has actually downloaded after exporting.'**
  String get helpBackupCreateContent;

  /// No description provided for @helpBackupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore a Backup'**
  String get helpBackupRestoreTitle;

  /// No description provided for @helpBackupRestoreContent.
  ///
  /// In en, this message translates to:
  /// **'Select a backup file. FilaLog checks the file and displays the numbers of existing and incoming filaments and print jobs. Your current inventory is replaced only after you confirm, even by an empty backup. Create a current backup first.'**
  String get helpBackupRestoreContent;

  /// No description provided for @helpBackupFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup File'**
  String get helpBackupFileTitle;

  /// No description provided for @helpBackupFileContent.
  ///
  /// In en, this message translates to:
  /// **'Keep your backup file in a secure place. It may contain personal storage locations, project names or costs. Only share it intentionally.'**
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
  /// **'Tip: Keep several recent backups separately. A damaged file cannot be restored. Cloud accounts have an additional size limit.'**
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
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyUpdated.
  ///
  /// In en, this message translates to:
  /// **'18.12.2026'**
  String get privacyPolicyUpdated;

  /// No description provided for @privacyPolicyResponsible.
  ///
  /// In en, this message translates to:
  /// **'Controller and scope'**
  String get privacyPolicyResponsible;

  /// No description provided for @privacyPolicyResponsibleLabel.
  ///
  /// In en, this message translates to:
  /// **'Controller for FilaLog'**
  String get privacyPolicyResponsibleLabel;

  /// No description provided for @privacyPolicyResponsibleName.
  ///
  /// In en, this message translates to:
  /// **'Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Germany.'**
  String get privacyPolicyResponsibleName;

  /// No description provided for @privacyPolicyContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyPolicyContact;

  /// No description provided for @privacyPolicyContactMissing.
  ///
  /// In en, this message translates to:
  /// **'support@filalog.de. This notice covers FilaLog on the web (filalog.de) and as an Android app, including guest mode, accounts, Premium and public information pages.'**
  String get privacyPolicyContactMissing;

  /// No description provided for @privacyPolicyTechnicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical operation and security'**
  String get privacyPolicyTechnicalTitle;

  /// No description provided for @privacyPolicyHostingTitle.
  ///
  /// In en, this message translates to:
  /// **'Hosting and access'**
  String get privacyPolicyHostingTitle;

  /// No description provided for @privacyPolicyHostingContent.
  ///
  /// In en, this message translates to:
  /// **'When you access the website or the app makes network requests, the services involved process information including IP address, time, requested resources, browser or device information and technical response or error data. Firebase Hosting, Authentication, Cloud Firestore and Cloud Functions provide the website, sign-in, synchronisation and backend functions. Purposes are service delivery, troubleshooting, stability and abuse prevention. The legal basis is Article 6(1)(b) GDPR where necessary for the requested service, otherwise Article 6(1)(f) for the legitimate interest in secure and reliable operation.'**
  String get privacyPolicyHostingContent;

  /// No description provided for @privacyPolicyAppCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'App Check and security checks'**
  String get privacyPolicyAppCheckTitle;

  /// No description provided for @privacyPolicyAppCheckContent.
  ///
  /// In en, this message translates to:
  /// **'Firebase App Check helps protect backend services from unauthorised access. Depending on the platform and active configuration, reCAPTCHA on the web and Google Play Integrity on Android may be used. This involves technical app and device information, integrity evidence, IP addresses and verification tokens. The purpose is security and abuse prevention (Article 6(1)(f) GDPR). Where terminal equipment is accessed, the exemption under section 25(2) TDDDG applies only if the access is strictly necessary for the service explicitly requested.'**
  String get privacyPolicyAppCheckContent;

  /// No description provided for @privacyPolicyExternalResourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'External technical resources'**
  String get privacyPolicyExternalResourcesTitle;

  /// No description provided for @privacyPolicyExternalResourcesContent.
  ///
  /// In en, this message translates to:
  /// **'The web app loads technical libraries from Google/Firebase services and the Paddle payment SDK. The Paddle SDK may load as soon as the app is opened, not only when a purchase is made. Connection data is transmitted to the respective providers; their software may also access browser storage. Merely opening the page does not constitute consent to optional analytics or other non-essential terminal equipment access. Where such processing requires consent, it may take place only after valid consent (Article 6(1)(a) GDPR and section 25(1) TDDDG).'**
  String get privacyPolicyExternalResourcesContent;

  /// No description provided for @privacyPolicyStoredDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Local data, guest mode and settings'**
  String get privacyPolicyStoredDataTitle;

  /// No description provided for @privacyPolicyLocalDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory and print jobs'**
  String get privacyPolicyLocalDataTitle;

  /// No description provided for @privacyPolicyLocalDataContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog stores your entered filament and spool data, such as material, manufacturer, colour, density, weights, prices, storage positions and printing temperatures, as well as print jobs, project names, consumption, calculation and cost data locally in the app or browser. Free-text fields may contain personal data. Enter only the information you need. When using an account, inventory data is also synchronised as described below. Processing serves the requested management and calculation functions (Article 6(1)(b) GDPR).'**
  String get privacyPolicyLocalDataContent;

  /// No description provided for @privacyPolicyGuestModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest mode and trial'**
  String get privacyPolicyGuestModeTitle;

  /// No description provided for @privacyPolicyGuestModeContent.
  ///
  /// In en, this message translates to:
  /// **'Guest mode is available without registration; guest inventory is managed locally. Technical network data may still be processed. The start and prior use of the free trial are stored locally to determine access entitlement. Upon registration, the previous trial start may be transferred to the account. Trial information may remain stored beyond the end of the trial to take account of prior use. Purposes are providing the trial and preventing repeated use (Article 6(1)(b) or (f) GDPR).'**
  String get privacyPolicyGuestModeContent;

  /// No description provided for @privacyPolicyDeviceStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Device storage and backups'**
  String get privacyPolicyDeviceStorageTitle;

  /// No description provided for @privacyPolicyDeviceStorageContent.
  ///
  /// In en, this message translates to:
  /// **'The app uses local storage for inventory, preferences (such as language and theme), sessions, trial information and local synchronisation backups. The selected language may be stored in the browser on information pages. Access to terminal equipment storage that is strictly necessary for explicitly requested functions is based on section 25(2) TDDDG; consent to other access, where required, is governed by section 25(1) TDDDG. Further processing of personal data is based on Article 6(1)(b) GDPR for the requested service or (f) for necessary security purposes. You manage exported backup files yourself. Local data generally remains stored until the intended cleanup, modification or deletion via the app, browser or device.'**
  String get privacyPolicyDeviceStorageContent;

  /// No description provided for @privacyPolicyAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account and synchronisation'**
  String get privacyPolicyAccountTitle;

  /// No description provided for @privacyPolicyUserAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration and sign-in'**
  String get privacyPolicyUserAccountTitle;

  /// No description provided for @privacyPolicyUserAccountContent.
  ///
  /// In en, this message translates to:
  /// **'Firebase Authentication processes the account identifier (UID), email address, sign-in method, verification status, creation and sign-in information and session tokens. For email sign-in, your password is transmitted to Firebase Authentication for authentication. FilaLog does not maintain its own password database. The data is necessary for the account, email verification, secure sign-in, reauthentication and access checks (Article 6(1)(b) GDPR; security processing under (f)).'**
  String get privacyPolicyUserAccountContent;

  /// No description provided for @privacyPolicyGoogleSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Optional Google sign-in'**
  String get privacyPolicyGoogleSignInTitle;

  /// No description provided for @privacyPolicyGoogleSignInContent.
  ///
  /// In en, this message translates to:
  /// **'If you choose Google to sign in or register, authentication is handled by Google and Firebase. Depending on the permissions granted, the Google account identifier, email address, supplied basic profile information and sign-in tokens are processed. FilaLog does not receive your Google password. The data serves your chosen sign-in method and account association (Article 6(1)(b) GDPR). Google’s own processing is governed by its privacy policy. You can use email sign-in instead.'**
  String get privacyPolicyGoogleSignInContent;

  /// No description provided for @privacyPolicySyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud synchronisation'**
  String get privacyPolicySyncTitle;

  /// No description provided for @privacyPolicySyncContent.
  ///
  /// In en, this message translates to:
  /// **'With a registered account, filament, spool and print job data is associated with your UID and stored in Cloud Firestore so it is available on supported devices. Existing guest data may be transferred when an account is created. Local account-related backups and pending changes help with temporary connectivity issues and reauthentication. Processing serves contractual performance (Article 6(1)(b) GDPR). Without the necessary account and inventory information, account functions or synchronisation cannot be provided; local guest use remains possible within the available entitlement.'**
  String get privacyPolicySyncContent;

  /// No description provided for @privacyPolicyPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium, payments and contract management'**
  String get privacyPolicyPremiumTitle;

  /// No description provided for @privacyPolicyPaddleTitle.
  ///
  /// In en, this message translates to:
  /// **'Web subscriptions through Paddle'**
  String get privacyPolicyPaddleTitle;

  /// No description provided for @privacyPolicyPaddleContent.
  ///
  /// In en, this message translates to:
  /// **'Web purchases are made through Paddle as reseller (Merchant of Record). Paddle processes purchase, payment, billing, contact and transaction data in particular for its own purchase contract. For association and verification, FilaLog receives or processes checkout references, UID-related mappings, purchase and subscription identifiers, plan, amount, currency, status, term information and refund information. A checkout reference is valid for a limited time; expiry is not the same as immediate deletion. Paddle’s checkout details and privacy information apply to Paddle as seller.'**
  String get privacyPolicyPaddleContent;

  /// No description provided for @privacyPolicyGooglePlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Android subscriptions through Google Play'**
  String get privacyPolicyGooglePlayTitle;

  /// No description provided for @privacyPolicyGooglePlayContent.
  ///
  /// In en, this message translates to:
  /// **'For Android purchases, Google Play processes purchase and payment data under the applicable store terms. To associate purchases with the FilaLog account, processing includes a derived account identifier, purchase tokens for server-side verification, purchase and subscription information, plan and term. Server records also use hashes of purchase tokens. Status notifications from Google enable verification of renewals, cancellations and changes to access entitlement. The specific seller is identified in the purchase process. Hashes and purchase identifiers are not automatically anonymous.'**
  String get privacyPolicyGooglePlayContent;

  /// No description provided for @privacyPolicyPaymentPurposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Activation and purchase records'**
  String get privacyPolicyPaymentPurposeTitle;

  /// No description provided for @privacyPolicyPaymentPurposeContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog uses this data to activate, restore and verify Premium, handle purchase-related enquiries and detect incorrect associations or abuse. Legal bases are Article 6(1)(b) GDPR for contractual performance, (f) for secure and traceable purchase association, and (c) where statutory retention obligations apply. Purchase records used for statistics may also contain amounts, statuses, refunds and provider identifiers. You enter payment details with the respective provider, not in a separate FilaLog payment form. New purchases are offered through Paddle or Google Play; PayPal is not a current purchase route.'**
  String get privacyPolicyPaymentPurposeContent;

  /// No description provided for @privacyPolicyMonitoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Operational data and usage statistics'**
  String get privacyPolicyMonitoringTitle;

  /// No description provided for @privacyPolicyHistoricalStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Existing operational and statistical data'**
  String get privacyPolicyHistoricalStatsTitle;

  /// No description provided for @privacyPolicyHistoricalStatsContent.
  ///
  /// In en, this message translates to:
  /// **'Existing account, inventory and purchase data may be evaluated into aggregate figures for operation, troubleshooting and product development (Article 6(1)(f) GDPR where necessary and where your interests do not override those interests). Earlier app versions also recorded guest identifiers, app starts and usage states. Older server-side records may remain; a technical identifier alone does not make them anonymous. The new app version no longer uses the former guest tracking calls to store new statistical data. This does not automatically delete historical records.'**
  String get privacyPolicyHistoricalStatsContent;

  /// No description provided for @privacyPolicyMonitoringV2Title.
  ///
  /// In en, this message translates to:
  /// **'Prepared but not yet enabled monitoring'**
  String get privacyPolicyMonitoringV2Title;

  /// No description provided for @privacyPolicyMonitoringV2Content.
  ///
  /// In en, this message translates to:
  /// **'The new Monitoring V2 is prepared but disabled in this version. If enabled later, it is intended to aggregate events such as app starts, page views and feature actions into daily counts using an event identifier, platform and, where applicable, page name. It is not intended for individual usage profiles or persistent guest identifiers. For signed-in requests, the UID may be used on the server for access and deletion checks. The planned daily counts contain no UID; a hash with a 48-hour expiry is intended to identify duplicate events. This does not guarantee actual deletion after exactly 48 hours. Before activation, actual processing and legal bases will be specified and required consent obtained. Technical operational logs are separate.'**
  String get privacyPolicyMonitoringV2Content;

  /// No description provided for @privacyPolicyQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Support, cancellation and withdrawal'**
  String get privacyPolicyQuestionsTitle;

  /// No description provided for @privacyPolicyQuestionsContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact by email or letter'**
  String get privacyPolicyQuestionsContactTitle;

  /// No description provided for @privacyPolicyQuestionsContactContent.
  ///
  /// In en, this message translates to:
  /// **'When you contact FilaLog, we process your email address or contact details, message, voluntarily supplied information and, where applicable, case or purchase identifiers. The existing mailbox support@filalog.de is operated through STRATO. Purposes are handling your request and, where applicable, contract management, safeguarding statutory rights and documenting communication. Legal bases are Article 6(1)(b) GDPR for contractual enquiries, (c) for legal obligations and (f) for other legitimate support and documentation interests. Please do not send passwords or full payment details. When using sellers’ cancellation or withdrawal routes, their privacy information applies.'**
  String get privacyPolicyQuestionsContactContent;

  /// No description provided for @privacyPolicyDirectWithdrawalTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepared direct withdrawal form'**
  String get privacyPolicyDirectWithdrawalTitle;

  /// No description provided for @privacyPolicyDirectWithdrawalContent.
  ///
  /// In en, this message translates to:
  /// **'The additional electronic FilaLog withdrawal form has not yet been released. If released later, the intended data includes name, contract or part of contract, confirmation email, language, case reference, declaration and server-side receipt time for handling and evidence. The declaration and separate delivery states are intended to be stored in Firestore, with a confirmation and internal notification sent through the existing STRATO mailbox. A declaration fingerprint, pseudonymous recipient key and recipient/global counters are intended to prevent duplicate submissions and abuse, without storing the raw IP in those counters. Infrastructure logs may independently contain IP addresses. Before activation, the specific legal bases, recipients and retention will be determined; intended bases are statutory obligations, contractual handling and necessary abuse prevention and evidence interests (Article 6(1)(c), (b) or (f) GDPR). Until then, consumers use the available seller routes or, for direct FilaLog contracts, email or letter.'**
  String get privacyPolicyDirectWithdrawalContent;

  /// No description provided for @privacyPolicyRecipientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipients and international data processing'**
  String get privacyPolicyRecipientsTitle;

  /// No description provided for @privacyPolicyNoSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Service providers and other recipients'**
  String get privacyPolicyNoSharingTitle;

  /// No description provided for @privacyPolicyNoSharingContent.
  ///
  /// In en, this message translates to:
  /// **'Firebase/Google Cloud services (Google) are used for technical provision, and STRATO GmbH for the email mailbox. Where they process data on our behalf, the relevant processor requirements under Article 28 GDPR apply. Google may also be a controller for its own service data and Google sign-in. Paddle and Google Play process purchase and payment data for their own processing and contractual obligations in particular. The specific provider and seller entity is identified in the respective contractual information. Additional recipients may be involved in particular for statutory disclosure obligations or where necessary to establish or defend legal claims.'**
  String get privacyPolicyNoSharingContent;

  /// No description provided for @privacyPolicyRegionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage locations and transfers'**
  String get privacyPolicyRegionsTitle;

  /// No description provided for @privacyPolicyRegionsContent.
  ///
  /// In en, this message translates to:
  /// **'The FilaLog Firestore database is located in European multi-region eur3; backend Functions are configured for europe-west1. This does not mean that all data is processed exclusively in the EU. According to Firebase, Authentication is operated in the United States. Other infrastructure, hosting, support and payment services may also process data outside the EEA. Transfers subject to Chapter V GDPR are governed by the applicable adequacy decisions (such as the EU-US Data Privacy Framework for appropriately certified recipients) or suitable safeguards such as EU standard contractual clauses. You may request details of the applicable safeguards and, where appropriate, a copy via support@filalog.de.'**
  String get privacyPolicyRegionsContent;

  /// No description provided for @privacyPolicyProviderPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Providers’ privacy information'**
  String get privacyPolicyProviderPrivacyTitle;

  /// No description provided for @privacyPolicyProviderPrivacyContent.
  ///
  /// In en, this message translates to:
  /// **'Further information: Firebase – https://firebase.google.com/support/privacy; Google (including Google sign-in and Google Play) – https://policies.google.com/privacy?hl=en; Paddle – https://www.paddle.com/legal/privacy; STRATO – https://www.strato.de/datenschutz/. These providers describe their own processing, rights and, where applicable, international transfers.'**
  String get privacyPolicyProviderPrivacyContent;

  /// No description provided for @privacyPolicyRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Retention and account deletion'**
  String get privacyPolicyRetentionTitle;

  /// No description provided for @privacyPolicyRetentionGeneralTitle.
  ///
  /// In en, this message translates to:
  /// **'Retention periods'**
  String get privacyPolicyRetentionGeneralTitle;

  /// No description provided for @privacyPolicyRetentionGeneralContent.
  ///
  /// In en, this message translates to:
  /// **'Account and inventory data is generally needed for the duration of account use. Other data depends on its purpose: as long as trial or purchase entitlement needs to be established, an enquiry or contractual matter handled, a security incident investigated or a legal obligation met. Where evidence or legal defence is necessary, data may be retained until the evidential purpose ends or applicable statutory retention or limitation periods expire. Provider backups and infrastructure logs are deleted under the applicable service retention and deletion rules. Firebase describes Authentication IP logs lasting a few weeks and Hosting IP data lasting a few months; these are not general retention periods for all FilaLog data.'**
  String get privacyPolicyRetentionGeneralContent;

  /// No description provided for @privacyPolicyAccountDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting your FilaLog account'**
  String get privacyPolicyAccountDeletionTitle;

  /// No description provided for @privacyPolicyAccountDeletionContent.
  ///
  /// In en, this message translates to:
  /// **'You can delete your account using the designated deletion function after reauthentication. The procedure is designed to remove the Firebase sign-in account, associated cloud inventory, print jobs, purchase/subscription mappings and clearly account-related monitoring data. If disrupted, deletion may be resumed through a recovery process. Local account-related cloud backups are cleaned up after confirmed deletion; separately exported backups, other accounts’ backups or independent guest data and preferences may remain. Deleting your account does not automatically terminate the subscription with the seller. You may also contact support@filalog.de independently of this process.'**
  String get privacyPolicyAccountDeletionContent;

  /// No description provided for @privacyPolicyRemainingDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Data that may remain after account deletion'**
  String get privacyPolicyRemainingDataTitle;

  /// No description provided for @privacyPolicyRemainingDataContent.
  ///
  /// In en, this message translates to:
  /// **'Technical deletion records with account identifier, status and timestamps protect against unintended recreation and enable secure confirmation or recovery. Purchase statistics may remain without a direct UID association but may still contain identifiable transaction references. Older guest statistics that cannot reliably be associated with the account and aggregate counters are not automatically removed by account deletion. Necessary purchase, support and contractual evidence, particularly for legal obligations or legal claims, remains stored for its specific purpose (Article 6(1)(c) or (f) GDPR). Such data does not become anonymous merely by removing the UID or through hashing. Records held by the respective seller, its backups and other independent processing are not automatically deleted. You can submit additional deletion requests through support.'**
  String get privacyPolicyRemainingDataContent;

  /// No description provided for @privacyPolicyRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your rights and supervisory authority'**
  String get privacyPolicyRightsTitle;

  /// No description provided for @privacyPolicyRightsLabel.
  ///
  /// In en, this message translates to:
  /// **'Access, rectification, erasure and other rights'**
  String get privacyPolicyRightsLabel;

  /// No description provided for @privacyPolicyRightsContent.
  ///
  /// In en, this message translates to:
  /// **'Subject to the GDPR, you have rights of access (Article 15), rectification (Article 16), erasure (Article 17), restriction (Article 18) and data portability (Article 20). Where processing relies on consent, you may withdraw it at any time with effect for the future; prior lawful processing remains unaffected. To exercise your rights, contact support@filalog.de. Proportionate identity verification may be required to protect your data.'**
  String get privacyPolicyRightsContent;

  /// No description provided for @privacyPolicyObjectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Right to object (Article 21 GDPR)'**
  String get privacyPolicyObjectionTitle;

  /// No description provided for @privacyPolicyObjectionContent.
  ///
  /// In en, this message translates to:
  /// **'You may object at any time to processing based on Article 6(1)(f) GDPR on grounds relating to your particular situation. Such processing will then stop unless compelling legitimate grounds override your interests or the processing serves the establishment, exercise or defence of legal claims. You may object to processing for direct marketing at any time without giving a reason.'**
  String get privacyPolicyObjectionContent;

  /// No description provided for @privacyPolicyAutomatedAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Provision of data and automated access checks'**
  String get privacyPolicyAutomatedAccessTitle;

  /// No description provided for @privacyPolicyAutomatedAccessContent.
  ///
  /// In en, this message translates to:
  /// **'Required account, trial and purchase data is used automatically to check the agreed entitlement and grant or restrict access. Without this information, the requested account or Premium functions cannot be provided. The check is based on entitlement status and purchase evidence, not on an individual advertising or behavioural profile. If you believe an access decision is incorrect or would like a person to review it, contact support@filalog.de. Voluntary information and non-essential consent are not prerequisites for using necessary functions.'**
  String get privacyPolicyAutomatedAccessContent;

  /// No description provided for @privacyPolicyComplaintTitle.
  ///
  /// In en, this message translates to:
  /// **'Right to lodge a complaint'**
  String get privacyPolicyComplaintTitle;

  /// No description provided for @privacyPolicyComplaintContent.
  ///
  /// In en, this message translates to:
  /// **'Under Article 77 GDPR you have the right to lodge a complaint with a data protection supervisory authority, in particular in the place of your habitual residence, place of work or alleged infringement. For FilaLog’s location, the State Commissioner for Data Protection and Freedom of Information of North Rhine-Westphalia (LDI NRW), https://www.ldi.nrw.de/, is a relevant authority.'**
  String get privacyPolicyComplaintContent;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @termsOfServiceScope.
  ///
  /// In en, this message translates to:
  /// **'Provider and scope'**
  String get termsOfServiceScope;

  /// No description provided for @termsOfServiceProviderTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get termsOfServiceProviderTitle;

  /// No description provided for @termsOfServiceProviderContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog is provided by Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Germany. You can contact FilaLog at support@filalog.de.'**
  String get termsOfServiceProviderContent;

  /// No description provided for @termsOfServiceAppUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Scope of service'**
  String get termsOfServiceAppUsageTitle;

  /// No description provided for @termsOfServiceAppUsageContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog helps you manage filaments, spools and print jobs, analyse stock and calculate printing costs. With a registered FilaLog account, you can synchronise your inventory data across supported platforms. The agreed scope of service applies.'**
  String get termsOfServiceAppUsageContent;

  /// No description provided for @termsOfServiceAgreementTitle.
  ///
  /// In en, this message translates to:
  /// **'Application of these terms'**
  String get termsOfServiceAgreementTitle;

  /// No description provided for @termsOfServiceAgreementContent.
  ///
  /// In en, this message translates to:
  /// **'These terms govern use of FilaLog to the extent that they have been validly agreed. Merely opening the app or this page does not constitute separate consent to new or amended contractual terms. Statutory rights and validly agreed individual arrangements take precedence. Purchases through Paddle or Google Play are also subject to the applicable purchase terms.'**
  String get termsOfServiceAgreementContent;

  /// No description provided for @termsOfServiceMembership.
  ///
  /// In en, this message translates to:
  /// **'Trial, Premium and termination'**
  String get termsOfServiceMembership;

  /// No description provided for @termsOfServiceTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get termsOfServiceTrialTitle;

  /// No description provided for @termsOfServiceTrialContent.
  ///
  /// In en, this message translates to:
  /// **'New eligible users can try FilaLog free of charge for seven days, including in guest mode. A trial already used may be taken into account upon registration. The trial does not automatically become paid. After it ends, continued regular use requires valid Premium or another entitlement.'**
  String get termsOfServiceTrialContent;

  /// No description provided for @termsOfServicePurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase and activation'**
  String get termsOfServicePurchaseTitle;

  /// No description provided for @termsOfServicePurchaseContent.
  ///
  /// In en, this message translates to:
  /// **'A paid subscription arises only through a separately confirmed purchase. For web purchases, Paddle sells access as reseller; Android purchases through Google Play billing are subject to the applicable Google Play purchase terms. FilaLog remains the provider of the app. The seller, total price, billing period and purchase terms are specified in the relevant purchase process. Premium is assigned to the associated FilaLog account after purchase data is verified.'**
  String get termsOfServicePurchaseContent;

  /// No description provided for @termsOfServiceDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Term and renewal'**
  String get termsOfServiceDurationTitle;

  /// No description provided for @termsOfServiceDurationContent.
  ///
  /// In en, this message translates to:
  /// **'Depending on the platform and plan, monthly or annual billing may be available. Subscriptions may renew automatically under the purchase agreement and applicable law. Mandatory statutory rights, including any applicable right to terminate with shorter notice after the initial term, remain unaffected. Further plan information is available under “Premium & Subscription”.'**
  String get termsOfServiceDurationContent;

  /// No description provided for @termsOfServiceCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellation, withdrawal and refunds'**
  String get termsOfServiceCancellationTitle;

  /// No description provided for @termsOfServiceCancellationContent.
  ///
  /// In en, this message translates to:
  /// **'Manage web subscriptions through Paddle and Android subscriptions through Google Play. Cancellation at the end of the paid period generally stops further automatic renewals. Statutory rights to earlier termination remain unaffected. Withdrawal and refunds are separate matters. Use the relevant cancellation, withdrawal and refund information and access options. Opening a link alone does not submit a cancellation or withdrawal.'**
  String get termsOfServiceCancellationContent;

  /// No description provided for @termsOfServiceUserObligations.
  ///
  /// In en, this message translates to:
  /// **'Account, data and permitted use'**
  String get termsOfServiceUserObligations;

  /// No description provided for @termsOfServiceAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'User account'**
  String get termsOfServiceAccountTitle;

  /// No description provided for @termsOfServiceAccountContent.
  ///
  /// In en, this message translates to:
  /// **'Protect your account credentials. If you suspect unauthorised use, contact support. Inventory data in guest mode is managed locally; existing guest data can be transferred to your account when you register.'**
  String get termsOfServiceAccountContent;

  /// No description provided for @termsOfServiceResponsibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your input and backups'**
  String get termsOfServiceResponsibilityTitle;

  /// No description provided for @termsOfServiceResponsibilityContent.
  ///
  /// In en, this message translates to:
  /// **'Take care to enter accurate information, particularly weights, prices, material data and print jobs. Calculations are based on stored values and may differ from actual consumption or costs. Use the available backup options for important data. FilaLog’s statutory obligations and your rights in the event of defects remain unaffected.'**
  String get termsOfServiceResponsibilityContent;

  /// No description provided for @termsOfServiceMisuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Permitted use'**
  String get termsOfServiceMisuseTitle;

  /// No description provided for @termsOfServiceMisuseContent.
  ///
  /// In en, this message translates to:
  /// **'Use FilaLog lawfully. In particular, do not access other people’s accounts without authorisation, bypass access restrictions to other people’s data or deliberately interfere with the security or operation of the app. Actions permitted by law remain permitted.'**
  String get termsOfServiceMisuseContent;

  /// No description provided for @termsOfServiceDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account'**
  String get termsOfServiceDeletionTitle;

  /// No description provided for @termsOfServiceDeletionContent.
  ///
  /// In en, this message translates to:
  /// **'You can delete your FilaLog account using the designated function. Back up any data you need beforehand. Deleting your account or uninstalling the app does not automatically end a paid subscription; cancel it separately with the seller if you wish to prevent further renewals. This does not restrict your right to delete your account. Details on data processing and retention are provided in the privacy policy.'**
  String get termsOfServiceDeletionContent;

  /// No description provided for @termsOfServiceLicensesRights.
  ///
  /// In en, this message translates to:
  /// **'Licences and usage rights'**
  String get termsOfServiceLicensesRights;

  /// No description provided for @termsOfServiceCopyrightTitle.
  ///
  /// In en, this message translates to:
  /// **'Right to use FilaLog'**
  String get termsOfServiceCopyrightTitle;

  /// No description provided for @termsOfServiceCopyrightContent.
  ///
  /// In en, this message translates to:
  /// **'You may use FilaLog for your own purposes within the scope of your valid entitlement. Rights in FilaLog’s own components and third-party rights remain with their respective holders. Manufacturer information, trademarks and external data sources are not claimed wholesale as FilaLog’s property.'**
  String get termsOfServiceCopyrightContent;

  /// No description provided for @termsOfServiceNoDistributionTitle.
  ///
  /// In en, this message translates to:
  /// **'Copying and licences'**
  String get termsOfServiceNoDistributionTitle;

  /// No description provided for @termsOfServiceNoDistributionContent.
  ///
  /// In en, this message translates to:
  /// **'Copying, modifying and distributing protected components requires permission unless already permitted by law or by a licence. In particular, statutory rights relating to the use of computer programs and the licences of open-source components remain unaffected.'**
  String get termsOfServiceNoDistributionContent;

  /// No description provided for @termsOfServiceUserDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own content'**
  String get termsOfServiceUserDataTitle;

  /// No description provided for @termsOfServiceUserDataContent.
  ///
  /// In en, this message translates to:
  /// **'Existing rights in content you enter remain with the respective rights holders. FilaLog claims no exclusive copyright in that content. Your input is processed to provide the agreed functions and for the purposes described in the privacy policy; these terms do not grant FilaLog an unrestricted licence to exploit your data.'**
  String get termsOfServiceUserDataContent;

  /// No description provided for @termsOfServiceChanges.
  ///
  /// In en, this message translates to:
  /// **'Updates and consumer rights'**
  String get termsOfServiceChanges;

  /// No description provided for @termsOfServiceUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes to the service and terms'**
  String get termsOfServiceUpdatesTitle;

  /// No description provided for @termsOfServiceUpdatesContent.
  ///
  /// In en, this message translates to:
  /// **'Required updates, including security updates, are governed by statutory obligations. Further changes to digital services are permissible only under the applicable statutory and contractual conditions. Changes to these terms do not become binding merely through publication or continued use. Where consent is required, it must be validly obtained.'**
  String get termsOfServiceUpdatesContent;

  /// No description provided for @termsOfServiceConsumerRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statutory rights for digital products'**
  String get termsOfServiceConsumerRightsTitle;

  /// No description provided for @termsOfServiceConsumerRightsContent.
  ///
  /// In en, this message translates to:
  /// **'Your statutory consumer rights relating to failure to supply, defects, required updates and modifications remain unaffected. Where the legal conditions are met, remedies may include bringing the product into conformity, a price reduction, termination and damages. These rights are not categorically excluded by the trial or use under a free-of-charge contract.'**
  String get termsOfServiceConsumerRightsContent;

  /// No description provided for @termsOfServiceFinalProvisions.
  ///
  /// In en, this message translates to:
  /// **'Liability, contact and applicable law'**
  String get termsOfServiceFinalProvisions;

  /// No description provided for @termsOfServiceLiabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Liability and calculation information'**
  String get termsOfServiceLiabilityTitle;

  /// No description provided for @termsOfServiceLiabilityContent.
  ///
  /// In en, this message translates to:
  /// **'Liability is governed by statutory law. FilaLog provides management and calculation tools but does not control a 3D printer or verify the suitability of materials or parts for a particular purpose. Follow current manufacturer instructions. These notes do not exclude statutory liability or statutory rights in the event of defects.'**
  String get termsOfServiceLiabilityContent;

  /// No description provided for @termsOfServiceSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support and further information'**
  String get termsOfServiceSupportTitle;

  /// No description provided for @termsOfServiceSupportContent.
  ///
  /// In en, this message translates to:
  /// **'For questions about the app, your account or Premium activation, contact support@filalog.de. For purchase-related questions, the relevant seller’s contact channels are also available. Do not send passwords or full payment details. Further details are available in the Premium & Subscription, privacy, withdrawal and refund information.'**
  String get termsOfServiceSupportContent;

  /// No description provided for @termsOfServiceApplicableLawTitle.
  ///
  /// In en, this message translates to:
  /// **'Applicable law'**
  String get termsOfServiceApplicableLawTitle;

  /// No description provided for @termsOfServiceApplicableLawContent.
  ///
  /// In en, this message translates to:
  /// **'Contracts concluded directly with FilaLog are governed by German law to the extent that this choice of law is permitted. If you are a consumer, this does not deprive you of the protection of mandatory provisions of the law that would apply without that choice, in particular the law of your habitual residence where the statutory conditions are met. Purchase contracts with other sellers are subject to their validly agreed terms and applicable law.'**
  String get termsOfServiceApplicableLawContent;

  /// No description provided for @imprint.
  ///
  /// In en, this message translates to:
  /// **'Legal Notice'**
  String get imprint;

  /// No description provided for @imprintUpdated.
  ///
  /// In en, this message translates to:
  /// **'16 December 2026'**
  String get imprintUpdated;

  /// No description provided for @imprintLegalBasis.
  ///
  /// In en, this message translates to:
  /// **'Provider information pursuant to section 5 of the German Digital Services Act (DDG).'**
  String get imprintLegalBasis;

  /// No description provided for @imprintTaxStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'VAT status'**
  String get imprintTaxStatusLabel;

  /// No description provided for @imprintTaxStatusValue.
  ///
  /// In en, this message translates to:
  /// **'Small business under section 19 of the German VAT Act (UStG).'**
  String get imprintTaxStatusValue;

  /// No description provided for @imprintDisputeTitle.
  ///
  /// In en, this message translates to:
  /// **'Consumer dispute resolution'**
  String get imprintDisputeTitle;

  /// No description provided for @imprintDisputeContent.
  ///
  /// In en, this message translates to:
  /// **'I am neither obliged nor willing to participate in dispute resolution proceedings before a consumer arbitration body. Statutory information obligations in individual disputes under section 37 of the German Consumer Dispute Resolution Act (VSBG) remain unaffected.'**
  String get imprintDisputeContent;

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
  /// **'Development and provision of FilaLog as a web application and Android app for managing 3D printing filament and spools, calculating printing costs, managing print jobs, analysing inventory and synchronising cloud data for registered accounts.'**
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
  /// **'Premium and trial'**
  String get premiumMembershipTitle;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Service features'**
  String get premiumTitle;

  /// No description provided for @premiumContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog helps you manage filaments and spools, analyse inventory, calculate print costs and document print jobs. With a registered FilaLog account, you can synchronise inventory data across the supported platforms. Premium entitles you to continue regular use of FilaLog within the agreed service features.'**
  String get premiumContent;

  /// No description provided for @premiumSevenDayTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Free seven-day trial'**
  String get premiumSevenDayTrialTitle;

  /// No description provided for @premiumSevenDayTrialContent.
  ///
  /// In en, this message translates to:
  /// **'Eligible new users can try FilaLog free of charge for seven days, including in guest mode without registering. A trial used previously may be taken into account upon registration. The FilaLog trial is not a paid subscription and does not automatically convert into one.'**
  String get premiumSevenDayTrialContent;

  /// No description provided for @premiumAfterTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Use after the trial'**
  String get premiumAfterTrialTitle;

  /// No description provided for @premiumAfterTrialContent.
  ///
  /// In en, this message translates to:
  /// **'Once your free trial has ended, a valid Premium or other access entitlement is required for continued regular use. A paid subscription starts only through a separate confirmed purchase.'**
  String get premiumAfterTrialContent;

  /// No description provided for @premiumBillingTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans and billing'**
  String get premiumBillingTitle;

  /// No description provided for @premiumWebPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Web version through Paddle'**
  String get premiumWebPlanTitle;

  /// No description provided for @premiumWebPlanContent.
  ///
  /// In en, this message translates to:
  /// **'Indicative price in Germany: €19.99 per year, equivalent to about €1.67 per month. The annual amount is billed annually; the monthly equivalent is not a separate monthly web plan.'**
  String get premiumWebPlanContent;

  /// No description provided for @premiumAndroidPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Android through Google Play'**
  String get premiumAndroidPlanTitle;

  /// No description provided for @premiumAndroidPlanContent.
  ///
  /// In en, this message translates to:
  /// **'Indicative prices in Germany: €2.49 per month or €19.99 per year (equivalent to about €1.67 per month with annual billing). Actual plans and prices may differ by country, currency or offer.'**
  String get premiumAndroidPlanContent;

  /// No description provided for @premiumTotalPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Total price and payment methods'**
  String get premiumTotalPriceTitle;

  /// No description provided for @premiumTotalPriceContent.
  ///
  /// In en, this message translates to:
  /// **'Before purchasing, check the actual displayed total including applicable taxes, the billing period, the available payment methods and the seller’s purchase terms. With a recurring plan, the agreed charges apply to each billing period while the subscription continues.'**
  String get premiumTotalPriceContent;

  /// No description provided for @premiumPurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase and activation'**
  String get premiumPurchaseTitle;

  /// No description provided for @premiumPaymentProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller and purchasing channel'**
  String get premiumPaymentProcessingTitle;

  /// No description provided for @premiumPaymentProcessingContent.
  ///
  /// In en, this message translates to:
  /// **'For web purchases, Paddle sells access as a reseller (merchant of record). Android purchases through Google Play billing are governed by the Google Play terms. In the European Economic Area, Google Commerce Limited is the contracting party for such purchases. FilaLog remains the app provider. See your purchase documents for the applicable seller and purchase details.'**
  String get premiumPaymentProcessingContent;

  /// No description provided for @premiumActivationTitle.
  ///
  /// In en, this message translates to:
  /// **'Linking to your FilaLog account'**
  String get premiumActivationTitle;

  /// No description provided for @premiumActivationContent.
  ///
  /// In en, this message translates to:
  /// **'Before purchasing, sign in with the FilaLog account to which Premium should be linked. Access is activated after verification of the purchase and subscription data. The entitlement linked to the account is taken into account when accessing FilaLog on supported platforms. If access is not activated, contact support with the order ID or purchase receipt. Do not send full payment details.'**
  String get premiumActivationContent;

  /// No description provided for @premiumRestorationTitle.
  ///
  /// In en, this message translates to:
  /// **'Existing purchases and receipts'**
  String get premiumRestorationTitle;

  /// No description provided for @premiumRestorationContent.
  ///
  /// In en, this message translates to:
  /// **'If you already have a valid Google Play subscription, you can use the Restore purchases feature in the Android app. Use the relevant Google Play account and the associated FilaLog account. Web subscriptions are verified based on their link to the FilaLog account. Keep the seller’s purchase confirmation and do not buy again simply because activation is delayed. Contact support if there is an account-linking issue or your account has been deleted.'**
  String get premiumRestorationContent;

  /// No description provided for @premiumMembershipTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Duration and renewal'**
  String get premiumMembershipTermsTitle;

  /// No description provided for @premiumDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing period and automatic renewal'**
  String get premiumDurationTitle;

  /// No description provided for @premiumDurationContent.
  ///
  /// In en, this message translates to:
  /// **'Depending on the plan, Premium is billed monthly or annually. A subscription may renew automatically for a charge unless it has been terminated. Actual duration, renewal timing and conditions are governed by the purchase contract and applicable law. Mandatory statutory rights, including any applicable right to terminate with shorter notice after an initial term, remain unaffected.'**
  String get premiumDurationContent;

  /// No description provided for @premiumPaymentStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment issues and expiry'**
  String get premiumPaymentStatusTitle;

  /// No description provided for @premiumPaymentStatusContent.
  ///
  /// In en, this message translates to:
  /// **'If a payment fails, a subscription expires or the contract is effectively terminated, the access entitlement may change according to the actual subscription status. If payment issues occur, check the seller’s information. A remaining valid entitlement is to be taken into account. Notifications about changes to prices or terms are governed by applicable statutory and contractual requirements.'**
  String get premiumPaymentStatusContent;

  /// No description provided for @premiumCancellationSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellation and subscription management'**
  String get premiumCancellationSectionTitle;

  /// No description provided for @premiumCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Ending your subscription'**
  String get premiumCancellationTitle;

  /// No description provided for @premiumCancellationContent.
  ///
  /// In en, this message translates to:
  /// **'Manage web subscriptions through Paddle and Android subscriptions through Google Play subscription management. An ordinary cancellation through the seller generally prevents further automatic renewals. When a cancellation takes effect at the end of the paid period, access continues until that point as long as the entitlement remains valid. Earlier termination dates available under applicable law remain unaffected.'**
  String get premiumCancellationContent;

  /// No description provided for @premiumGoogleEarlyCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Special Google Play cancellation option'**
  String get premiumGoogleEarlyCancellationTitle;

  /// No description provided for @premiumGoogleEarlyCancellationContent.
  ///
  /// In en, this message translates to:
  /// **'Google Play offers eligible users in Germany an immediate cancellation option with a partial refund after the original subscription term for subscriptions purchased on or after 1 March 2022 with billing periods longer than one month. Check this option in Google Play subscription management and its refund information. Immediate termination ends the entitlement associated with that subscription. Statutory rights remain unaffected.'**
  String get premiumGoogleEarlyCancellationContent;

  /// No description provided for @premiumPaddleEarlyCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Earlier termination through Paddle'**
  String get premiumPaddleEarlyCancellationTitle;

  /// No description provided for @premiumPaddleEarlyCancellationContent.
  ///
  /// In en, this message translates to:
  /// **'If you purchased a subscription through Paddle and wish to assert a right to earlier termination or a possible partial refund, you can contact Paddle buyer support. FilaLog support can also help with identifying your subscription. Statutory termination and refund rights remain unaffected.'**
  String get premiumPaddleEarlyCancellationContent;

  /// No description provided for @premiumDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deletion and uninstalling'**
  String get premiumDeletionTitle;

  /// No description provided for @premiumDeletionContent.
  ///
  /// In en, this message translates to:
  /// **'Deleting your FilaLog account or uninstalling the app does not automatically cancel an existing subscription. Prevent further paid renewals by cancelling separately with the seller. This does not restrict your right to delete your FilaLog account.'**
  String get premiumDeletionContent;

  /// No description provided for @premiumRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Consumer rights and help'**
  String get premiumRightsTitle;

  /// No description provided for @premiumRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal and refunds'**
  String get premiumRefundTitle;

  /// No description provided for @premiumRefundContent.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal, cancellation and refunds are different processes. Cancellation does not automatically result in a refund in every case. Statutory rights and the seller’s additional refund procedures apply. Further information is available in the withdrawal notice and refund information. Your statutory rights remain unaffected.'**
  String get premiumRefundContent;

  /// No description provided for @premiumUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital services and updates'**
  String get premiumUpdatesTitle;

  /// No description provided for @premiumUpdatesContent.
  ///
  /// In en, this message translates to:
  /// **'Statutory consumer rights for digital products remain in place, including rights relating to defects, failure to supply and required updates including security updates. Changes to a continuously supplied digital service are governed by statutory requirements and applicable contractual terms.'**
  String get premiumUpdatesContent;

  /// No description provided for @premiumSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription support'**
  String get premiumSupportTitle;

  /// No description provided for @premiumSupportContent.
  ///
  /// In en, this message translates to:
  /// **'Contact the seller for questions about payments, invoices, cancellation and refunds. Paddle buyer support: help@paddle.com or paddle.net. Google Play Help: support.google.com/googleplay. For questions about FilaLog, activation and account linking, contact support@filalog.de.'**
  String get premiumSupportContent;

  /// No description provided for @withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Right of Withdrawal'**
  String get withdrawal;

  /// No description provided for @withdrawalExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercising your right of withdrawal'**
  String get withdrawalExerciseTitle;

  /// No description provided for @withdrawalDeclarationTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear declaration'**
  String get withdrawalDeclarationTitle;

  /// No description provided for @withdrawalDeclarationContent.
  ///
  /// In en, this message translates to:
  /// **'If you have a statutory right of withdrawal, you can withdraw from the contract without giving a reason. Clearly communicate your decision to the party responsible for the contract, for example by email or letter. You may also use the electronic withdrawal function where available for your contract. A refund request or ordinary subscription cancellation is not automatically a withdrawal.'**
  String get withdrawalDeclarationContent;

  /// No description provided for @withdrawalElectronicTitle.
  ///
  /// In en, this message translates to:
  /// **'Electronic withdrawal'**
  String get withdrawalElectronicTitle;

  /// No description provided for @withdrawalElectronicContent.
  ///
  /// In en, this message translates to:
  /// **'For electronic withdrawal, provide or confirm your name, the contract concerned and the electronic contact details for receiving confirmation. Your declaration is transmitted only when you submit it using the confirmation function. When using the statutory electronic withdrawal function, you receive prompt confirmation of receipt on a durable medium, including the contents of the declaration and the date and time of receipt. Merely opening a link does not declare withdrawal.'**
  String get withdrawalElectronicContent;

  /// No description provided for @withdrawalChannelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contracting parties and withdrawal channels'**
  String get withdrawalChannelsTitle;

  /// No description provided for @withdrawalPaddleTitle.
  ///
  /// In en, this message translates to:
  /// **'Web subscription through Paddle'**
  String get withdrawalPaddleTitle;

  /// No description provided for @withdrawalPaddleContent.
  ///
  /// In en, this message translates to:
  /// **'Paddle acts as the reseller (merchant of record). Under Paddle’s buyer terms, for purchases from Germany the contracting party is Paddle.com Market Limited, 30 Old Bailey, London, EC4M 7AU, United Kingdom. For eligible EU transactions, Paddle describes a withdrawal function in its customer portal during the withdrawal period. Open the portal using the link in your purchase receipt or paddle.net and select the withdrawal option if shown. You may also clearly declare withdrawal to the seller, for example via help@paddle.com. For other countries, check the seller identified in your receipt.'**
  String get withdrawalPaddleContent;

  /// No description provided for @withdrawalGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'Android subscription through Google Play'**
  String get withdrawalGoogleTitle;

  /// No description provided for @withdrawalGoogleContent.
  ///
  /// In en, this message translates to:
  /// **'For purchases through Google Play billing in the European Economic Area, the contracting party is Google Commerce Limited, Gordon House, Barrow Street, Dublin 4, Ireland. Google Play provides information on withdrawal from digital services and refund procedures. Use the Google account used for the purchase and the order ID. Clearly declare withdrawal to the seller using its withdrawal channels or another unambiguous declaration. Google Play provides a withdrawal form for digital services. Use the linked form or Google Play Help if the form is not accessible. Opening a link does not submit a withdrawal. The seller applicable to your purchase is identified in your purchase documents.'**
  String get withdrawalGoogleContent;

  /// No description provided for @withdrawalFilaLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Contracts directly with FilaLog'**
  String get withdrawalFilaLogTitle;

  /// No description provided for @withdrawalFilaLogContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog is provided by Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Germany. Where you have a contract directly with FilaLog and a right to withdraw from it, you can send your withdrawal to that postal address or support@filalog.de. To withdraw from a purchase contract concluded through Paddle or Google Play, contact the respective seller. FilaLog can help identify your purchase.'**
  String get withdrawalFilaLogContent;

  /// No description provided for @withdrawalAccessAction.
  ///
  /// In en, this message translates to:
  /// **'Withdraw from contract'**
  String get withdrawalAccessAction;

  /// No description provided for @withdrawalAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the provider with whom you concluded the contract. You do not need to sign in to FilaLog to access these options. The respective provider may require you to sign in or identify the purchase. Opening a link does not submit a withdrawal.'**
  String get withdrawalAccessDescription;

  /// No description provided for @withdrawalGoogleFormLink.
  ///
  /// In en, this message translates to:
  /// **'Google Play – open withdrawal form'**
  String get withdrawalGoogleFormLink;

  /// No description provided for @withdrawalOwnContactHint.
  ///
  /// In en, this message translates to:
  /// **'For contracts concluded directly with FilaLog, you can send a clear withdrawal declaration by email or letter. The email link is not an electronic confirmation form.'**
  String get withdrawalOwnContactHint;

  /// No description provided for @withdrawalRightTitle.
  ///
  /// In en, this message translates to:
  /// **'Right of withdrawal and time limit'**
  String get withdrawalRightTitle;

  /// No description provided for @withdrawalPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal period'**
  String get withdrawalPeriodTitle;

  /// No description provided for @withdrawalPeriodContent.
  ///
  /// In en, this message translates to:
  /// **'For distance contracts for services or digital content not supplied on a tangible medium, the standard statutory withdrawal period for consumers is 14 days from conclusion of the contract. It does not start before the legally required withdrawal information has been provided. If proper notice was not given, the period may be extended in accordance with the law.'**
  String get withdrawalPeriodContent;

  /// No description provided for @withdrawalDeadlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting the deadline'**
  String get withdrawalDeadlineTitle;

  /// No description provided for @withdrawalDeadlineContent.
  ///
  /// In en, this message translates to:
  /// **'To meet the withdrawal deadline, it is sufficient to send your clear withdrawal declaration to the responsible contracting party before the period expires. When using the statutory electronic withdrawal function, submission via the confirmation function before the deadline is sufficient. Keep the declaration and confirmation of receipt.'**
  String get withdrawalDeadlineContent;

  /// No description provided for @withdrawalTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Free seven-day trial'**
  String get withdrawalTrialTitle;

  /// No description provided for @withdrawalTrialContent.
  ///
  /// In en, this message translates to:
  /// **'The free FilaLog trial does not create a paid subscription and does not automatically convert into one. A paid purchase contract starts only through a separate confirmed purchase. Any statutory withdrawal rights relating to a contract without payment remain unaffected.'**
  String get withdrawalTrialContent;

  /// No description provided for @withdrawalPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital services and commencement of performance'**
  String get withdrawalPremiumTitle;

  /// No description provided for @withdrawalDigitalServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Type of service'**
  String get withdrawalDigitalServiceTitle;

  /// No description provided for @withdrawalDigitalServiceContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog provides digital features for managing and analysing filaments and print jobs; a registered account allows cloud synchronisation. Withdrawal rules differ for digital services and digital content. Legal classification depends on the subject matter of the actual contract, not simply on the description of an app or subscription.'**
  String get withdrawalDigitalServiceContent;

  /// No description provided for @withdrawalEarlyExpiryTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital services'**
  String get withdrawalEarlyExpiryTitle;

  /// No description provided for @withdrawalEarlyExpiryContent.
  ///
  /// In en, this message translates to:
  /// **'For a paid service, the statutory right of withdrawal expires early due to performance only if the service has been fully performed and the applicable statutory conditions have been met, including the necessary express consent to early commencement and acknowledgement that withdrawal rights will expire on full performance. Merely activating an ongoing service does not in itself extinguish withdrawal rights.'**
  String get withdrawalEarlyExpiryContent;

  /// No description provided for @withdrawalDigitalContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital content without a tangible medium'**
  String get withdrawalDigitalContentTitle;

  /// No description provided for @withdrawalDigitalContentContent.
  ///
  /// In en, this message translates to:
  /// **'For paid digital content not supplied on a tangible medium, the right of withdrawal may expire when performance begins if the applicable statutory conditions are met. These include the required express consent to early commencement, acknowledgement of the resulting loss of withdrawal rights and the legally required contract confirmation. No blanket waiver is assumed here.'**
  String get withdrawalDigitalContentContent;

  /// No description provided for @withdrawalConsequencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Effects of a valid withdrawal'**
  String get withdrawalConsequencesTitle;

  /// No description provided for @withdrawalRepaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Repayment'**
  String get withdrawalRepaymentTitle;

  /// No description provided for @withdrawalRepaymentContent.
  ///
  /// In en, this message translates to:
  /// **'Following a valid withdrawal, payments received must generally be repaid under the statutory rules no later than 14 days after receipt of the withdrawal declaration. The original payment method must generally be used unless another method was expressly agreed and entails no cost to you. The actual contract and statutory provisions apply.'**
  String get withdrawalRepaymentContent;

  /// No description provided for @withdrawalCompensationTitle.
  ///
  /// In en, this message translates to:
  /// **'Compensation for services'**
  String get withdrawalCompensationTitle;

  /// No description provided for @withdrawalCompensationContent.
  ///
  /// In en, this message translates to:
  /// **'If you expressly requested that a paid service begin before the end of the withdrawal period, a reasonable amount for the service already provided may be due upon withdrawal if the statutory conditions are met, including the required prior information. More favourable terms and mandatory consumer rights remain unaffected.'**
  String get withdrawalCompensationContent;

  /// No description provided for @withdrawalAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium access and account'**
  String get withdrawalAccessTitle;

  /// No description provided for @withdrawalAccessContent.
  ///
  /// In en, this message translates to:
  /// **'A valid withdrawal from a Premium contract may terminate the associated access entitlement. Other valid entitlements remain unaffected. Withdrawal is not the same as deleting your FilaLog account. Statutory rights relating to your data and supplied content remain in place.'**
  String get withdrawalAccessContent;

  /// No description provided for @withdrawalModelSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Model withdrawal form'**
  String get withdrawalModelSectionTitle;

  /// No description provided for @withdrawalModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Optional template'**
  String get withdrawalModelTitle;

  /// No description provided for @withdrawalModelContent.
  ///
  /// In en, this message translates to:
  /// **'To: [Name and postal or email address of the responsible contracting party]\nI hereby give notice that I withdraw from my contract for the following service or digital supply: [Identify the contract]\nOrdered on / contract concluded on: [Date]\nName of consumer: [Name]\nAddress of consumer: [Address]\nSignature (only if notified on paper):\nDate:\n\nYou may use this template, but you are not required to do so. Send the completed declaration to the responsible contracting party.'**
  String get withdrawalModelContent;

  /// No description provided for @withdrawalInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Further information'**
  String get withdrawalInformationTitle;

  /// No description provided for @withdrawalPurchaseInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase documents and support'**
  String get withdrawalPurchaseInfoTitle;

  /// No description provided for @withdrawalPurchaseInfoContent.
  ///
  /// In en, this message translates to:
  /// **'Check the contract documents and withdrawal information applicable to your purchase. If you have difficulty using a withdrawal channel or identifying a purchase, you can also contact support@filalog.de. Have the order or transaction ID available. Do not send passwords or full payment details. These instructions do not restrict your statutory rights.'**
  String get withdrawalPurchaseInfoContent;

  /// No description provided for @withdrawalPaddleLink.
  ///
  /// In en, this message translates to:
  /// **'Open Paddle customer portal'**
  String get withdrawalPaddleLink;

  /// No description provided for @withdrawalGoogleLink.
  ///
  /// In en, this message translates to:
  /// **'Google Play – withdrawal information'**
  String get withdrawalGoogleLink;

  /// No description provided for @withdrawalEmailLink.
  ///
  /// In en, this message translates to:
  /// **'Open email to FilaLog'**
  String get withdrawalEmailLink;

  /// No description provided for @withdrawalLinkError.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened. Please use the specified contact address or your purchase documents.'**
  String get withdrawalLinkError;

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

  /// No description provided for @refundPolicy.
  ///
  /// In en, this message translates to:
  /// **'Refund Policy'**
  String get refundPolicy;

  /// No description provided for @refundGeneralTitle.
  ///
  /// In en, this message translates to:
  /// **'Refunds and entitlements'**
  String get refundGeneralTitle;

  /// No description provided for @refundScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Statutory and discretionary refunds'**
  String get refundScopeTitle;

  /// No description provided for @refundScopeContent.
  ///
  /// In en, this message translates to:
  /// **'Refunds for FilaLog Premium depend on applicable law, the agreements in effect when you purchased and the seller’s additional refund procedures. Statutory entitlements are distinct from discretionary refunds. This policy does not limit mandatory consumer rights or more favourable terms already validly agreed.'**
  String get refundScopeContent;

  /// No description provided for @refundTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Free seven-day trial'**
  String get refundTrialTitle;

  /// No description provided for @refundTrialContent.
  ///
  /// In en, this message translates to:
  /// **'The free FilaLog trial does not trigger a payment or automatically convert into a paid subscription. A refund generally presupposes a payment. If you see an unexpected charge, check whether a separate paid purchase has been made.'**
  String get refundTrialContent;

  /// No description provided for @refundWebTitle.
  ///
  /// In en, this message translates to:
  /// **'Web version through Paddle'**
  String get refundWebTitle;

  /// No description provided for @refundWebRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Requesting a refund'**
  String get refundWebRequestTitle;

  /// No description provided for @refundWebRequestContent.
  ///
  /// In en, this message translates to:
  /// **'For web subscriptions, Paddle acts as the reseller (merchant of record). To request a refund, visit paddle.net or use the support link in your purchase receipt. For questions about FilaLog or linking your purchase, contact support@filalog.de.'**
  String get refundWebRequestContent;

  /// No description provided for @refundWebDiscretionaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund requests within 14 days'**
  String get refundWebDiscretionaryTitle;

  /// No description provided for @refundWebDiscretionaryContent.
  ///
  /// In en, this message translates to:
  /// **'You can request a discretionary refund within 14 days of the relevant Paddle transaction. A request within this period alone does not guarantee a refund. Paddle assesses discretionary requests individually and may grant a full or partial refund or decline the request. Terms applicable to your purchase and your statutory entitlements remain unaffected; statutory claims are subject to their own legal time limits.'**
  String get refundWebDiscretionaryContent;

  /// No description provided for @refundAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Android through Google Play'**
  String get refundAndroidTitle;

  /// No description provided for @refundAndroidRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Requesting a refund through Google Play'**
  String get refundAndroidRequestTitle;

  /// No description provided for @refundAndroidRequestContent.
  ///
  /// In en, this message translates to:
  /// **'For purchases through the Android app using Google Play billing, you can request a refund through Google Play Help. Use the Google account used for the purchase and the corresponding receipt. Information and request procedures are available at support.google.com/googleplay.'**
  String get refundAndroidRequestContent;

  /// No description provided for @refundAndroidTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Conditions and time limits'**
  String get refundAndroidTermsTitle;

  /// No description provided for @refundAndroidTermsContent.
  ///
  /// In en, this message translates to:
  /// **'Google Play distinguishes, among other things, between digital content and digital services. Depending on the reason for the refund, purchase timing may be relevant. Whether you have a statutory entitlement to a refund or may receive a discretionary refund depends on the particular purchase, applicable law and provider terms. This policy neither promises refunds in all cases nor excludes withdrawal rights in general.'**
  String get refundAndroidTermsContent;

  /// No description provided for @refundCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellation and partial refunds'**
  String get refundCancellationTitle;

  /// No description provided for @refundOrdinaryCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Ordinary subscription cancellation'**
  String get refundOrdinaryCancellationTitle;

  /// No description provided for @refundOrdinaryCancellationContent.
  ///
  /// In en, this message translates to:
  /// **'Cancellation at the end of the paid period generally prevents further automatic renewals. It does not by itself result in a refund of amounts already paid. Statutory rights to earlier termination or a partial refund remain unaffected. Deleting your FilaLog account or uninstalling the app does not automatically cancel an existing subscription or trigger a refund.'**
  String get refundOrdinaryCancellationContent;

  /// No description provided for @refundGooglePartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Special partial refund option through Google Play'**
  String get refundGooglePartialTitle;

  /// No description provided for @refundGooglePartialContent.
  ///
  /// In en, this message translates to:
  /// **'Eligible users in Germany may request immediate cancellation and a partial refund through Google Play if the subscription was purchased on or after 1 March 2022, the billing period is longer than one month, and the original subscription term has ended. Check this option in your Google Play subscription management. The associated entitlement ends upon immediate termination. Statutory withdrawal rights remain unaffected.'**
  String get refundGooglePartialContent;

  /// No description provided for @refundPaddlePartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Earlier termination through Paddle'**
  String get refundPaddlePartialTitle;

  /// No description provided for @refundPaddlePartialContent.
  ///
  /// In en, this message translates to:
  /// **'If you wish to assert a right to earlier termination or a partial refund for a web subscription, contact Paddle buyer support. FilaLog support can assist with purchase-linking issues. A refund required by law does not depend on a discretionary decision.'**
  String get refundPaddlePartialContent;

  /// No description provided for @refundRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statutory consumer rights'**
  String get refundRightsTitle;

  /// No description provided for @refundWithdrawalTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get refundWithdrawalTitle;

  /// No description provided for @refundWithdrawalContent.
  ///
  /// In en, this message translates to:
  /// **'Consumers generally have a statutory right of withdrawal for distance contracts. For relevant contracts, the standard withdrawal period is 14 days. The start of the period, possible exceptions, conditions for early commencement of performance and refund consequences depend on applicable law. See the separate withdrawal notice and seller information for details. Requesting a discretionary refund is not a substitute for exercising your right of withdrawal.'**
  String get refundWithdrawalContent;

  /// No description provided for @refundDefectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Failure to supply and defects'**
  String get refundDefectsTitle;

  /// No description provided for @refundDefectsContent.
  ///
  /// In en, this message translates to:
  /// **'If FilaLog is not supplied in conformity with the contract or has defects, consumers may have rights under applicable law. Depending on the conditions, these may include supply or bringing the product into conformity, a price reduction, termination and other statutory remedies. An effective price reduction or termination may give rise to repayment obligations. These rights are not limited to the discretionary 14-day request period.'**
  String get refundDefectsContent;

  /// No description provided for @refundProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Processing and effects'**
  String get refundProcessingTitle;

  /// No description provided for @refundPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund amount and payment'**
  String get refundPaymentTitle;

  /// No description provided for @refundPaymentContent.
  ///
  /// In en, this message translates to:
  /// **'A full or partial refund may be due, depending on the legal basis and the seller’s decision for discretionary requests. Payment is handled through the relevant seller. Statutory refunds are subject to legal time limits and payment-method requirements. For discretionary refunds and their processing status, consult the seller; the time until a credit appears may also depend on the payment method.'**
  String get refundPaymentContent;

  /// No description provided for @refundEntitlementTitle.
  ///
  /// In en, this message translates to:
  /// **'Effect on Premium access'**
  String get refundEntitlementTitle;

  /// No description provided for @refundEntitlementContent.
  ///
  /// In en, this message translates to:
  /// **'A refund may be associated with termination or a change to the relevant subscription. FilaLog takes the actual subscription status into account when checking access; any other entitlement that remains valid is unaffected. After a refund, check whether your subscription has ended as intended if you do not want further renewals.'**
  String get refundEntitlementContent;

  /// No description provided for @refundSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions and support'**
  String get refundSupportTitle;

  /// No description provided for @refundContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Help with a purchase or refund'**
  String get refundContactTitle;

  /// No description provided for @refundContactContent.
  ///
  /// In en, this message translates to:
  /// **'Paddle: paddle.net or help@paddle.com. Google Play: support.google.com/googleplay. FilaLog: support@filalog.de for technical issues, missing activation or questions about the service. To assert statutory entitlements, contact the contracting party responsible for the claim. These instructions do not restrict your statutory rights.'**
  String get refundContactContent;

  /// No description provided for @refundReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Information to identify a purchase'**
  String get refundReceiptTitle;

  /// No description provided for @refundReceiptContent.
  ///
  /// In en, this message translates to:
  /// **'Keep the order or transaction ID and, if needed, the purchase date available for enquiries. Describe the issue so that the relevant purchase or error can be identified. Do not send passwords, full card details or other full payment details. Retain purchase receipts and refund confirmations.'**
  String get refundReceiptContent;

  /// No description provided for @consumerInformation.
  ///
  /// In en, this message translates to:
  /// **'Consumer Information'**
  String get consumerInformation;

  /// No description provided for @consumerProviderTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider and contracting parties'**
  String get consumerProviderTitle;

  /// No description provided for @consumerResponsibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider of the FilaLog application'**
  String get consumerResponsibleTitle;

  /// No description provided for @consumerContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact for questions and complaints'**
  String get consumerContactTitle;

  /// No description provided for @consumerContactContent.
  ///
  /// In en, this message translates to:
  /// **'For questions about the app, technical problems or complaints, you can contact FilaLog support. The provider’s address appears above and in the legal notice. For purchase-related issues, you can also contact the relevant seller.'**
  String get consumerContactContent;

  /// No description provided for @consumerPaddleTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase through Paddle (web)'**
  String get consumerPaddleTitle;

  /// No description provided for @consumerPaddleContent.
  ///
  /// In en, this message translates to:
  /// **'For web subscriptions, Paddle sells access as a reseller (merchant of record); FilaLog is supplied by the app provider. Under Paddle’s buyer terms, purchases from Germany are made with Paddle.com Market Limited, 30 Old Bailey, London, EC4M 7AU, United Kingdom. Purchases from other countries may involve another Paddle entity. See the buyer terms and your purchase documents for the details applicable to your purchase. Purchase and payment support: help@paddle.com or paddle.net.'**
  String get consumerPaddleContent;

  /// No description provided for @consumerGooglePlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase through Google Play (Android)'**
  String get consumerGooglePlayTitle;

  /// No description provided for @consumerGooglePlayContent.
  ///
  /// In en, this message translates to:
  /// **'Purchases made through Google Play’s billing system are governed by the Google Play terms. In the European Economic Area, Google Commerce Limited, Gordon House, Barrow Street, Dublin 4, Ireland is the contracting party for digital products purchased through this billing system. FilaLog remains the app provider. See the purchase screen and receipt for the details applicable to your purchase. Purchase support: support.google.com/googleplay.'**
  String get consumerGooglePlayContent;

  /// No description provided for @consumerProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Service features and trial'**
  String get consumerProductTitle;

  /// No description provided for @consumerFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital service'**
  String get consumerFeaturesTitle;

  /// No description provided for @consumerFeaturesContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog is an app for managing filaments and individual spools, analysing stock and consumption, calculating print costs and documenting print jobs. Registered users can synchronise their inventory data with the cloud. The service does not include delivery of filament, printers or other physical products.'**
  String get consumerFeaturesContent;

  /// No description provided for @consumerTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Free seven-day trial'**
  String get consumerTrialTitle;

  /// No description provided for @consumerTrialContent.
  ///
  /// In en, this message translates to:
  /// **'Eligible new users can try FilaLog free of charge for seven days, including in guest mode. A trial already used may be taken into account upon registration. The FilaLog trial does not start a paid subscription. Once the trial ends, Premium is required for continued regular use unless a valid entitlement already exists. Only a separate paid purchase triggers a charge.'**
  String get consumerTrialContent;

  /// No description provided for @consumerCompatibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical requirements'**
  String get consumerCompatibilityTitle;

  /// No description provided for @consumerEnvironmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices, browsers and connection'**
  String get consumerEnvironmentTitle;

  /// No description provided for @consumerEnvironmentContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog is available as a web application and Android app. Android requires a device shown as compatible with the app in Google Play. The web version requires a suitable up-to-date browser with JavaScript and working web storage. An internet connection is required in particular for sign-in, cloud synchronisation, subscription purchases and online entitlement checks. A standalone iOS app is not currently offered.'**
  String get consumerEnvironmentContent;

  /// No description provided for @consumerAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Access and data formats'**
  String get consumerAccessTitle;

  /// No description provided for @consumerAccessContent.
  ///
  /// In en, this message translates to:
  /// **'The trial can be used without a registered account. Premium requires a signed-in FilaLog account to which the purchase can be linked. Purchases via Google Play also require access to Google Play billing. Use depends on a valid trial or Premium entitlement. Filaments and print jobs can be backed up in JSON format and imported into FilaLog using the backup feature. FilaLog does not control printers or require a connection to a particular printer model.'**
  String get consumerAccessContent;

  /// No description provided for @consumerPricingTitle.
  ///
  /// In en, this message translates to:
  /// **'Prices and billing'**
  String get consumerPricingTitle;

  /// No description provided for @consumerPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium plans'**
  String get consumerPremiumTitle;

  /// No description provided for @consumerPremiumContent.
  ///
  /// In en, this message translates to:
  /// **'Indicative prices in Germany: web annual subscription via Paddle: €19.99 per year (equivalent to about €1.67 per month). Android via Google Play: €2.49 per month or €19.99 per year (equivalent to about €1.67 per month). With an annual subscription the annual amount is billed, not the monthly equivalent. The prices shown in the checkout may differ by country, currency or offer. Before completing the purchase, check the displayed total including applicable taxes and the billing period.'**
  String get consumerPremiumContent;

  /// No description provided for @consumerPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment and activation'**
  String get consumerPaymentTitle;

  /// No description provided for @consumerPaymentContent.
  ///
  /// In en, this message translates to:
  /// **'The available payment methods and purchase details are shown in the relevant Paddle or Google Play checkout. FilaLog links the subscription to your signed-in account. Premium access is activated after successful verification of the purchase and subscription data. If activation does not take place, please contact support.'**
  String get consumerPaymentContent;

  /// No description provided for @consumerContractTitle.
  ///
  /// In en, this message translates to:
  /// **'Ordering and contract documents'**
  String get consumerContractTitle;

  /// No description provided for @consumerContractConclusionTitle.
  ///
  /// In en, this message translates to:
  /// **'Ordering process'**
  String get consumerContractConclusionTitle;

  /// No description provided for @consumerContractConclusionContent.
  ///
  /// In en, this message translates to:
  /// **'Sign in to FilaLog, choose a Premium plan available on your platform and open the checkout. Check the plan, price, payment method and terms there. A paid order is placed only upon final confirmation in the checkout. Formation of the contract is governed by the relevant seller’s terms and statutory requirements. Opening the checkout alone does not start a paid subscription.'**
  String get consumerContractConclusionContent;

  /// No description provided for @consumerCorrectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Order details and contract language'**
  String get consumerCorrectionTitle;

  /// No description provided for @consumerCorrectionContent.
  ///
  /// In en, this message translates to:
  /// **'Check your selection and details before final confirmation. As long as you have not submitted a binding order, you can abandon the checkout, correct your details if necessary and restart the purchase. The FilaLog interface and these notices are available in German and English. The contract languages available in the checkout depend on the relevant seller.'**
  String get consumerCorrectionContent;

  /// No description provided for @consumerConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase confirmation and contract documents'**
  String get consumerConfirmationTitle;

  /// No description provided for @consumerConfirmationContent.
  ///
  /// In en, this message translates to:
  /// **'Purchase confirmations and receipts are provided by the relevant seller. Paddle provides confirmation in particular by email; for Google Play, receipts can also be found in your Google account’s order history. Keep the purchase confirmation and the terms applicable when you purchased. FilaLog does not provide its own complete purchase contract history. Your statutory rights to contract confirmation and access to contract documents remain unaffected.'**
  String get consumerConfirmationContent;

  /// No description provided for @consumerSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Contract duration and termination'**
  String get consumerSubscriptionTitle;

  /// No description provided for @consumerRenewalTitle.
  ///
  /// In en, this message translates to:
  /// **'Duration and renewal'**
  String get consumerRenewalTitle;

  /// No description provided for @consumerRenewalContent.
  ///
  /// In en, this message translates to:
  /// **'Premium is offered as a subscription with monthly or annual billing, depending on the purchase channel. A subscription that has not been cancelled may renew automatically for a charge. Check the terms and cancellation conditions shown in the checkout. Mandatory statutory cancellation rights, including any applicable shorter notice periods, remain unaffected.'**
  String get consumerRenewalContent;

  /// No description provided for @consumerCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellation and account deletion'**
  String get consumerCancellationTitle;

  /// No description provided for @consumerCancellationContent.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions are managed with the relevant seller: web purchases through the Paddle customer portal and Android purchases through Google Play subscription management. Deleting your FilaLog account does not automatically end an existing subscription. Cancel it separately if you want to prevent further renewals. Statutory cancellation rights and your right to account deletion remain unaffected.'**
  String get consumerCancellationContent;

  /// No description provided for @consumerSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Consumer rights and support'**
  String get consumerSupportTitle;

  /// No description provided for @consumerWithdrawalTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal and refunds'**
  String get consumerWithdrawalTitle;

  /// No description provided for @consumerWithdrawalContent.
  ///
  /// In en, this message translates to:
  /// **'Consumers generally have a statutory withdrawal right for distance contracts. The conditions, time limit, exercise and possible consequences of beginning performance early are governed by applicable law. Withdrawal, cancellation and refunds are different processes. Further information is available in the withdrawal notice, refund information and the seller’s purchase documents. Statutory rights are not limited by the seller’s voluntary refund terms.'**
  String get consumerWithdrawalContent;

  /// No description provided for @consumerDefectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statutory rights for defects and updates'**
  String get consumerDefectsTitle;

  /// No description provided for @consumerDefectsContent.
  ///
  /// In en, this message translates to:
  /// **'Where the statutory conditions are met, digital products are subject to rights to supply in conformity with the contract, required updates including security updates, and remedies for defects. Depending on the circumstances, remedies may include bringing the product into conformity, a price reduction, termination of the contract or damages. This consumer information does not limit those rights.'**
  String get consumerDefectsContent;

  /// No description provided for @consumerHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help with a problem'**
  String get consumerHelpTitle;

  /// No description provided for @consumerHelpContent.
  ///
  /// In en, this message translates to:
  /// **'For app questions or technical issues, contact FilaLog support. For concerns about a payment or conclusion of a purchase contract, also contact the relevant seller. You can address a complaint to the party responsible for your claim. Contact details are shown above. Information about out-of-court dispute resolution for the FilaLog provider is available in the legal notice.'**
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
  /// **'Filament and inventory data'**
  String get liabilityContentTitle;

  /// No description provided for @liabilityCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Catalogue and material information'**
  String get liabilityCatalogTitle;

  /// No description provided for @liabilityCatalogContent.
  ///
  /// In en, this message translates to:
  /// **'The filament catalogue includes manufacturer and product information, material densities and printing temperatures. These values may vary or change depending on the product, material composition, batch and data source. When selecting and using filament, check the manufacturer’s current product-specific information. Catalogue values do not replace checks on the actual material.'**
  String get liabilityCatalogContent;

  /// No description provided for @liabilityStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Remaining weight and consumption'**
  String get liabilityStockTitle;

  /// No description provided for @liabilityStockContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog manages filaments, individual spools and print jobs using the stored information. Calculated remaining weights and consumption may differ from the actual material available, for example due to weighing differences, failed prints, waste or unrecorded consumption. Where necessary, check the actual stock by weighing it and taking the empty spool weight into account.'**
  String get liabilityStockContent;

  /// No description provided for @liabilityCalculationTitle.
  ///
  /// In en, this message translates to:
  /// **'Print costs and calculations'**
  String get liabilityCalculationTitle;

  /// No description provided for @liabilityCostEstimateTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation inputs'**
  String get liabilityCostEstimateTitle;

  /// No description provided for @liabilityCostEstimateContent.
  ///
  /// In en, this message translates to:
  /// **'The print cost calculator uses your inputs and the selected calculation parameters, such as material quantity, density, spool price, print duration, power consumption, electricity price and optional additional costs. The results are intended for planning and depend on these values. Actual material and energy consumption and other costs may differ.'**
  String get liabilityCostEstimateContent;

  /// No description provided for @liabilityPricingTitle.
  ///
  /// In en, this message translates to:
  /// **'Selling price and profit'**
  String get liabilityPricingTitle;

  /// No description provided for @liabilityPricingContent.
  ///
  /// In en, this message translates to:
  /// **'Calculated selling prices, fees, VAT amounts and profits are planning aids based on the entered values. They are not a promise of actual profit or a substitute for tax or business advice. Before making business decisions, check the actual costs, fees and tax requirements that apply to you.'**
  String get liabilityPricingContent;

  /// No description provided for @liabilityUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'3D printing and safety'**
  String get liabilityUsageTitle;

  /// No description provided for @liabilityGeneralInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Intended use of FilaLog'**
  String get liabilityGeneralInformationTitle;

  /// No description provided for @liabilityGeneralInformationContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog helps you manage filament and inventory, calculate print costs and document print jobs. The app does not control your 3D printer or verify whether a printing process, material or finished part is safe or suitable for a particular use.'**
  String get liabilityGeneralInformationContent;

  /// No description provided for @liabilityPrintSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer instructions and printing conditions'**
  String get liabilityPrintSafetyTitle;

  /// No description provided for @liabilityPrintSafetyContent.
  ///
  /// In en, this message translates to:
  /// **'When 3D printing, follow the printer and material manufacturers’ operating and safety instructions, especially regarding temperatures, ventilation and safe operation. Suitable settings depend on the specific printer, material and intended use. FilaLog does not replace safety checks, material testing or professional assessment of safety-critical parts.'**
  String get liabilityPrintSafetyContent;

  /// No description provided for @liabilityDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Availability and data backups'**
  String get liabilityDataTitle;

  /// No description provided for @liabilityAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Local data and synchronisation'**
  String get liabilityAvailabilityTitle;

  /// No description provided for @liabilityAvailabilityContent.
  ///
  /// In en, this message translates to:
  /// **'Depending on how you use FilaLog, data is stored locally and synchronised with cloud services for registered accounts. Synchronisation may be delayed or interrupted, for example by a lost internet connection, technical issues or maintenance. If a disruption occurs, check whether your changes were saved and synchronised after the connection was restored. Statutory and contractual obligations to provide the service remain unaffected.'**
  String get liabilityAvailabilityContent;

  /// No description provided for @liabilityBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own backups'**
  String get liabilityBackupTitle;

  /// No description provided for @liabilityBackupContent.
  ///
  /// In en, this message translates to:
  /// **'Regular use of the backup export function is recommended, especially before changing devices, reinstalling the app or making major changes to your records. Keep backup files in a secure location and check them when necessary. This recommendation does not limit the provider’s obligations or your statutory rights in the event of data loss.'**
  String get liabilityBackupContent;

  /// No description provided for @liabilityExternalContentTitle.
  ///
  /// In en, this message translates to:
  /// **'External content'**
  String get liabilityExternalContentTitle;

  /// No description provided for @liabilityExternalLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Links and external services'**
  String get liabilityExternalLinksTitle;

  /// No description provided for @liabilityExternalLinksContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog may link to manufacturers’ websites and other providers. Those operators provide their own content and may change it. A link does not automatically mean that FilaLog endorses all statements made there. The provider’s statutory responsibility for its own services and its handling of external content and services remains in place.'**
  String get liabilityExternalLinksContent;

  /// No description provided for @liabilityLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'Liability and statutory rights'**
  String get liabilityLegalTitle;

  /// No description provided for @liabilityScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Statutory liability'**
  String get liabilityScopeTitle;

  /// No description provided for @liabilityScopeContent.
  ///
  /// In en, this message translates to:
  /// **'Liability is governed by applicable law. These notices do not exclude liability or limit claims for damages. In particular, claims relating to intentional misconduct, gross negligence, death, bodily injury or harm to health, and claims under other mandatory liability provisions remain unaffected.'**
  String get liabilityScopeContent;

  /// No description provided for @liabilityConsumerRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Consumer rights for digital products'**
  String get liabilityConsumerRightsTitle;

  /// No description provided for @liabilityConsumerRightsContent.
  ///
  /// In en, this message translates to:
  /// **'Your statutory consumer rights remain unaffected. Where the rules on digital products apply, this includes rights relating to failure to supply, defects and required updates. If the statutory conditions are met, remedies may include bringing the product into conformity, a price reduction, termination of the contract or damages.'**
  String get liabilityConsumerRightsContent;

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
  /// **'The components of FilaLog developed by me, particularly my own source code, are protected under sections 69a et seq. of the German Copyright Act (UrhG). Third-party rights remain unaffected.'**
  String get copyrightAppContent;

  /// No description provided for @copyrightUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get copyrightUsageTitle;

  /// No description provided for @copyrightUsageContent.
  ///
  /// In en, this message translates to:
  /// **'Use of the app is governed by the terms of service and applicable law. Reproduction, modification and distribution of protected components require permission unless permitted by law or a licence. In particular, statutory rights under sections 69d and 69e UrhG remain unaffected.'**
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
  /// **'Original texts, graphics, logos and design elements are protected where the statutory requirements, particularly under section 2 UrhG, are met.'**
  String get copyrightOwnContentContent;

  /// No description provided for @copyrightThirdPartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Third-Party Content'**
  String get copyrightThirdPartyTitle;

  /// No description provided for @copyrightThirdPartyContent.
  ///
  /// In en, this message translates to:
  /// **'Rights to third-party content remain with the respective rights holders. Its use is subject to applicable licence terms or statutory permissions. See Image Credits for further information.'**
  String get copyrightThirdPartyContent;

  /// No description provided for @copyrightCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Filament Catalogue and Trademarks'**
  String get copyrightCatalogTitle;

  /// No description provided for @copyrightDatabaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Catalogue and Database'**
  String get copyrightDatabaseTitle;

  /// No description provided for @copyrightDatabaseContent.
  ///
  /// In en, this message translates to:
  /// **'The filament catalogue includes manufacturer, product and material information. Rights in the original compilation may arise under sections 87a et seq. UrhG where the statutory requirements are met. Individual factual information is not thereby automatically protected as original content. Rights and licence terms of external data sources remain unaffected.'**
  String get copyrightDatabaseContent;

  /// No description provided for @copyrightTrademarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer and Product Names'**
  String get copyrightTrademarksTitle;

  /// No description provided for @copyrightTrademarksContent.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer and product names are used to identify and classify filaments. Rights to third-party trademarks remain with their respective owners. Their use is governed in particular by sections 14 and 23 of the German Trade Mark Act (MarkenG). Mention alone does not imply a partnership or endorsement by the manufacturer.'**
  String get copyrightTrademarksContent;

  /// No description provided for @copyrightUserDataTitle.
  ///
  /// In en, this message translates to:
  /// **'User Content'**
  String get copyrightUserDataTitle;

  /// No description provided for @copyrightUserDataContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog claims no exclusive copyright in content you enter yourself, such as your own filament information and print jobs. Existing rights remain with their respective holders. Processing of your data is governed by the terms of service and privacy policy.'**
  String get copyrightUserDataContent;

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
  /// **'Open-source components are subject to their respective licence terms, which remain unaffected by the above notices. This page does not restrict statutory or licensed rights of use.'**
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
  /// **'The FilaLog logo was created with the assistance of artificial intelligence. The filament and spool graphics were created for FilaLog or designed with AI assistance, and some were further edited independently. Rights exist where the applicable legal requirements are met.'**
  String get imageCreditsOwnGraphicsContent;

  /// No description provided for @imageCreditsAppIconsTitle.
  ///
  /// In en, this message translates to:
  /// **'App Icons'**
  String get imageCreditsAppIconsTitle;

  /// No description provided for @imageCreditsAppIconsContent.
  ///
  /// In en, this message translates to:
  /// **'The user interface uses, in particular, the Material Icons provided with Flutter. The respective licence terms apply to the icons and software libraries used.'**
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
  /// **'Manufacturer and product names are used to identify and classify filaments. Trademark rights remain with their respective holders. Their mention does not imply a partnership or manufacturer endorsement.'**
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
  /// **'Information about images, data sources and licences is updated when the service changes.'**
  String get imageCreditsUpdateContent;

  /// No description provided for @imageCreditsFlagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Language selection flags'**
  String get imageCreditsFlagsTitle;

  /// No description provided for @imageCreditsFlagsContent.
  ///
  /// In en, this message translates to:
  /// **'The German and British flags identify the language options. The PNG graphics are sourced from Flagpedia (Flagcdn), which identifies them as public domain and permits commercial use.'**
  String get imageCreditsFlagsContent;

  /// No description provided for @imageCreditsFlagsSource.
  ///
  /// In en, this message translates to:
  /// **'Flagpedia – source and terms of use'**
  String get imageCreditsFlagsSource;

  /// No description provided for @imageCreditsGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in'**
  String get imageCreditsGoogleTitle;

  /// No description provided for @imageCreditsGoogleContent.
  ///
  /// In en, this message translates to:
  /// **'The Google symbol identifies sign-in using a Google Account. The rights to the trademark and logo remain with their respective holder. Use is subject to Google’s branding guidelines.'**
  String get imageCreditsGoogleContent;

  /// No description provided for @imageCreditsCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Filament catalogue and data sources'**
  String get imageCreditsCatalogTitle;

  /// No description provided for @imageCreditsCatalogContent.
  ///
  /// In en, this message translates to:
  /// **'The filament catalogue was compiled largely independently and supplemented with data from the open filament database SpoolmanDB. This source is provided under the MIT License. Its original licence and copyright notice are retained.'**
  String get imageCreditsCatalogContent;

  /// No description provided for @imageCreditsMitTitle.
  ///
  /// In en, this message translates to:
  /// **'SpoolmanDB – MIT License (original text)'**
  String get imageCreditsMitTitle;

  /// No description provided for @imageCreditsSoftwareTitle.
  ///
  /// In en, this message translates to:
  /// **'Software and open-source licences'**
  String get imageCreditsSoftwareTitle;

  /// No description provided for @imageCreditsSoftwareContent.
  ///
  /// In en, this message translates to:
  /// **'FilaLog uses Flutter and other software libraries. The licence notices supplied with the application can be viewed here.'**
  String get imageCreditsSoftwareContent;

  /// No description provided for @imageCreditsGoogleSource.
  ///
  /// In en, this message translates to:
  /// **'Google branding guidelines'**
  String get imageCreditsGoogleSource;

  /// No description provided for @imageCreditsCatalogSource.
  ///
  /// In en, this message translates to:
  /// **'SpoolmanDB – source project and licence'**
  String get imageCreditsCatalogSource;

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

  /// No description provided for @subscriptionCancellationLink.
  ///
  /// In en, this message translates to:
  /// **'Cancel subscription'**
  String get subscriptionCancellationLink;

  /// No description provided for @subscriptionCancellationOpenError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the cancellation page. Open filalog.de/cancellation/ in your browser.'**
  String get subscriptionCancellationOpenError;

  /// No description provided for @monitoringV2DashboardScreen.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get monitoringV2DashboardScreen;

  /// No description provided for @monitoringV2FilamentsScreen.
  ///
  /// In en, this message translates to:
  /// **'Filaments'**
  String get monitoringV2FilamentsScreen;

  /// No description provided for @monitoringV2CalculatorScreen.
  ///
  /// In en, this message translates to:
  /// **'Print cost calculator'**
  String get monitoringV2CalculatorScreen;

  /// No description provided for @monitoringV2HistoryScreen.
  ///
  /// In en, this message translates to:
  /// **'Print history'**
  String get monitoringV2HistoryScreen;

  /// No description provided for @monitoringV2StatisticsScreen.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get monitoringV2StatisticsScreen;

  /// No description provided for @monitoringV2SettingsScreen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get monitoringV2SettingsScreen;

  /// No description provided for @monitoringV2AppStartedEvent.
  ///
  /// In en, this message translates to:
  /// **'App started'**
  String get monitoringV2AppStartedEvent;

  /// No description provided for @monitoringV2AppResumedEvent.
  ///
  /// In en, this message translates to:
  /// **'App resumed'**
  String get monitoringV2AppResumedEvent;

  /// No description provided for @monitoringV2GuestStartedEvent.
  ///
  /// In en, this message translates to:
  /// **'Guest mode started'**
  String get monitoringV2GuestStartedEvent;

  /// No description provided for @monitoringV2ScreenViewedEvent.
  ///
  /// In en, this message translates to:
  /// **'Screen opened'**
  String get monitoringV2ScreenViewedEvent;

  /// No description provided for @monitoringV2RegistrationOpenedEvent.
  ///
  /// In en, this message translates to:
  /// **'Registration opened'**
  String get monitoringV2RegistrationOpenedEvent;

  /// No description provided for @monitoringV2RegistrationAttemptedEvent.
  ///
  /// In en, this message translates to:
  /// **'Registration attempted'**
  String get monitoringV2RegistrationAttemptedEvent;

  /// No description provided for @monitoringV2RegistrationCompletedEvent.
  ///
  /// In en, this message translates to:
  /// **'Registration completed'**
  String get monitoringV2RegistrationCompletedEvent;

  /// No description provided for @monitoringV2EmailVerifiedEvent.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get monitoringV2EmailVerifiedEvent;

  /// No description provided for @monitoringV2LoginOpenedEvent.
  ///
  /// In en, this message translates to:
  /// **'Login opened'**
  String get monitoringV2LoginOpenedEvent;

  /// No description provided for @monitoringV2LoginCompletedEvent.
  ///
  /// In en, this message translates to:
  /// **'Login completed'**
  String get monitoringV2LoginCompletedEvent;

  /// No description provided for @monitoringV2FilamentAddedEvent.
  ///
  /// In en, this message translates to:
  /// **'Filament added'**
  String get monitoringV2FilamentAddedEvent;

  /// No description provided for @monitoringV2FilamentUpdatedEvent.
  ///
  /// In en, this message translates to:
  /// **'Filament updated'**
  String get monitoringV2FilamentUpdatedEvent;

  /// No description provided for @monitoringV2FilamentDeletedEvent.
  ///
  /// In en, this message translates to:
  /// **'Filament deleted'**
  String get monitoringV2FilamentDeletedEvent;

  /// No description provided for @monitoringV2SpoolAddedEvent.
  ///
  /// In en, this message translates to:
  /// **'Spool added'**
  String get monitoringV2SpoolAddedEvent;

  /// No description provided for @monitoringV2SpoolDeletedEvent.
  ///
  /// In en, this message translates to:
  /// **'Spool deleted'**
  String get monitoringV2SpoolDeletedEvent;

  /// No description provided for @monitoringV2CalculationCompletedEvent.
  ///
  /// In en, this message translates to:
  /// **'Calculation completed'**
  String get monitoringV2CalculationCompletedEvent;

  /// No description provided for @monitoringV2PrintJobSaveAttemptedEvent.
  ///
  /// In en, this message translates to:
  /// **'Print job save attempted'**
  String get monitoringV2PrintJobSaveAttemptedEvent;

  /// No description provided for @monitoringV2PrintJobSavedEvent.
  ///
  /// In en, this message translates to:
  /// **'Print job saved'**
  String get monitoringV2PrintJobSavedEvent;

  /// No description provided for @monitoringV2PrintJobSaveFailedEvent.
  ///
  /// In en, this message translates to:
  /// **'Print job save failed'**
  String get monitoringV2PrintJobSaveFailedEvent;

  /// No description provided for @monitoringV2PrintJobUpdatedEvent.
  ///
  /// In en, this message translates to:
  /// **'Print job updated'**
  String get monitoringV2PrintJobUpdatedEvent;

  /// No description provided for @monitoringV2PrintJobDeletedEvent.
  ///
  /// In en, this message translates to:
  /// **'Print job deleted'**
  String get monitoringV2PrintJobDeletedEvent;

  /// No description provided for @monitoringV2TrialStartedEvent.
  ///
  /// In en, this message translates to:
  /// **'Trial started'**
  String get monitoringV2TrialStartedEvent;

  /// No description provided for @monitoringV2TrialExpiredEvent.
  ///
  /// In en, this message translates to:
  /// **'Trial expired'**
  String get monitoringV2TrialExpiredEvent;

  /// No description provided for @monitoringV2PremiumPageOpenedEvent.
  ///
  /// In en, this message translates to:
  /// **'Premium page opened'**
  String get monitoringV2PremiumPageOpenedEvent;

  /// No description provided for @monitoringV2PremiumPurchaseStartedEvent.
  ///
  /// In en, this message translates to:
  /// **'Premium purchase started'**
  String get monitoringV2PremiumPurchaseStartedEvent;

  /// No description provided for @monitoringV2PremiumPurchaseCompletedEvent.
  ///
  /// In en, this message translates to:
  /// **'Premium purchase completed'**
  String get monitoringV2PremiumPurchaseCompletedEvent;

  /// No description provided for @monitoringV2Label0.
  ///
  /// In en, this message translates to:
  /// **'No function usage recorded yet.'**
  String get monitoringV2Label0;

  /// No description provided for @monitoringV2Label1.
  ///
  /// In en, this message translates to:
  /// **'No screen views recorded yet.'**
  String get monitoringV2Label1;

  /// No description provided for @monitoringV2Label2.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get monitoringV2Label2;

  /// No description provided for @monitoringV2Label3.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get monitoringV2Label3;

  /// No description provided for @monitoringV2Label4.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get monitoringV2Label4;

  /// No description provided for @monitoringV2Label5.
  ///
  /// In en, this message translates to:
  /// **'Screen / function'**
  String get monitoringV2Label5;

  /// No description provided for @monitoringV2Label6.
  ///
  /// In en, this message translates to:
  /// **'Show used functions only'**
  String get monitoringV2Label6;

  /// No description provided for @monitoringV2Label7.
  ///
  /// In en, this message translates to:
  /// **'Show all functions'**
  String get monitoringV2Label7;

  /// No description provided for @monitoringV2Label8.
  ///
  /// In en, this message translates to:
  /// **'FilaLog – Usage statistics'**
  String get monitoringV2Label8;

  /// No description provided for @monitoringV2Label9.
  ///
  /// In en, this message translates to:
  /// **'No statistics available.'**
  String get monitoringV2Label9;

  /// No description provided for @monitoringV2Label10.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics are disabled.'**
  String get monitoringV2Label10;

  /// No description provided for @monitoringV2Label11.
  ///
  /// In en, this message translates to:
  /// **'App usage and guests'**
  String get monitoringV2Label11;

  /// No description provided for @monitoringV2Label12.
  ///
  /// In en, this message translates to:
  /// **'App starts today'**
  String get monitoringV2Label12;

  /// No description provided for @monitoringV2Label13.
  ///
  /// In en, this message translates to:
  /// **'App starts total'**
  String get monitoringV2Label13;

  /// No description provided for @monitoringV2Label14.
  ///
  /// In en, this message translates to:
  /// **'Guest starts today'**
  String get monitoringV2Label14;

  /// No description provided for @monitoringV2Label15.
  ///
  /// In en, this message translates to:
  /// **'Guest starts total'**
  String get monitoringV2Label15;

  /// No description provided for @monitoringV2Label16.
  ///
  /// In en, this message translates to:
  /// **'Recorded events total'**
  String get monitoringV2Label16;

  /// No description provided for @monitoringV2Label17.
  ///
  /// In en, this message translates to:
  /// **'Registered accounts'**
  String get monitoringV2Label17;

  /// No description provided for @monitoringV2Label18.
  ///
  /// In en, this message translates to:
  /// **'Currently registered accounts'**
  String get monitoringV2Label18;

  /// No description provided for @monitoringV2Label19.
  ///
  /// In en, this message translates to:
  /// **'Accounts registered today'**
  String get monitoringV2Label19;

  /// No description provided for @monitoringV2Label20.
  ///
  /// In en, this message translates to:
  /// **'Registered in the last 7 days'**
  String get monitoringV2Label20;

  /// No description provided for @monitoringV2Label21.
  ///
  /// In en, this message translates to:
  /// **'Accounts with filaments'**
  String get monitoringV2Label21;

  /// No description provided for @monitoringV2Label22.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get monitoringV2Label22;

  /// No description provided for @monitoringV2Label23.
  ///
  /// In en, this message translates to:
  /// **'Accounts with active paid subscriptions'**
  String get monitoringV2Label23;

  /// No description provided for @monitoringV2Label24.
  ///
  /// In en, this message translates to:
  /// **'Active monthly subscriptions (Android)'**
  String get monitoringV2Label24;

  /// No description provided for @monitoringV2Label25.
  ///
  /// In en, this message translates to:
  /// **'Active annual subscriptions (Android)'**
  String get monitoringV2Label25;

  /// No description provided for @monitoringV2Label26.
  ///
  /// In en, this message translates to:
  /// **'Active Paddle subscriptions'**
  String get monitoringV2Label26;

  /// No description provided for @monitoringV2Label27.
  ///
  /// In en, this message translates to:
  /// **'Manual or unverified premium'**
  String get monitoringV2Label27;

  /// No description provided for @monitoringV2Label28.
  ///
  /// In en, this message translates to:
  /// **'Recorded payments and purchases'**
  String get monitoringV2Label28;

  /// No description provided for @monitoringV2Label29.
  ///
  /// In en, this message translates to:
  /// **'Paddle live transactions'**
  String get monitoringV2Label29;

  /// No description provided for @monitoringV2Label30.
  ///
  /// In en, this message translates to:
  /// **'Recorded Google Play purchases'**
  String get monitoringV2Label30;

  /// No description provided for @monitoringV2Label31.
  ///
  /// In en, this message translates to:
  /// **'Paddle payments less refunds'**
  String get monitoringV2Label31;

  /// No description provided for @monitoringV2Label32.
  ///
  /// In en, this message translates to:
  /// **'Estimated Google Play purchase amount'**
  String get monitoringV2Label32;

  /// No description provided for @monitoringV2Label33.
  ///
  /// In en, this message translates to:
  /// **'Platform usage'**
  String get monitoringV2Label33;

  /// No description provided for @monitoringV2Label34.
  ///
  /// In en, this message translates to:
  /// **'Web events'**
  String get monitoringV2Label34;

  /// No description provided for @monitoringV2Label35.
  ///
  /// In en, this message translates to:
  /// **'Android events'**
  String get monitoringV2Label35;

  /// No description provided for @monitoringV2Label36.
  ///
  /// In en, this message translates to:
  /// **'Screen views'**
  String get monitoringV2Label36;

  /// No description provided for @monitoringV2Label37.
  ///
  /// In en, this message translates to:
  /// **'Function usage'**
  String get monitoringV2Label37;

  /// No description provided for @monitoringV2Note0.
  ///
  /// In en, this message translates to:
  /// **'Accounts: Firebase Authentication. Inventory and premium: Firestore. Usage events: since monitoring rollout. Day boundaries: UTC.'**
  String get monitoringV2Note0;

  /// No description provided for @monitoringV2Note1.
  ///
  /// In en, this message translates to:
  /// **'Guest starts and app starts are events, not distinct people.'**
  String get monitoringV2Note1;

  /// No description provided for @monitoringV2Note2.
  ///
  /// In en, this message translates to:
  /// **'Deleted accounts are excluded. Accounts with filaments refer to existing app records.'**
  String get monitoringV2Note2;

  /// No description provided for @monitoringV2Note3.
  ///
  /// In en, this message translates to:
  /// **'Paddle amounts include recorded live payments and renewals less recorded refunds. Google Play amounts are estimates based on recorded purchases and configured prices. Neither represents complete revenue or payouts.'**
  String get monitoringV2Note3;

  /// No description provided for @monitoringV2Note4.
  ///
  /// In en, this message translates to:
  /// **'Events are counted, not distinct users. Other platforms may be included in the total.'**
  String get monitoringV2Note4;

  /// No description provided for @monitoringV2ResumesToday.
  ///
  /// In en, this message translates to:
  /// **'App resumes today'**
  String get monitoringV2ResumesToday;

  /// No description provided for @monitoringV2ResumesTotal.
  ///
  /// In en, this message translates to:
  /// **'App resumes total'**
  String get monitoringV2ResumesTotal;

  /// No description provided for @monitoringV2PremiumTotal.
  ///
  /// In en, this message translates to:
  /// **'Total active premium accounts'**
  String get monitoringV2PremiumTotal;

  /// No description provided for @monitoringV2Error0.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the administrator account.'**
  String get monitoringV2Error0;

  /// No description provided for @monitoringV2Error1.
  ///
  /// In en, this message translates to:
  /// **'Statistics could not be read.'**
  String get monitoringV2Error1;

  /// No description provided for @monitoringV2Error2.
  ///
  /// In en, this message translates to:
  /// **'Access to administrator statistics denied.'**
  String get monitoringV2Error2;

  /// No description provided for @monitoringV2Error3.
  ///
  /// In en, this message translates to:
  /// **'The statistics function has not been deployed.'**
  String get monitoringV2Error3;

  /// No description provided for @monitoringV2Error4.
  ///
  /// In en, this message translates to:
  /// **'Monitoring is currently disabled.'**
  String get monitoringV2Error4;

  /// No description provided for @monitoringV2Error5.
  ///
  /// In en, this message translates to:
  /// **'Statistics are currently unavailable.'**
  String get monitoringV2Error5;

  /// No description provided for @monitoringV2Refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get monitoringV2Refresh;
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
