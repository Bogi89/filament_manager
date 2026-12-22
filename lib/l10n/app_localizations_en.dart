// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dashboard => 'Dashboard';

  @override
  String get filament => 'Filament';

  @override
  String get filaments => 'Filaments';

  @override
  String get cost => 'Costs';

  @override
  String get history => 'History';

  @override
  String get statistics => 'Statistics';

  @override
  String get settings => 'Settings';

  @override
  String get design => 'Design';

  @override
  String get language => 'Language';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get german => 'German';

  @override
  String get english => 'English';

  @override
  String get critical => 'Critical';

  @override
  String criticalFilaments(int count) {
    return '$count critical filament(s)';
  }

  @override
  String get filter => 'Filter';

  @override
  String get all => 'All';

  @override
  String get close => 'Close';

  @override
  String get searchFilament => 'Search filament...';

  @override
  String get manufacturer => 'Manufacturer';

  @override
  String get material => 'Material';

  @override
  String get editFilament => 'Edit filament';

  @override
  String get variant => 'Variant';

  @override
  String get color => 'Color';

  @override
  String get diameter => 'Diameter';

  @override
  String get materialDensity => 'Material density (g/cm³)';

  @override
  String get optional => 'Optional';

  @override
  String get price => 'Price';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorWhite => 'White';

  @override
  String get colorGray => 'Gray';

  @override
  String get colorRed => 'Red';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorTurquoise => 'Turquoise';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorSilver => 'Silver';

  @override
  String get colorBronze => 'Bronze';

  @override
  String get colorCopper => 'Copper';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorCream => 'Cream';

  @override
  String get colorCyan => 'Cyan';

  @override
  String get colorMagenta => 'Magenta';

  @override
  String get colorAnthracite => 'Anthracite';

  @override
  String get colorGraphite => 'Graphite';

  @override
  String get colorKhaki => 'Khaki';

  @override
  String get colorOlive => 'Olive';

  @override
  String get colorLime => 'Lime';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorBurgundy => 'Burgundy';

  @override
  String get colorTerracotta => 'Terracotta';

  @override
  String get colorPeach => 'Peach';

  @override
  String get colorApricot => 'Apricot';

  @override
  String get colorLavender => 'Lavender';

  @override
  String get colorClear => 'Clear';

  @override
  String get colorTransparent => 'Transparent';

  @override
  String get colorNatural => 'Natural';

  @override
  String get colorDarkBlue => 'Dark Blue';

  @override
  String get colorLightBlue => 'Light Blue';

  @override
  String get colorDarkGreen => 'Dark Green';

  @override
  String get colorLightGreen => 'Light Green';

  @override
  String get colorDarkRed => 'Dark Red';

  @override
  String get colorLightRed => 'Light Red';

  @override
  String get colorDarkGray => 'Dark Gray';

  @override
  String get colorLightGray => 'Light Gray';

  @override
  String get colorDarkBrown => 'Dark Brown';

  @override
  String get colorLightBrown => 'Light Brown';

  @override
  String get colorDarkOrange => 'Dark Orange';

  @override
  String get colorLightOrange => 'Light Orange';

  @override
  String get remainingWeight => 'Remaining weight';

  @override
  String get editRemainingWeight => 'Edit remaining weight';

  @override
  String get remainingWeightGrams => 'Remaining weight (g)';

  @override
  String get spools => 'Spools';

  @override
  String get storageLocation => 'Storage location';

  @override
  String get storagePosition => 'Position / compartment';

  @override
  String storagePlaceCount(int count) {
    return '$count storage locations';
  }

  @override
  String get spool => 'Spool';

  @override
  String get editSpool => 'Edit spool';

  @override
  String get weight => 'Weight';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get deleteLastSpool => 'Delete last spool';

  @override
  String get deleteSpool => 'Delete spool';

  @override
  String get delete => 'Delete';

  @override
  String get deletePrintJob => 'Delete print job';

  @override
  String get deletePrintJobConfirm => 'Do you really want to delete this print job?';

  @override
  String get insufficientFilamentStock => 'Not enough filament stock for this change.';

  @override
  String get newSpool => 'New spool';

  @override
  String get addSpool => 'Add spool';

  @override
  String get selectMaterial => 'Select material';

  @override
  String get nozzle => 'Nozzle';

  @override
  String get bed => 'Bed';

  @override
  String spoolNumber(int number) {
    return 'Spool $number';
  }

  @override
  String remainingWeightOfTotal(int remainingWeight, int totalWeight) {
    return '$remainingWeight g of $totalWeight g';
  }

  @override
  String get deleteAndRemoveFilament => 'Delete & remove filament';

  @override
  String get deleteFilamentTitle => 'Delete filament?';

  @override
  String get deleteFilamentConfirmation => 'Do you really want to delete this filament?';

  @override
  String get deleteLastSpoolWarning => 'This filament will no longer contain any spools.\n\nDelete filament completely?';

  @override
  String deleteSpoolConfirmation(int number) {
    return 'Are you sure you want to delete spool $number?';
  }

  @override
  String get sort => 'Sort';

  @override
  String get sortByMaterial => 'By material';

  @override
  String get sortByRemainingWeight => 'By remaining weight';

  @override
  String get sortByName => 'By name';

  @override
  String get reset => 'Reset';

  @override
  String get warningFilament => 'Filament Monitoring';

  @override
  String warningBelow(String percent) {
    return 'Warning below $percent%';
  }

  @override
  String get backup => 'Backup';

  @override
  String get backupExport => 'Export Backup';

  @override
  String get backupImport => 'Import Backup';

  @override
  String get backupSaveDialog => 'Save Backup';

  @override
  String get backupCreated => 'Backup saved.';

  @override
  String get backupLoaded => 'Backup restored successfully.';

  @override
  String get backupLoadError => 'The backup file could not be read.';

  @override
  String get backupDescription => 'Backs up filaments, spools and print jobs as a JSON file. Importing completely replaces your current inventory. Account data and app settings are not included.';

  @override
  String get backupBrowserDownload => 'The download was handed over to the browser. Check whether the backup file was saved.';

  @override
  String get backupExportError => 'The backup could not be exported. Check your inventory and available storage.';

  @override
  String get backupUnavailable => 'Backup is currently unavailable. Wait until your inventory and sign-in are ready. If syncing failed, reload your inventory.';

  @override
  String get backupWorking => 'Processing backup…';

  @override
  String get backupReplaceTitle => 'Replace your entire inventory?';

  @override
  String get backupReplaceWarning => 'This import replaces all current filaments, spools and print jobs. Inventories are not merged. Even an empty backup replaces your current inventory.';

  @override
  String backupCurrentCounts(int filamentCount, int jobCount) {
    return 'Current: $filamentCount filaments, $jobCount print jobs.';
  }

  @override
  String backupIncomingCounts(int filamentCount, int jobCount) {
    return 'Backup: $filamentCount filaments, $jobCount print jobs.';
  }

  @override
  String get backupExportBeforeReplace => 'Create a current backup before replacing your inventory. The import cannot simply be undone.';

  @override
  String get backupReplaceAction => 'Replace inventory';

  @override
  String get backupFileSizeError => 'The backup file is too large. The maximum is 10 MiB per file.';

  @override
  String get backupInvalidFile => 'Invalid or damaged backup file. Your inventory has not been changed.';

  @override
  String get backupCloudSizeError => 'The backup is too large for cloud storage. The import was stopped before saving.';

  @override
  String get backupRestoreNotConfirmed => 'Restoration could not be confirmed. Check your sign-in and inventory. If a cloud error occurred, syncing may still be pending. Do not import the file again before checking your inventory.';

  @override
  String get support => 'Support';

  @override
  String get errorReportSubject => 'Error Report FilaLog';

  @override
  String get sendFeedback => 'Send Feedback';

  @override
  String get reportError => 'Report an error';

  @override
  String get rateApp => 'Rate App';

  @override
  String get contact => 'Contact';

  @override
  String get contactSubject => 'Support FilaLog';

  @override
  String get help => 'Help';

  @override
  String get firstSteps => 'Getting Started';

  @override
  String get addFilament => 'Add Filament';

  @override
  String get createPrintJob => 'Create Print Job';

  @override
  String get understandStatistics => 'Understanding Statistics';

  @override
  String get backupAndRestore => 'Backup & Restore';

  @override
  String get helpFirstStepsTitle => 'Getting Started';

  @override
  String get helpFirstStepsIntroduction => 'Welcome to FilaLog. This guide will help you get started and explains the most important features of the app.';

  @override
  String get helpFirstStepsFilamentTitle => '1. Add Filament';

  @override
  String get helpFirstStepsFilamentContent => 'First, add your first filament. All other features are based on your filament inventory.';

  @override
  String get helpFirstStepsPrintTitle => '2. Create a Print Job';

  @override
  String get helpFirstStepsPrintContent => 'Next, create a print job. Filament consumption is calculated automatically and deducted from your inventory.';

  @override
  String get helpFirstStepsStatisticsTitle => '3. Use Statistics';

  @override
  String get helpFirstStepsStatisticsContent => 'The statistics section gives you an overview of your consumption, costs, and print history.';

  @override
  String get helpFirstStepsBackupTitle => '4. Create a Backup';

  @override
  String get helpFirstStepsBackupContent => 'Create regular backups of your data so that your filament inventory and print history are always protected.';

  @override
  String get helpFirstStepsTip => 'Tip: Start with a few filaments. This helps you get familiar with the app quickly and keeps everything easy to manage.';

  @override
  String get helpAddFilamentTitle => 'Add Filament';

  @override
  String get helpAddFilamentIntroduction => 'This page explains how to add a new filament correctly and which information is required.';

  @override
  String get helpAddFilamentNewTitle => 'Add a New Filament';

  @override
  String get helpAddFilamentNewContent => 'Open the filament section and tap the button to add a new filament.';

  @override
  String get helpAddFilamentSelectTitle => 'Select Filament';

  @override
  String get helpAddFilamentSelectContent => 'Select the manufacturer, material, variant, and color. Many values are automatically filled in from the filament catalog.';

  @override
  String get helpAddFilamentSettingsTitle => 'Print Settings';

  @override
  String get helpAddFilamentSettingsContent => 'Check the diameter as well as nozzle and bed temperature. These values are automatically suggested based on the material.';

  @override
  String get helpAddFilamentStockTitle => 'Stock and Costs';

  @override
  String get helpAddFilamentStockContent => 'Set the spool weight, current stock, and purchase price. These details are later used for cost calculation and inventory management.';

  @override
  String get helpAddFilamentTip => 'Tip: Use the integrated filament catalog whenever possible. This automatically fills in many fields and helps prevent input errors.';

  @override
  String get helpPrintJobTitle => 'Create a Print Job';

  @override
  String get helpPrintJobIntroduction => 'A print job allows you to document your prints while filament consumption is calculated automatically.';

  @override
  String get helpPrintJobNewTitle => 'Create a New Print Job';

  @override
  String get helpPrintJobNewContent => 'Open the \"History\" section and create a new print job.';

  @override
  String get helpPrintJobFilamentTitle => 'Select Filament';

  @override
  String get helpPrintJobFilamentContent => 'Select the filament used from your inventory. Only available filaments can be used.';

  @override
  String get helpPrintJobUsageTitle => 'Enter Consumption';

  @override
  String get helpPrintJobUsageContent => 'Enter how many grams of filament were used. The inventory will then be updated automatically.';

  @override
  String get helpPrintJobInfoTitle => 'Print Information';

  @override
  String get helpPrintJobInfoContent => 'Optionally, you can save the print duration, printer, notes, or other information to keep track of your prints later.';

  @override
  String get helpPrintJobTip => 'Tip: Enter your print jobs as soon as possible after printing. This keeps your inventory and statistics up to date.';

  @override
  String get helpStatisticsTitle => 'Understanding Statistics';

  @override
  String get helpStatisticsIntroduction => 'The statistics show you an overview of your filament consumption, your print jobs, and the resulting costs.';

  @override
  String get helpStatisticsUsageTitle => 'Consumption';

  @override
  String get helpStatisticsUsageContent => 'Here you can see how much filament has been used in total and which materials are used most frequently.';

  @override
  String get helpStatisticsCostsTitle => 'Costs';

  @override
  String get helpStatisticsCostsContent => 'The cost overview calculates your material costs based on the stored filament price and actual consumption.';

  @override
  String get helpStatisticsHistoryTitle => 'Print History';

  @override
  String get helpStatisticsHistoryContent => 'All completed print jobs are automatically included in your statistics.';

  @override
  String get helpStatisticsAnalysisTitle => 'Analysis';

  @override
  String get helpStatisticsAnalysisContent => 'Use the charts and overviews to analyze consumption, costs, and material usage over time.';

  @override
  String get helpStatisticsTip => 'Tip: The more complete your print jobs are, the more accurate your statistics will be.';

  @override
  String get helpBackupTitle => 'Backup & Restore';

  @override
  String get helpBackupIntroduction => 'A backup lets you save your filaments, spools and print jobs. Account data and app settings are not included.';

  @override
  String get helpBackupCreateTitle => 'Create a Backup';

  @override
  String get helpBackupCreateContent => 'Export a JSON file regularly. In the browser, check that the file has actually downloaded after exporting.';

  @override
  String get helpBackupRestoreTitle => 'Restore a Backup';

  @override
  String get helpBackupRestoreContent => 'Select a backup file. FilaLog checks the file and displays the numbers of existing and incoming filaments and print jobs. Your current inventory is replaced only after you confirm, even by an empty backup. Create a current backup first.';

  @override
  String get helpBackupFileTitle => 'Backup File';

  @override
  String get helpBackupFileContent => 'Keep your backup file in a secure place. It may contain personal storage locations, project names or costs. Only share it intentionally.';

  @override
  String get helpBackupRegularTitle => 'Back Up Regularly';

  @override
  String get helpBackupRegularContent => 'Create an up-to-date backup especially before making major changes or updating the app.';

  @override
  String get helpBackupTip => 'Tip: Keep several recent backups separately. A damaged file cannot be restored. Cloud accounts have an additional size limit.';

  @override
  String get whatsNew => 'What\'s New';

  @override
  String get version12 => 'Version 1.2';

  @override
  String get version12Description => 'New features and improvements';

  @override
  String get whatsNewVersion120 => 'Version 1.2.0';

  @override
  String get whatsNewVersion120Content => '• Filament density is automatically loaded from the catalog and can be adjusted manually\n• Enhanced print cost calculator with additional cost options\n• Add multiple spools with individual weights and prices when creating a filament\n• Select a specific spool for print jobs when multiple spools are available\n• Filament and spool counts are displayed separately\n• Improved color display in the print cost calculator\n• Technical optimizations and improved Android compatibility';

  @override
  String get version11 => 'Version 1.1';

  @override
  String get version11Description => 'New features and improvements';

  @override
  String get whatsNewVersion111 => 'Version 1.1.1';

  @override
  String get whatsNewVersion111Content => '• Storage locations are now fully displayed in the filament overview\n• Improved display of storage locations for individual spools\n• Minor improvements to filament management';

  @override
  String get whatsNewVersion110 => 'Version 1.1.0';

  @override
  String get whatsNewVersion110Content => '• New filament materials and matching spool images\n• Improved automatic temperature recommendations\n• Add and edit filament storage locations\n• Improved filament management and color display\n• Updated filament catalog with corrected color codes\n• Bug fixes and stability improvements';

  @override
  String get version10 => 'Version 1.0';

  @override
  String get firstOfficialRelease => 'First Official Release';

  @override
  String get versionHistory => 'Version History';

  @override
  String get whatsNewIntroduction => 'Here you can find the new features and improvements introduced in each version of FilaLog.';

  @override
  String get whatsNewVersion100 => 'Version 1.0.0';

  @override
  String get whatsNewVersion100Content => '• First official release\n• Filament management\n• Print history\n• Cost calculation\n• Statistics\n• Backup & Restore\n• User account\n• Guest mode\n• Help section\n• Legal information';

  @override
  String get whatsNewTip => 'New features will be added here after each update, so you can always keep track of all changes.';

  @override
  String get legal => 'Legal';

  @override
  String get legalLastUpdated => 'Last updated';

  @override
  String get legalLastUpdatedValue => 'August 2026';

  @override
  String get legalAllRightsReserved => 'All rights reserved.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyUpdated => '18.12.2026';

  @override
  String get privacyPolicyResponsible => 'Controller and scope';

  @override
  String get privacyPolicyResponsibleLabel => 'Controller for FilaLog';

  @override
  String get privacyPolicyResponsibleName => 'Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Germany.';

  @override
  String get privacyPolicyContact => 'Contact';

  @override
  String get privacyPolicyContactMissing => 'support@filalog.de. This notice covers FilaLog on the web (filalog.de) and as an Android app, including guest mode, accounts, Premium and public information pages.';

  @override
  String get privacyPolicyTechnicalTitle => 'Technical operation and security';

  @override
  String get privacyPolicyHostingTitle => 'Hosting and access';

  @override
  String get privacyPolicyHostingContent => 'When you access the website or the app makes network requests, the services involved process information including IP address, time, requested resources, browser or device information and technical response or error data. Firebase Hosting, Authentication, Cloud Firestore and Cloud Functions provide the website, sign-in, synchronisation and backend functions. Purposes are service delivery, troubleshooting, stability and abuse prevention. The legal basis is Article 6(1)(b) GDPR where necessary for the requested service, otherwise Article 6(1)(f) for the legitimate interest in secure and reliable operation.';

  @override
  String get privacyPolicyAppCheckTitle => 'App Check and security checks';

  @override
  String get privacyPolicyAppCheckContent => 'Firebase App Check helps protect backend services from unauthorised access. Depending on the platform and active configuration, reCAPTCHA on the web and Google Play Integrity on Android may be used. This involves technical app and device information, integrity evidence, IP addresses and verification tokens. The purpose is security and abuse prevention (Article 6(1)(f) GDPR). Where terminal equipment is accessed, the exemption under section 25(2) TDDDG applies only if the access is strictly necessary for the service explicitly requested.';

  @override
  String get privacyPolicyExternalResourcesTitle => 'External technical resources';

  @override
  String get privacyPolicyExternalResourcesContent => 'The web app loads technical libraries from Google/Firebase services and the Paddle payment SDK. The Paddle SDK may load as soon as the app is opened, not only when a purchase is made. Connection data is transmitted to the respective providers; their software may also access browser storage. Merely opening the page does not constitute consent to optional analytics or other non-essential terminal equipment access. Where such processing requires consent, it may take place only after valid consent (Article 6(1)(a) GDPR and section 25(1) TDDDG).';

  @override
  String get privacyPolicyStoredDataTitle => 'Local data, guest mode and settings';

  @override
  String get privacyPolicyLocalDataTitle => 'Inventory and print jobs';

  @override
  String get privacyPolicyLocalDataContent => 'FilaLog stores your entered filament and spool data, such as material, manufacturer, colour, density, weights, prices, storage positions and printing temperatures, as well as print jobs, project names, consumption, calculation and cost data locally in the app or browser. Free-text fields may contain personal data. Enter only the information you need. When using an account, inventory data is also synchronised as described below. Processing serves the requested management and calculation functions (Article 6(1)(b) GDPR).';

  @override
  String get privacyPolicyGuestModeTitle => 'Guest mode and trial';

  @override
  String get privacyPolicyGuestModeContent => 'Guest mode is available without registration; guest inventory is managed locally. Technical network data may still be processed. The start and prior use of the free trial are stored locally to determine access entitlement. Upon registration, the previous trial start may be transferred to the account. Trial information may remain stored beyond the end of the trial to take account of prior use. Purposes are providing the trial and preventing repeated use (Article 6(1)(b) or (f) GDPR).';

  @override
  String get privacyPolicyDeviceStorageTitle => 'Device storage and backups';

  @override
  String get privacyPolicyDeviceStorageContent => 'The app uses local storage for inventory, preferences (such as language and theme), sessions, trial information and local synchronisation backups. The selected language may be stored in the browser on information pages. Access to terminal equipment storage that is strictly necessary for explicitly requested functions is based on section 25(2) TDDDG; consent to other access, where required, is governed by section 25(1) TDDDG. Further processing of personal data is based on Article 6(1)(b) GDPR for the requested service or (f) for necessary security purposes. You manage exported backup files yourself. Local data generally remains stored until the intended cleanup, modification or deletion via the app, browser or device.';

  @override
  String get privacyPolicyAccountTitle => 'Account and synchronisation';

  @override
  String get privacyPolicyUserAccountTitle => 'Registration and sign-in';

  @override
  String get privacyPolicyUserAccountContent => 'Firebase Authentication processes the account identifier (UID), email address, sign-in method, verification status, creation and sign-in information and session tokens. For email sign-in, your password is transmitted to Firebase Authentication for authentication. FilaLog does not maintain its own password database. The data is necessary for the account, email verification, secure sign-in, reauthentication and access checks (Article 6(1)(b) GDPR; security processing under (f)).';

  @override
  String get privacyPolicyGoogleSignInTitle => 'Optional Google sign-in';

  @override
  String get privacyPolicyGoogleSignInContent => 'If you choose Google to sign in or register, authentication is handled by Google and Firebase. Depending on the permissions granted, the Google account identifier, email address, supplied basic profile information and sign-in tokens are processed. FilaLog does not receive your Google password. The data serves your chosen sign-in method and account association (Article 6(1)(b) GDPR). Google’s own processing is governed by its privacy policy. You can use email sign-in instead.';

  @override
  String get privacyPolicySyncTitle => 'Cloud synchronisation';

  @override
  String get privacyPolicySyncContent => 'With a registered account, filament, spool and print job data is associated with your UID and stored in Cloud Firestore so it is available on supported devices. Existing guest data may be transferred when an account is created. Local account-related backups and pending changes help with temporary connectivity issues and reauthentication. Processing serves contractual performance (Article 6(1)(b) GDPR). Without the necessary account and inventory information, account functions or synchronisation cannot be provided; local guest use remains possible within the available entitlement.';

  @override
  String get privacyPolicyPremiumTitle => 'Premium, payments and contract management';

  @override
  String get privacyPolicyPaddleTitle => 'Web subscriptions through Paddle';

  @override
  String get privacyPolicyPaddleContent => 'Web purchases are made through Paddle as reseller (Merchant of Record). Paddle processes purchase, payment, billing, contact and transaction data in particular for its own purchase contract. For association and verification, FilaLog receives or processes checkout references, UID-related mappings, purchase and subscription identifiers, plan, amount, currency, status, term information and refund information. A checkout reference is valid for a limited time; expiry is not the same as immediate deletion. Paddle’s checkout details and privacy information apply to Paddle as seller.';

  @override
  String get privacyPolicyGooglePlayTitle => 'Android subscriptions through Google Play';

  @override
  String get privacyPolicyGooglePlayContent => 'For Android purchases, Google Play processes purchase and payment data under the applicable store terms. To associate purchases with the FilaLog account, processing includes a derived account identifier, purchase tokens for server-side verification, purchase and subscription information, plan and term. Server records also use hashes of purchase tokens. Status notifications from Google enable verification of renewals, cancellations and changes to access entitlement. The specific seller is identified in the purchase process. Hashes and purchase identifiers are not automatically anonymous.';

  @override
  String get privacyPolicyPaymentPurposeTitle => 'Activation and purchase records';

  @override
  String get privacyPolicyPaymentPurposeContent => 'FilaLog uses this data to activate, restore and verify Premium, handle purchase-related enquiries and detect incorrect associations or abuse. Legal bases are Article 6(1)(b) GDPR for contractual performance, (f) for secure and traceable purchase association, and (c) where statutory retention obligations apply. Purchase records used for statistics may also contain amounts, statuses, refunds and provider identifiers. You enter payment details with the respective provider, not in a separate FilaLog payment form. New purchases are offered through Paddle or Google Play; PayPal is not a current purchase route.';

  @override
  String get privacyPolicyMonitoringTitle => 'Operational data and usage statistics';

  @override
  String get privacyPolicyHistoricalStatsTitle => 'Existing operational and statistical data';

  @override
  String get privacyPolicyHistoricalStatsContent => 'Existing account, inventory and purchase data may be evaluated into aggregate figures for operation, troubleshooting and product development (Article 6(1)(f) GDPR where necessary and where your interests do not override those interests). Earlier app versions also recorded guest identifiers, app starts and usage states. Older server-side records may remain; a technical identifier alone does not make them anonymous. The new app version no longer uses the former guest tracking calls to store new statistical data. This does not automatically delete historical records.';

  @override
  String get privacyPolicyMonitoringV2Title => 'Prepared but not yet enabled monitoring';

  @override
  String get privacyPolicyMonitoringV2Content => 'The new Monitoring V2 is prepared but disabled in this version. If enabled later, it is intended to aggregate events such as app starts, page views and feature actions into daily counts using an event identifier, platform and, where applicable, page name. It is not intended for individual usage profiles or persistent guest identifiers. For signed-in requests, the UID may be used on the server for access and deletion checks. The planned daily counts contain no UID; a hash with a 48-hour expiry is intended to identify duplicate events. This does not guarantee actual deletion after exactly 48 hours. Before activation, actual processing and legal bases will be specified and required consent obtained. Technical operational logs are separate.';

  @override
  String get privacyPolicyQuestionsTitle => 'Support, cancellation and withdrawal';

  @override
  String get privacyPolicyQuestionsContactTitle => 'Contact by email or letter';

  @override
  String get privacyPolicyQuestionsContactContent => 'When you contact FilaLog, we process your email address or contact details, message, voluntarily supplied information and, where applicable, case or purchase identifiers. The existing mailbox support@filalog.de is operated through STRATO. Purposes are handling your request and, where applicable, contract management, safeguarding statutory rights and documenting communication. Legal bases are Article 6(1)(b) GDPR for contractual enquiries, (c) for legal obligations and (f) for other legitimate support and documentation interests. Please do not send passwords or full payment details. When using sellers’ cancellation or withdrawal routes, their privacy information applies.';

  @override
  String get privacyPolicyDirectWithdrawalTitle => 'Prepared direct withdrawal form';

  @override
  String get privacyPolicyDirectWithdrawalContent => 'The additional electronic FilaLog withdrawal form has not yet been released. If released later, the intended data includes name, contract or part of contract, confirmation email, language, case reference, declaration and server-side receipt time for handling and evidence. The declaration and separate delivery states are intended to be stored in Firestore, with a confirmation and internal notification sent through the existing STRATO mailbox. A declaration fingerprint, pseudonymous recipient key and recipient/global counters are intended to prevent duplicate submissions and abuse, without storing the raw IP in those counters. Infrastructure logs may independently contain IP addresses. Before activation, the specific legal bases, recipients and retention will be determined; intended bases are statutory obligations, contractual handling and necessary abuse prevention and evidence interests (Article 6(1)(c), (b) or (f) GDPR). Until then, consumers use the available seller routes or, for direct FilaLog contracts, email or letter.';

  @override
  String get privacyPolicyRecipientsTitle => 'Recipients and international data processing';

  @override
  String get privacyPolicyNoSharingTitle => 'Service providers and other recipients';

  @override
  String get privacyPolicyNoSharingContent => 'Firebase/Google Cloud services (Google) are used for technical provision, and STRATO GmbH for the email mailbox. Where they process data on our behalf, the relevant processor requirements under Article 28 GDPR apply. Google may also be a controller for its own service data and Google sign-in. Paddle and Google Play process purchase and payment data for their own processing and contractual obligations in particular. The specific provider and seller entity is identified in the respective contractual information. Additional recipients may be involved in particular for statutory disclosure obligations or where necessary to establish or defend legal claims.';

  @override
  String get privacyPolicyRegionsTitle => 'Storage locations and transfers';

  @override
  String get privacyPolicyRegionsContent => 'The FilaLog Firestore database is located in European multi-region eur3; backend Functions are configured for europe-west1. This does not mean that all data is processed exclusively in the EU. According to Firebase, Authentication is operated in the United States. Other infrastructure, hosting, support and payment services may also process data outside the EEA. Transfers subject to Chapter V GDPR are governed by the applicable adequacy decisions (such as the EU-US Data Privacy Framework for appropriately certified recipients) or suitable safeguards such as EU standard contractual clauses. You may request details of the applicable safeguards and, where appropriate, a copy via support@filalog.de.';

  @override
  String get privacyPolicyProviderPrivacyTitle => 'Providers’ privacy information';

  @override
  String get privacyPolicyProviderPrivacyContent => 'Further information: Firebase – https://firebase.google.com/support/privacy; Google (including Google sign-in and Google Play) – https://policies.google.com/privacy?hl=en; Paddle – https://www.paddle.com/legal/privacy; STRATO – https://www.strato.de/datenschutz/. These providers describe their own processing, rights and, where applicable, international transfers.';

  @override
  String get privacyPolicyRetentionTitle => 'Retention and account deletion';

  @override
  String get privacyPolicyRetentionGeneralTitle => 'Retention periods';

  @override
  String get privacyPolicyRetentionGeneralContent => 'Account and inventory data is generally needed for the duration of account use. Other data depends on its purpose: as long as trial or purchase entitlement needs to be established, an enquiry or contractual matter handled, a security incident investigated or a legal obligation met. Where evidence or legal defence is necessary, data may be retained until the evidential purpose ends or applicable statutory retention or limitation periods expire. Provider backups and infrastructure logs are deleted under the applicable service retention and deletion rules. Firebase describes Authentication IP logs lasting a few weeks and Hosting IP data lasting a few months; these are not general retention periods for all FilaLog data.';

  @override
  String get privacyPolicyAccountDeletionTitle => 'Deleting your FilaLog account';

  @override
  String get privacyPolicyAccountDeletionContent => 'You can delete your account using the designated deletion function after reauthentication. The procedure is designed to remove the Firebase sign-in account, associated cloud inventory, print jobs, purchase/subscription mappings and clearly account-related monitoring data. If disrupted, deletion may be resumed through a recovery process. Local account-related cloud backups are cleaned up after confirmed deletion; separately exported backups, other accounts’ backups or independent guest data and preferences may remain. Deleting your account does not automatically terminate the subscription with the seller. You may also contact support@filalog.de independently of this process.';

  @override
  String get privacyPolicyRemainingDataTitle => 'Data that may remain after account deletion';

  @override
  String get privacyPolicyRemainingDataContent => 'Technical deletion records with account identifier, status and timestamps protect against unintended recreation and enable secure confirmation or recovery. Purchase statistics may remain without a direct UID association but may still contain identifiable transaction references. Older guest statistics that cannot reliably be associated with the account and aggregate counters are not automatically removed by account deletion. Necessary purchase, support and contractual evidence, particularly for legal obligations or legal claims, remains stored for its specific purpose (Article 6(1)(c) or (f) GDPR). Such data does not become anonymous merely by removing the UID or through hashing. Records held by the respective seller, its backups and other independent processing are not automatically deleted. You can submit additional deletion requests through support.';

  @override
  String get privacyPolicyRightsTitle => 'Your rights and supervisory authority';

  @override
  String get privacyPolicyRightsLabel => 'Access, rectification, erasure and other rights';

  @override
  String get privacyPolicyRightsContent => 'Subject to the GDPR, you have rights of access (Article 15), rectification (Article 16), erasure (Article 17), restriction (Article 18) and data portability (Article 20). Where processing relies on consent, you may withdraw it at any time with effect for the future; prior lawful processing remains unaffected. To exercise your rights, contact support@filalog.de. Proportionate identity verification may be required to protect your data.';

  @override
  String get privacyPolicyObjectionTitle => 'Right to object (Article 21 GDPR)';

  @override
  String get privacyPolicyObjectionContent => 'You may object at any time to processing based on Article 6(1)(f) GDPR on grounds relating to your particular situation. Such processing will then stop unless compelling legitimate grounds override your interests or the processing serves the establishment, exercise or defence of legal claims. You may object to processing for direct marketing at any time without giving a reason.';

  @override
  String get privacyPolicyAutomatedAccessTitle => 'Provision of data and automated access checks';

  @override
  String get privacyPolicyAutomatedAccessContent => 'Required account, trial and purchase data is used automatically to check the agreed entitlement and grant or restrict access. Without this information, the requested account or Premium functions cannot be provided. The check is based on entitlement status and purchase evidence, not on an individual advertising or behavioural profile. If you believe an access decision is incorrect or would like a person to review it, contact support@filalog.de. Voluntary information and non-essential consent are not prerequisites for using necessary functions.';

  @override
  String get privacyPolicyComplaintTitle => 'Right to lodge a complaint';

  @override
  String get privacyPolicyComplaintContent => 'Under Article 77 GDPR you have the right to lodge a complaint with a data protection supervisory authority, in particular in the place of your habitual residence, place of work or alleged infringement. For FilaLog’s location, the State Commissioner for Data Protection and Freedom of Information of North Rhine-Westphalia (LDI NRW), https://www.ldi.nrw.de/, is a relevant authority.';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get termsOfServiceScope => 'Provider and scope';

  @override
  String get termsOfServiceProviderTitle => 'Provider';

  @override
  String get termsOfServiceProviderContent => 'FilaLog is provided by Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Germany. You can contact FilaLog at support@filalog.de.';

  @override
  String get termsOfServiceAppUsageTitle => 'Scope of service';

  @override
  String get termsOfServiceAppUsageContent => 'FilaLog helps you manage filaments, spools and print jobs, analyse stock and calculate printing costs. With a registered FilaLog account, you can synchronise your inventory data across supported platforms. The agreed scope of service applies.';

  @override
  String get termsOfServiceAgreementTitle => 'Application of these terms';

  @override
  String get termsOfServiceAgreementContent => 'These terms govern use of FilaLog to the extent that they have been validly agreed. Merely opening the app or this page does not constitute separate consent to new or amended contractual terms. Statutory rights and validly agreed individual arrangements take precedence. Purchases through Paddle or Google Play are also subject to the applicable purchase terms.';

  @override
  String get termsOfServiceMembership => 'Trial, Premium and termination';

  @override
  String get termsOfServiceTrialTitle => 'Free trial';

  @override
  String get termsOfServiceTrialContent => 'New eligible users can try FilaLog free of charge for seven days, including in guest mode. A trial already used may be taken into account upon registration. The trial does not automatically become paid. After it ends, continued regular use requires valid Premium or another entitlement.';

  @override
  String get termsOfServicePurchaseTitle => 'Purchase and activation';

  @override
  String get termsOfServicePurchaseContent => 'A paid subscription arises only through a separately confirmed purchase. For web purchases, Paddle sells access as reseller; Android purchases through Google Play billing are subject to the applicable Google Play purchase terms. FilaLog remains the provider of the app. The seller, total price, billing period and purchase terms are specified in the relevant purchase process. Premium is assigned to the associated FilaLog account after purchase data is verified.';

  @override
  String get termsOfServiceDurationTitle => 'Term and renewal';

  @override
  String get termsOfServiceDurationContent => 'Depending on the platform and plan, monthly or annual billing may be available. Subscriptions may renew automatically under the purchase agreement and applicable law. Mandatory statutory rights, including any applicable right to terminate with shorter notice after the initial term, remain unaffected. Further plan information is available under “Premium & Subscription”.';

  @override
  String get termsOfServiceCancellationTitle => 'Cancellation, withdrawal and refunds';

  @override
  String get termsOfServiceCancellationContent => 'Manage web subscriptions through Paddle and Android subscriptions through Google Play. Cancellation at the end of the paid period generally stops further automatic renewals. Statutory rights to earlier termination remain unaffected. Withdrawal and refunds are separate matters. Use the relevant cancellation, withdrawal and refund information and access options. Opening a link alone does not submit a cancellation or withdrawal.';

  @override
  String get termsOfServiceUserObligations => 'Account, data and permitted use';

  @override
  String get termsOfServiceAccountTitle => 'User account';

  @override
  String get termsOfServiceAccountContent => 'Protect your account credentials. If you suspect unauthorised use, contact support. Inventory data in guest mode is managed locally; existing guest data can be transferred to your account when you register.';

  @override
  String get termsOfServiceResponsibilityTitle => 'Your input and backups';

  @override
  String get termsOfServiceResponsibilityContent => 'Take care to enter accurate information, particularly weights, prices, material data and print jobs. Calculations are based on stored values and may differ from actual consumption or costs. Use the available backup options for important data. FilaLog’s statutory obligations and your rights in the event of defects remain unaffected.';

  @override
  String get termsOfServiceMisuseTitle => 'Permitted use';

  @override
  String get termsOfServiceMisuseContent => 'Use FilaLog lawfully. In particular, do not access other people’s accounts without authorisation, bypass access restrictions to other people’s data or deliberately interfere with the security or operation of the app. Actions permitted by law remain permitted.';

  @override
  String get termsOfServiceDeletionTitle => 'Deleting your account';

  @override
  String get termsOfServiceDeletionContent => 'You can delete your FilaLog account using the designated function. Back up any data you need beforehand. Deleting your account or uninstalling the app does not automatically end a paid subscription; cancel it separately with the seller if you wish to prevent further renewals. This does not restrict your right to delete your account. Details on data processing and retention are provided in the privacy policy.';

  @override
  String get termsOfServiceLicensesRights => 'Licences and usage rights';

  @override
  String get termsOfServiceCopyrightTitle => 'Right to use FilaLog';

  @override
  String get termsOfServiceCopyrightContent => 'You may use FilaLog for your own purposes within the scope of your valid entitlement. Rights in FilaLog’s own components and third-party rights remain with their respective holders. Manufacturer information, trademarks and external data sources are not claimed wholesale as FilaLog’s property.';

  @override
  String get termsOfServiceNoDistributionTitle => 'Copying and licences';

  @override
  String get termsOfServiceNoDistributionContent => 'Copying, modifying and distributing protected components requires permission unless already permitted by law or by a licence. In particular, statutory rights relating to the use of computer programs and the licences of open-source components remain unaffected.';

  @override
  String get termsOfServiceUserDataTitle => 'Your own content';

  @override
  String get termsOfServiceUserDataContent => 'Existing rights in content you enter remain with the respective rights holders. FilaLog claims no exclusive copyright in that content. Your input is processed to provide the agreed functions and for the purposes described in the privacy policy; these terms do not grant FilaLog an unrestricted licence to exploit your data.';

  @override
  String get termsOfServiceChanges => 'Updates and consumer rights';

  @override
  String get termsOfServiceUpdatesTitle => 'Changes to the service and terms';

  @override
  String get termsOfServiceUpdatesContent => 'Required updates, including security updates, are governed by statutory obligations. Further changes to digital services are permissible only under the applicable statutory and contractual conditions. Changes to these terms do not become binding merely through publication or continued use. Where consent is required, it must be validly obtained.';

  @override
  String get termsOfServiceConsumerRightsTitle => 'Statutory rights for digital products';

  @override
  String get termsOfServiceConsumerRightsContent => 'Your statutory consumer rights relating to failure to supply, defects, required updates and modifications remain unaffected. Where the legal conditions are met, remedies may include bringing the product into conformity, a price reduction, termination and damages. These rights are not categorically excluded by the trial or use under a free-of-charge contract.';

  @override
  String get termsOfServiceFinalProvisions => 'Liability, contact and applicable law';

  @override
  String get termsOfServiceLiabilityTitle => 'Liability and calculation information';

  @override
  String get termsOfServiceLiabilityContent => 'Liability is governed by statutory law. FilaLog provides management and calculation tools but does not control a 3D printer or verify the suitability of materials or parts for a particular purpose. Follow current manufacturer instructions. These notes do not exclude statutory liability or statutory rights in the event of defects.';

  @override
  String get termsOfServiceSupportTitle => 'Support and further information';

  @override
  String get termsOfServiceSupportContent => 'For questions about the app, your account or Premium activation, contact support@filalog.de. For purchase-related questions, the relevant seller’s contact channels are also available. Do not send passwords or full payment details. Further details are available in the Premium & Subscription, privacy, withdrawal and refund information.';

  @override
  String get termsOfServiceApplicableLawTitle => 'Applicable law';

  @override
  String get termsOfServiceApplicableLawContent => 'Contracts concluded directly with FilaLog are governed by German law to the extent that this choice of law is permitted. If you are a consumer, this does not deprive you of the protection of mandatory provisions of the law that would apply without that choice, in particular the law of your habitual residence where the statutory conditions are met. Purchase contracts with other sellers are subject to their validly agreed terms and applicable law.';

  @override
  String get imprint => 'Legal Notice';

  @override
  String get imprintUpdated => '16 December 2026';

  @override
  String get imprintLegalBasis => 'Provider information pursuant to section 5 of the German Digital Services Act (DDG).';

  @override
  String get imprintTaxStatusLabel => 'VAT status';

  @override
  String get imprintTaxStatusValue => 'Small business under section 19 of the German VAT Act (UStG).';

  @override
  String get imprintDisputeTitle => 'Consumer dispute resolution';

  @override
  String get imprintDisputeContent => 'I am neither obliged nor willing to participate in dispute resolution proceedings before a consumer arbitration body. Statutory information obligations in individual disputes under section 37 of the German Consumer Dispute Resolution Act (VSBG) remain unaffected.';

  @override
  String get imprintProviderDetailsTitle => 'Provider Information';

  @override
  String get imprintAppNameLabel => 'App Name';

  @override
  String get imprintAppNameValue => 'FilaLog';

  @override
  String get imprintDeveloperLabel => 'Owner';

  @override
  String get imprintDeveloperValue => 'Robin Pniok';

  @override
  String get imprintAddressLabel => 'Address';

  @override
  String get imprintAddressValue => 'Diebesweg 8b\n58507 Lüdenscheid\nGermany';

  @override
  String get imprintContactTitle => 'Contact';

  @override
  String get imprintEmailLabel => 'Email';

  @override
  String get imprintEmailValue => 'support@filalog.de';

  @override
  String get imprintWebsiteLabel => 'Website';

  @override
  String get imprintWebsiteValue => 'https://filalog.de';

  @override
  String get imprintCompanyInformationTitle => 'Company Information';

  @override
  String get imprintCompanyFormLabel => 'Legal Form';

  @override
  String get imprintCompanyFormValue => 'Sole proprietorship';

  @override
  String get imprintBusinessPurposeLabel => 'Business Purpose';

  @override
  String get imprintBusinessPurposeValue => 'Development and provision of FilaLog as a web application and Android app for managing 3D printing filament and spools, calculating printing costs, managing print jobs, analysing inventory and synchronising cloud data for registered accounts.';

  @override
  String get imprintLegalNotesTitle => 'Legal Information';

  @override
  String get imprintLiabilityLabel => 'Liability';

  @override
  String get imprintLiabilityContent => 'For more information, please visit the \"Liability\" page.';

  @override
  String get imprintCopyrightLabel => 'Copyright';

  @override
  String get imprintCopyrightContent => 'For more information, please visit the \"Copyright\" page.';

  @override
  String get premiumSubscription => 'Premium & Subscription';

  @override
  String get premiumMembershipTitle => 'Premium and trial';

  @override
  String get premiumTitle => 'Service features';

  @override
  String get premiumContent => 'FilaLog helps you manage filaments and spools, analyse inventory, calculate print costs and document print jobs. With a registered FilaLog account, you can synchronise inventory data across the supported platforms. Premium entitles you to continue regular use of FilaLog within the agreed service features.';

  @override
  String get premiumSevenDayTrialTitle => 'Free seven-day trial';

  @override
  String get premiumSevenDayTrialContent => 'Eligible new users can try FilaLog free of charge for seven days, including in guest mode without registering. A trial used previously may be taken into account upon registration. The FilaLog trial is not a paid subscription and does not automatically convert into one.';

  @override
  String get premiumAfterTrialTitle => 'Use after the trial';

  @override
  String get premiumAfterTrialContent => 'Once your free trial has ended, a valid Premium or other access entitlement is required for continued regular use. A paid subscription starts only through a separate confirmed purchase.';

  @override
  String get premiumBillingTitle => 'Plans and billing';

  @override
  String get premiumWebPlanTitle => 'Web version through Paddle';

  @override
  String get premiumWebPlanContent => 'Indicative price in Germany: €19.99 per year, equivalent to about €1.67 per month. The annual amount is billed annually; the monthly equivalent is not a separate monthly web plan.';

  @override
  String get premiumAndroidPlanTitle => 'Android through Google Play';

  @override
  String get premiumAndroidPlanContent => 'Indicative prices in Germany: €2.49 per month or €19.99 per year (equivalent to about €1.67 per month with annual billing). Actual plans and prices may differ by country, currency or offer.';

  @override
  String get premiumTotalPriceTitle => 'Total price and payment methods';

  @override
  String get premiumTotalPriceContent => 'Before purchasing, check the actual displayed total including applicable taxes, the billing period, the available payment methods and the seller’s purchase terms. With a recurring plan, the agreed charges apply to each billing period while the subscription continues.';

  @override
  String get premiumPurchaseTitle => 'Purchase and activation';

  @override
  String get premiumPaymentProcessingTitle => 'Seller and purchasing channel';

  @override
  String get premiumPaymentProcessingContent => 'For web purchases, Paddle sells access as a reseller (merchant of record). Android purchases through Google Play billing are governed by the Google Play terms. In the European Economic Area, Google Commerce Limited is the contracting party for such purchases. FilaLog remains the app provider. See your purchase documents for the applicable seller and purchase details.';

  @override
  String get premiumActivationTitle => 'Linking to your FilaLog account';

  @override
  String get premiumActivationContent => 'Before purchasing, sign in with the FilaLog account to which Premium should be linked. Access is activated after verification of the purchase and subscription data. The entitlement linked to the account is taken into account when accessing FilaLog on supported platforms. If access is not activated, contact support with the order ID or purchase receipt. Do not send full payment details.';

  @override
  String get premiumRestorationTitle => 'Existing purchases and receipts';

  @override
  String get premiumRestorationContent => 'If you already have a valid Google Play subscription, you can use the Restore purchases feature in the Android app. Use the relevant Google Play account and the associated FilaLog account. Web subscriptions are verified based on their link to the FilaLog account. Keep the seller’s purchase confirmation and do not buy again simply because activation is delayed. Contact support if there is an account-linking issue or your account has been deleted.';

  @override
  String get premiumMembershipTermsTitle => 'Duration and renewal';

  @override
  String get premiumDurationTitle => 'Billing period and automatic renewal';

  @override
  String get premiumDurationContent => 'Depending on the plan, Premium is billed monthly or annually. A subscription may renew automatically for a charge unless it has been terminated. Actual duration, renewal timing and conditions are governed by the purchase contract and applicable law. Mandatory statutory rights, including any applicable right to terminate with shorter notice after an initial term, remain unaffected.';

  @override
  String get premiumPaymentStatusTitle => 'Payment issues and expiry';

  @override
  String get premiumPaymentStatusContent => 'If a payment fails, a subscription expires or the contract is effectively terminated, the access entitlement may change according to the actual subscription status. If payment issues occur, check the seller’s information. A remaining valid entitlement is to be taken into account. Notifications about changes to prices or terms are governed by applicable statutory and contractual requirements.';

  @override
  String get premiumCancellationSectionTitle => 'Cancellation and subscription management';

  @override
  String get premiumCancellationTitle => 'Ending your subscription';

  @override
  String get premiumCancellationContent => 'Manage web subscriptions through Paddle and Android subscriptions through Google Play subscription management. An ordinary cancellation through the seller generally prevents further automatic renewals. When a cancellation takes effect at the end of the paid period, access continues until that point as long as the entitlement remains valid. Earlier termination dates available under applicable law remain unaffected.';

  @override
  String get premiumGoogleEarlyCancellationTitle => 'Special Google Play cancellation option';

  @override
  String get premiumGoogleEarlyCancellationContent => 'Google Play offers eligible users in Germany an immediate cancellation option with a partial refund after the original subscription term for subscriptions purchased on or after 1 March 2022 with billing periods longer than one month. Check this option in Google Play subscription management and its refund information. Immediate termination ends the entitlement associated with that subscription. Statutory rights remain unaffected.';

  @override
  String get premiumPaddleEarlyCancellationTitle => 'Earlier termination through Paddle';

  @override
  String get premiumPaddleEarlyCancellationContent => 'If you purchased a subscription through Paddle and wish to assert a right to earlier termination or a possible partial refund, you can contact Paddle buyer support. FilaLog support can also help with identifying your subscription. Statutory termination and refund rights remain unaffected.';

  @override
  String get premiumDeletionTitle => 'Account deletion and uninstalling';

  @override
  String get premiumDeletionContent => 'Deleting your FilaLog account or uninstalling the app does not automatically cancel an existing subscription. Prevent further paid renewals by cancelling separately with the seller. This does not restrict your right to delete your FilaLog account.';

  @override
  String get premiumRightsTitle => 'Consumer rights and help';

  @override
  String get premiumRefundTitle => 'Withdrawal and refunds';

  @override
  String get premiumRefundContent => 'Withdrawal, cancellation and refunds are different processes. Cancellation does not automatically result in a refund in every case. Statutory rights and the seller’s additional refund procedures apply. Further information is available in the withdrawal notice and refund information. Your statutory rights remain unaffected.';

  @override
  String get premiumUpdatesTitle => 'Digital services and updates';

  @override
  String get premiumUpdatesContent => 'Statutory consumer rights for digital products remain in place, including rights relating to defects, failure to supply and required updates including security updates. Changes to a continuously supplied digital service are governed by statutory requirements and applicable contractual terms.';

  @override
  String get premiumSupportTitle => 'Subscription support';

  @override
  String get premiumSupportContent => 'Contact the seller for questions about payments, invoices, cancellation and refunds. Paddle buyer support: help@paddle.com or paddle.net. Google Play Help: support.google.com/googleplay. For questions about FilaLog, activation and account linking, contact support@filalog.de.';

  @override
  String get withdrawal => 'Right of Withdrawal';

  @override
  String get withdrawalExerciseTitle => 'Exercising your right of withdrawal';

  @override
  String get withdrawalDeclarationTitle => 'Clear declaration';

  @override
  String get withdrawalDeclarationContent => 'If you have a statutory right of withdrawal, you can withdraw from the contract without giving a reason. Clearly communicate your decision to the party responsible for the contract, for example by email or letter. You may also use the electronic withdrawal function where available for your contract. A refund request or ordinary subscription cancellation is not automatically a withdrawal.';

  @override
  String get withdrawalElectronicTitle => 'Electronic withdrawal';

  @override
  String get withdrawalElectronicContent => 'For electronic withdrawal, provide or confirm your name, the contract concerned and the electronic contact details for receiving confirmation. Your declaration is transmitted only when you submit it using the confirmation function. When using the statutory electronic withdrawal function, you receive prompt confirmation of receipt on a durable medium, including the contents of the declaration and the date and time of receipt. Merely opening a link does not declare withdrawal.';

  @override
  String get withdrawalChannelsTitle => 'Contracting parties and withdrawal channels';

  @override
  String get withdrawalPaddleTitle => 'Web subscription through Paddle';

  @override
  String get withdrawalPaddleContent => 'Paddle acts as the reseller (merchant of record). Under Paddle’s buyer terms, for purchases from Germany the contracting party is Paddle.com Market Limited, 30 Old Bailey, London, EC4M 7AU, United Kingdom. For eligible EU transactions, Paddle describes a withdrawal function in its customer portal during the withdrawal period. Open the portal using the link in your purchase receipt or paddle.net and select the withdrawal option if shown. You may also clearly declare withdrawal to the seller, for example via help@paddle.com. For other countries, check the seller identified in your receipt.';

  @override
  String get withdrawalGoogleTitle => 'Android subscription through Google Play';

  @override
  String get withdrawalGoogleContent => 'For purchases through Google Play billing in the European Economic Area, the contracting party is Google Commerce Limited, Gordon House, Barrow Street, Dublin 4, Ireland. Google Play provides information on withdrawal from digital services and refund procedures. Use the Google account used for the purchase and the order ID. Clearly declare withdrawal to the seller using its withdrawal channels or another unambiguous declaration. Google Play provides a withdrawal form for digital services. Use the linked form or Google Play Help if the form is not accessible. Opening a link does not submit a withdrawal. The seller applicable to your purchase is identified in your purchase documents.';

  @override
  String get withdrawalFilaLogTitle => 'Contracts directly with FilaLog';

  @override
  String get withdrawalFilaLogContent => 'FilaLog is provided by Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Germany. Where you have a contract directly with FilaLog and a right to withdraw from it, you can send your withdrawal to that postal address or support@filalog.de. To withdraw from a purchase contract concluded through Paddle or Google Play, contact the respective seller. FilaLog can help identify your purchase.';

  @override
  String get withdrawalAccessAction => 'Withdraw from contract';

  @override
  String get withdrawalAccessDescription => 'Choose the provider with whom you concluded the contract. You do not need to sign in to FilaLog to access these options. The respective provider may require you to sign in or identify the purchase. Opening a link does not submit a withdrawal.';

  @override
  String get withdrawalGoogleFormLink => 'Google Play – open withdrawal form';

  @override
  String get withdrawalOwnContactHint => 'For contracts concluded directly with FilaLog, you can send a clear withdrawal declaration by email or letter. The email link is not an electronic confirmation form.';

  @override
  String get withdrawalRightTitle => 'Right of withdrawal and time limit';

  @override
  String get withdrawalPeriodTitle => 'Withdrawal period';

  @override
  String get withdrawalPeriodContent => 'For distance contracts for services or digital content not supplied on a tangible medium, the standard statutory withdrawal period for consumers is 14 days from conclusion of the contract. It does not start before the legally required withdrawal information has been provided. If proper notice was not given, the period may be extended in accordance with the law.';

  @override
  String get withdrawalDeadlineTitle => 'Meeting the deadline';

  @override
  String get withdrawalDeadlineContent => 'To meet the withdrawal deadline, it is sufficient to send your clear withdrawal declaration to the responsible contracting party before the period expires. When using the statutory electronic withdrawal function, submission via the confirmation function before the deadline is sufficient. Keep the declaration and confirmation of receipt.';

  @override
  String get withdrawalTrialTitle => 'Free seven-day trial';

  @override
  String get withdrawalTrialContent => 'The free FilaLog trial does not create a paid subscription and does not automatically convert into one. A paid purchase contract starts only through a separate confirmed purchase. Any statutory withdrawal rights relating to a contract without payment remain unaffected.';

  @override
  String get withdrawalPremiumTitle => 'Digital services and commencement of performance';

  @override
  String get withdrawalDigitalServiceTitle => 'Type of service';

  @override
  String get withdrawalDigitalServiceContent => 'FilaLog provides digital features for managing and analysing filaments and print jobs; a registered account allows cloud synchronisation. Withdrawal rules differ for digital services and digital content. Legal classification depends on the subject matter of the actual contract, not simply on the description of an app or subscription.';

  @override
  String get withdrawalEarlyExpiryTitle => 'Digital services';

  @override
  String get withdrawalEarlyExpiryContent => 'For a paid service, the statutory right of withdrawal expires early due to performance only if the service has been fully performed and the applicable statutory conditions have been met, including the necessary express consent to early commencement and acknowledgement that withdrawal rights will expire on full performance. Merely activating an ongoing service does not in itself extinguish withdrawal rights.';

  @override
  String get withdrawalDigitalContentTitle => 'Digital content without a tangible medium';

  @override
  String get withdrawalDigitalContentContent => 'For paid digital content not supplied on a tangible medium, the right of withdrawal may expire when performance begins if the applicable statutory conditions are met. These include the required express consent to early commencement, acknowledgement of the resulting loss of withdrawal rights and the legally required contract confirmation. No blanket waiver is assumed here.';

  @override
  String get withdrawalConsequencesTitle => 'Effects of a valid withdrawal';

  @override
  String get withdrawalRepaymentTitle => 'Repayment';

  @override
  String get withdrawalRepaymentContent => 'Following a valid withdrawal, payments received must generally be repaid under the statutory rules no later than 14 days after receipt of the withdrawal declaration. The original payment method must generally be used unless another method was expressly agreed and entails no cost to you. The actual contract and statutory provisions apply.';

  @override
  String get withdrawalCompensationTitle => 'Compensation for services';

  @override
  String get withdrawalCompensationContent => 'If you expressly requested that a paid service begin before the end of the withdrawal period, a reasonable amount for the service already provided may be due upon withdrawal if the statutory conditions are met, including the required prior information. More favourable terms and mandatory consumer rights remain unaffected.';

  @override
  String get withdrawalAccessTitle => 'Premium access and account';

  @override
  String get withdrawalAccessContent => 'A valid withdrawal from a Premium contract may terminate the associated access entitlement. Other valid entitlements remain unaffected. Withdrawal is not the same as deleting your FilaLog account. Statutory rights relating to your data and supplied content remain in place.';

  @override
  String get withdrawalModelSectionTitle => 'Model withdrawal form';

  @override
  String get withdrawalModelTitle => 'Optional template';

  @override
  String get withdrawalModelContent => 'To: [Name and postal or email address of the responsible contracting party]\nI hereby give notice that I withdraw from my contract for the following service or digital supply: [Identify the contract]\nOrdered on / contract concluded on: [Date]\nName of consumer: [Name]\nAddress of consumer: [Address]\nSignature (only if notified on paper):\nDate:\n\nYou may use this template, but you are not required to do so. Send the completed declaration to the responsible contracting party.';

  @override
  String get withdrawalInformationTitle => 'Further information';

  @override
  String get withdrawalPurchaseInfoTitle => 'Purchase documents and support';

  @override
  String get withdrawalPurchaseInfoContent => 'Check the contract documents and withdrawal information applicable to your purchase. If you have difficulty using a withdrawal channel or identifying a purchase, you can also contact support@filalog.de. Have the order or transaction ID available. Do not send passwords or full payment details. These instructions do not restrict your statutory rights.';

  @override
  String get withdrawalPaddleLink => 'Open Paddle customer portal';

  @override
  String get withdrawalGoogleLink => 'Google Play – withdrawal information';

  @override
  String get withdrawalEmailLink => 'Open email to FilaLog';

  @override
  String get withdrawalLinkError => 'The link could not be opened. Please use the specified contact address or your purchase documents.';

  @override
  String get withdrawalReasonTitle => 'No Reason Required';

  @override
  String get withdrawalReasonContent => 'The right of withdrawal may be exercised within the statutory withdrawal period without stating any reason.';

  @override
  String get refundPolicy => 'Refund Policy';

  @override
  String get refundGeneralTitle => 'Refunds and entitlements';

  @override
  String get refundScopeTitle => 'Statutory and discretionary refunds';

  @override
  String get refundScopeContent => 'Refunds for FilaLog Premium depend on applicable law, the agreements in effect when you purchased and the seller’s additional refund procedures. Statutory entitlements are distinct from discretionary refunds. This policy does not limit mandatory consumer rights or more favourable terms already validly agreed.';

  @override
  String get refundTrialTitle => 'Free seven-day trial';

  @override
  String get refundTrialContent => 'The free FilaLog trial does not trigger a payment or automatically convert into a paid subscription. A refund generally presupposes a payment. If you see an unexpected charge, check whether a separate paid purchase has been made.';

  @override
  String get refundWebTitle => 'Web version through Paddle';

  @override
  String get refundWebRequestTitle => 'Requesting a refund';

  @override
  String get refundWebRequestContent => 'For web subscriptions, Paddle acts as the reseller (merchant of record). To request a refund, visit paddle.net or use the support link in your purchase receipt. For questions about FilaLog or linking your purchase, contact support@filalog.de.';

  @override
  String get refundWebDiscretionaryTitle => 'Refund requests within 14 days';

  @override
  String get refundWebDiscretionaryContent => 'You can request a discretionary refund within 14 days of the relevant Paddle transaction. A request within this period alone does not guarantee a refund. Paddle assesses discretionary requests individually and may grant a full or partial refund or decline the request. Terms applicable to your purchase and your statutory entitlements remain unaffected; statutory claims are subject to their own legal time limits.';

  @override
  String get refundAndroidTitle => 'Android through Google Play';

  @override
  String get refundAndroidRequestTitle => 'Requesting a refund through Google Play';

  @override
  String get refundAndroidRequestContent => 'For purchases through the Android app using Google Play billing, you can request a refund through Google Play Help. Use the Google account used for the purchase and the corresponding receipt. Information and request procedures are available at support.google.com/googleplay.';

  @override
  String get refundAndroidTermsTitle => 'Conditions and time limits';

  @override
  String get refundAndroidTermsContent => 'Google Play distinguishes, among other things, between digital content and digital services. Depending on the reason for the refund, purchase timing may be relevant. Whether you have a statutory entitlement to a refund or may receive a discretionary refund depends on the particular purchase, applicable law and provider terms. This policy neither promises refunds in all cases nor excludes withdrawal rights in general.';

  @override
  String get refundCancellationTitle => 'Cancellation and partial refunds';

  @override
  String get refundOrdinaryCancellationTitle => 'Ordinary subscription cancellation';

  @override
  String get refundOrdinaryCancellationContent => 'Cancellation at the end of the paid period generally prevents further automatic renewals. It does not by itself result in a refund of amounts already paid. Statutory rights to earlier termination or a partial refund remain unaffected. Deleting your FilaLog account or uninstalling the app does not automatically cancel an existing subscription or trigger a refund.';

  @override
  String get refundGooglePartialTitle => 'Special partial refund option through Google Play';

  @override
  String get refundGooglePartialContent => 'Eligible users in Germany may request immediate cancellation and a partial refund through Google Play if the subscription was purchased on or after 1 March 2022, the billing period is longer than one month, and the original subscription term has ended. Check this option in your Google Play subscription management. The associated entitlement ends upon immediate termination. Statutory withdrawal rights remain unaffected.';

  @override
  String get refundPaddlePartialTitle => 'Earlier termination through Paddle';

  @override
  String get refundPaddlePartialContent => 'If you wish to assert a right to earlier termination or a partial refund for a web subscription, contact Paddle buyer support. FilaLog support can assist with purchase-linking issues. A refund required by law does not depend on a discretionary decision.';

  @override
  String get refundRightsTitle => 'Statutory consumer rights';

  @override
  String get refundWithdrawalTitle => 'Withdrawal';

  @override
  String get refundWithdrawalContent => 'Consumers generally have a statutory right of withdrawal for distance contracts. For relevant contracts, the standard withdrawal period is 14 days. The start of the period, possible exceptions, conditions for early commencement of performance and refund consequences depend on applicable law. See the separate withdrawal notice and seller information for details. Requesting a discretionary refund is not a substitute for exercising your right of withdrawal.';

  @override
  String get refundDefectsTitle => 'Failure to supply and defects';

  @override
  String get refundDefectsContent => 'If FilaLog is not supplied in conformity with the contract or has defects, consumers may have rights under applicable law. Depending on the conditions, these may include supply or bringing the product into conformity, a price reduction, termination and other statutory remedies. An effective price reduction or termination may give rise to repayment obligations. These rights are not limited to the discretionary 14-day request period.';

  @override
  String get refundProcessingTitle => 'Processing and effects';

  @override
  String get refundPaymentTitle => 'Refund amount and payment';

  @override
  String get refundPaymentContent => 'A full or partial refund may be due, depending on the legal basis and the seller’s decision for discretionary requests. Payment is handled through the relevant seller. Statutory refunds are subject to legal time limits and payment-method requirements. For discretionary refunds and their processing status, consult the seller; the time until a credit appears may also depend on the payment method.';

  @override
  String get refundEntitlementTitle => 'Effect on Premium access';

  @override
  String get refundEntitlementContent => 'A refund may be associated with termination or a change to the relevant subscription. FilaLog takes the actual subscription status into account when checking access; any other entitlement that remains valid is unaffected. After a refund, check whether your subscription has ended as intended if you do not want further renewals.';

  @override
  String get refundSupportTitle => 'Questions and support';

  @override
  String get refundContactTitle => 'Help with a purchase or refund';

  @override
  String get refundContactContent => 'Paddle: paddle.net or help@paddle.com. Google Play: support.google.com/googleplay. FilaLog: support@filalog.de for technical issues, missing activation or questions about the service. To assert statutory entitlements, contact the contracting party responsible for the claim. These instructions do not restrict your statutory rights.';

  @override
  String get refundReceiptTitle => 'Information to identify a purchase';

  @override
  String get refundReceiptContent => 'Keep the order or transaction ID and, if needed, the purchase date available for enquiries. Describe the issue so that the relevant purchase or error can be identified. Do not send passwords, full card details or other full payment details. Retain purchase receipts and refund confirmations.';

  @override
  String get consumerInformation => 'Consumer Information';

  @override
  String get consumerProviderTitle => 'Provider and contracting parties';

  @override
  String get consumerResponsibleTitle => 'Provider of the FilaLog application';

  @override
  String get consumerContactTitle => 'Contact for questions and complaints';

  @override
  String get consumerContactContent => 'For questions about the app, technical problems or complaints, you can contact FilaLog support. The provider’s address appears above and in the legal notice. For purchase-related issues, you can also contact the relevant seller.';

  @override
  String get consumerPaddleTitle => 'Purchase through Paddle (web)';

  @override
  String get consumerPaddleContent => 'For web subscriptions, Paddle sells access as a reseller (merchant of record); FilaLog is supplied by the app provider. Under Paddle’s buyer terms, purchases from Germany are made with Paddle.com Market Limited, 30 Old Bailey, London, EC4M 7AU, United Kingdom. Purchases from other countries may involve another Paddle entity. See the buyer terms and your purchase documents for the details applicable to your purchase. Purchase and payment support: help@paddle.com or paddle.net.';

  @override
  String get consumerGooglePlayTitle => 'Purchase through Google Play (Android)';

  @override
  String get consumerGooglePlayContent => 'Purchases made through Google Play’s billing system are governed by the Google Play terms. In the European Economic Area, Google Commerce Limited, Gordon House, Barrow Street, Dublin 4, Ireland is the contracting party for digital products purchased through this billing system. FilaLog remains the app provider. See the purchase screen and receipt for the details applicable to your purchase. Purchase support: support.google.com/googleplay.';

  @override
  String get consumerProductTitle => 'Service features and trial';

  @override
  String get consumerFeaturesTitle => 'Digital service';

  @override
  String get consumerFeaturesContent => 'FilaLog is an app for managing filaments and individual spools, analysing stock and consumption, calculating print costs and documenting print jobs. Registered users can synchronise their inventory data with the cloud. The service does not include delivery of filament, printers or other physical products.';

  @override
  String get consumerTrialTitle => 'Free seven-day trial';

  @override
  String get consumerTrialContent => 'Eligible new users can try FilaLog free of charge for seven days, including in guest mode. A trial already used may be taken into account upon registration. The FilaLog trial does not start a paid subscription. Once the trial ends, Premium is required for continued regular use unless a valid entitlement already exists. Only a separate paid purchase triggers a charge.';

  @override
  String get consumerCompatibilityTitle => 'Technical requirements';

  @override
  String get consumerEnvironmentTitle => 'Devices, browsers and connection';

  @override
  String get consumerEnvironmentContent => 'FilaLog is available as a web application and Android app. Android requires a device shown as compatible with the app in Google Play. The web version requires a suitable up-to-date browser with JavaScript and working web storage. An internet connection is required in particular for sign-in, cloud synchronisation, subscription purchases and online entitlement checks. A standalone iOS app is not currently offered.';

  @override
  String get consumerAccessTitle => 'Access and data formats';

  @override
  String get consumerAccessContent => 'The trial can be used without a registered account. Premium requires a signed-in FilaLog account to which the purchase can be linked. Purchases via Google Play also require access to Google Play billing. Use depends on a valid trial or Premium entitlement. Filaments and print jobs can be backed up in JSON format and imported into FilaLog using the backup feature. FilaLog does not control printers or require a connection to a particular printer model.';

  @override
  String get consumerPricingTitle => 'Prices and billing';

  @override
  String get consumerPremiumTitle => 'Premium plans';

  @override
  String get consumerPremiumContent => 'Indicative prices in Germany: web annual subscription via Paddle: €19.99 per year (equivalent to about €1.67 per month). Android via Google Play: €2.49 per month or €19.99 per year (equivalent to about €1.67 per month). With an annual subscription the annual amount is billed, not the monthly equivalent. The prices shown in the checkout may differ by country, currency or offer. Before completing the purchase, check the displayed total including applicable taxes and the billing period.';

  @override
  String get consumerPaymentTitle => 'Payment and activation';

  @override
  String get consumerPaymentContent => 'The available payment methods and purchase details are shown in the relevant Paddle or Google Play checkout. FilaLog links the subscription to your signed-in account. Premium access is activated after successful verification of the purchase and subscription data. If activation does not take place, please contact support.';

  @override
  String get consumerContractTitle => 'Ordering and contract documents';

  @override
  String get consumerContractConclusionTitle => 'Ordering process';

  @override
  String get consumerContractConclusionContent => 'Sign in to FilaLog, choose a Premium plan available on your platform and open the checkout. Check the plan, price, payment method and terms there. A paid order is placed only upon final confirmation in the checkout. Formation of the contract is governed by the relevant seller’s terms and statutory requirements. Opening the checkout alone does not start a paid subscription.';

  @override
  String get consumerCorrectionTitle => 'Order details and contract language';

  @override
  String get consumerCorrectionContent => 'Check your selection and details before final confirmation. As long as you have not submitted a binding order, you can abandon the checkout, correct your details if necessary and restart the purchase. The FilaLog interface and these notices are available in German and English. The contract languages available in the checkout depend on the relevant seller.';

  @override
  String get consumerConfirmationTitle => 'Purchase confirmation and contract documents';

  @override
  String get consumerConfirmationContent => 'Purchase confirmations and receipts are provided by the relevant seller. Paddle provides confirmation in particular by email; for Google Play, receipts can also be found in your Google account’s order history. Keep the purchase confirmation and the terms applicable when you purchased. FilaLog does not provide its own complete purchase contract history. Your statutory rights to contract confirmation and access to contract documents remain unaffected.';

  @override
  String get consumerSubscriptionTitle => 'Contract duration and termination';

  @override
  String get consumerRenewalTitle => 'Duration and renewal';

  @override
  String get consumerRenewalContent => 'Premium is offered as a subscription with monthly or annual billing, depending on the purchase channel. A subscription that has not been cancelled may renew automatically for a charge. Check the terms and cancellation conditions shown in the checkout. Mandatory statutory cancellation rights, including any applicable shorter notice periods, remain unaffected.';

  @override
  String get consumerCancellationTitle => 'Cancellation and account deletion';

  @override
  String get consumerCancellationContent => 'Subscriptions are managed with the relevant seller: web purchases through the Paddle customer portal and Android purchases through Google Play subscription management. Deleting your FilaLog account does not automatically end an existing subscription. Cancel it separately if you want to prevent further renewals. Statutory cancellation rights and your right to account deletion remain unaffected.';

  @override
  String get consumerSupportTitle => 'Consumer rights and support';

  @override
  String get consumerWithdrawalTitle => 'Withdrawal and refunds';

  @override
  String get consumerWithdrawalContent => 'Consumers generally have a statutory withdrawal right for distance contracts. The conditions, time limit, exercise and possible consequences of beginning performance early are governed by applicable law. Withdrawal, cancellation and refunds are different processes. Further information is available in the withdrawal notice, refund information and the seller’s purchase documents. Statutory rights are not limited by the seller’s voluntary refund terms.';

  @override
  String get consumerDefectsTitle => 'Statutory rights for defects and updates';

  @override
  String get consumerDefectsContent => 'Where the statutory conditions are met, digital products are subject to rights to supply in conformity with the contract, required updates including security updates, and remedies for defects. Depending on the circumstances, remedies may include bringing the product into conformity, a price reduction, termination of the contract or damages. This consumer information does not limit those rights.';

  @override
  String get consumerHelpTitle => 'Help with a problem';

  @override
  String get consumerHelpContent => 'For app questions or technical issues, contact FilaLog support. For concerns about a payment or conclusion of a purchase contract, also contact the relevant seller. You can address a complaint to the party responsible for your claim. Contact details are shown above. Information about out-of-court dispute resolution for the FilaLog provider is available in the legal notice.';

  @override
  String get liability => 'Liability';

  @override
  String get liabilityTitle => 'Liability';

  @override
  String get liabilityContentTitle => 'Filament and inventory data';

  @override
  String get liabilityCatalogTitle => 'Catalogue and material information';

  @override
  String get liabilityCatalogContent => 'The filament catalogue includes manufacturer and product information, material densities and printing temperatures. These values may vary or change depending on the product, material composition, batch and data source. When selecting and using filament, check the manufacturer’s current product-specific information. Catalogue values do not replace checks on the actual material.';

  @override
  String get liabilityStockTitle => 'Remaining weight and consumption';

  @override
  String get liabilityStockContent => 'FilaLog manages filaments, individual spools and print jobs using the stored information. Calculated remaining weights and consumption may differ from the actual material available, for example due to weighing differences, failed prints, waste or unrecorded consumption. Where necessary, check the actual stock by weighing it and taking the empty spool weight into account.';

  @override
  String get liabilityCalculationTitle => 'Print costs and calculations';

  @override
  String get liabilityCostEstimateTitle => 'Calculation inputs';

  @override
  String get liabilityCostEstimateContent => 'The print cost calculator uses your inputs and the selected calculation parameters, such as material quantity, density, spool price, print duration, power consumption, electricity price and optional additional costs. The results are intended for planning and depend on these values. Actual material and energy consumption and other costs may differ.';

  @override
  String get liabilityPricingTitle => 'Selling price and profit';

  @override
  String get liabilityPricingContent => 'Calculated selling prices, fees, VAT amounts and profits are planning aids based on the entered values. They are not a promise of actual profit or a substitute for tax or business advice. Before making business decisions, check the actual costs, fees and tax requirements that apply to you.';

  @override
  String get liabilityUsageTitle => '3D printing and safety';

  @override
  String get liabilityGeneralInformationTitle => 'Intended use of FilaLog';

  @override
  String get liabilityGeneralInformationContent => 'FilaLog helps you manage filament and inventory, calculate print costs and document print jobs. The app does not control your 3D printer or verify whether a printing process, material or finished part is safe or suitable for a particular use.';

  @override
  String get liabilityPrintSafetyTitle => 'Manufacturer instructions and printing conditions';

  @override
  String get liabilityPrintSafetyContent => 'When 3D printing, follow the printer and material manufacturers’ operating and safety instructions, especially regarding temperatures, ventilation and safe operation. Suitable settings depend on the specific printer, material and intended use. FilaLog does not replace safety checks, material testing or professional assessment of safety-critical parts.';

  @override
  String get liabilityDataTitle => 'Availability and data backups';

  @override
  String get liabilityAvailabilityTitle => 'Local data and synchronisation';

  @override
  String get liabilityAvailabilityContent => 'Depending on how you use FilaLog, data is stored locally and synchronised with cloud services for registered accounts. Synchronisation may be delayed or interrupted, for example by a lost internet connection, technical issues or maintenance. If a disruption occurs, check whether your changes were saved and synchronised after the connection was restored. Statutory and contractual obligations to provide the service remain unaffected.';

  @override
  String get liabilityBackupTitle => 'Your own backups';

  @override
  String get liabilityBackupContent => 'Regular use of the backup export function is recommended, especially before changing devices, reinstalling the app or making major changes to your records. Keep backup files in a secure location and check them when necessary. This recommendation does not limit the provider’s obligations or your statutory rights in the event of data loss.';

  @override
  String get liabilityExternalContentTitle => 'External content';

  @override
  String get liabilityExternalLinksTitle => 'Links and external services';

  @override
  String get liabilityExternalLinksContent => 'FilaLog may link to manufacturers’ websites and other providers. Those operators provide their own content and may change it. A link does not automatically mean that FilaLog endorses all statements made there. The provider’s statutory responsibility for its own services and its handling of external content and services remains in place.';

  @override
  String get liabilityLegalTitle => 'Liability and statutory rights';

  @override
  String get liabilityScopeTitle => 'Statutory liability';

  @override
  String get liabilityScopeContent => 'Liability is governed by applicable law. These notices do not exclude liability or limit claims for damages. In particular, claims relating to intentional misconduct, gross negligence, death, bodily injury or harm to health, and claims under other mandatory liability provisions remain unaffected.';

  @override
  String get liabilityConsumerRightsTitle => 'Consumer rights for digital products';

  @override
  String get liabilityConsumerRightsContent => 'Your statutory consumer rights remain unaffected. Where the rules on digital products apply, this includes rights relating to failure to supply, defects and required updates. If the statutory conditions are met, remedies may include bringing the product into conformity, a price reduction, termination of the contract or damages.';

  @override
  String get copyright => 'Copyright';

  @override
  String get copyrightRightsTitle => 'Copyright';

  @override
  String get copyrightAppTitle => 'App';

  @override
  String get copyrightAppContent => 'The components of FilaLog developed by me, particularly my own source code, are protected under sections 69a et seq. of the German Copyright Act (UrhG). Third-party rights remain unaffected.';

  @override
  String get copyrightUsageTitle => 'Use';

  @override
  String get copyrightUsageContent => 'Use of the app is governed by the terms of service and applicable law. Reproduction, modification and distribution of protected components require permission unless permitted by law or a licence. In particular, statutory rights under sections 69d and 69e UrhG remain unaffected.';

  @override
  String get copyrightGraphicsContentTitle => 'Graphics & Content';

  @override
  String get copyrightOwnContentTitle => 'Original Content';

  @override
  String get copyrightOwnContentContent => 'Original texts, graphics, logos and design elements are protected where the statutory requirements, particularly under section 2 UrhG, are met.';

  @override
  String get copyrightThirdPartyTitle => 'Third-Party Content';

  @override
  String get copyrightThirdPartyContent => 'Rights to third-party content remain with the respective rights holders. Its use is subject to applicable licence terms or statutory permissions. See Image Credits for further information.';

  @override
  String get copyrightCatalogTitle => 'Filament Catalogue and Trademarks';

  @override
  String get copyrightDatabaseTitle => 'Catalogue and Database';

  @override
  String get copyrightDatabaseContent => 'The filament catalogue includes manufacturer, product and material information. Rights in the original compilation may arise under sections 87a et seq. UrhG where the statutory requirements are met. Individual factual information is not thereby automatically protected as original content. Rights and licence terms of external data sources remain unaffected.';

  @override
  String get copyrightTrademarksTitle => 'Manufacturer and Product Names';

  @override
  String get copyrightTrademarksContent => 'Manufacturer and product names are used to identify and classify filaments. Rights to third-party trademarks remain with their respective owners. Their use is governed in particular by sections 14 and 23 of the German Trade Mark Act (MarkenG). Mention alone does not imply a partnership or endorsement by the manufacturer.';

  @override
  String get copyrightUserDataTitle => 'User Content';

  @override
  String get copyrightUserDataContent => 'FilaLog claims no exclusive copyright in content you enter yourself, such as your own filament information and print jobs. Existing rights remain with their respective holders. Processing of your data is governed by the terms of service and privacy policy.';

  @override
  String get copyrightLicenseNoticeTitle => 'License Notice';

  @override
  String get copyrightOpenSourceTitle => 'Open Source';

  @override
  String get copyrightOpenSourceContent => 'Open-source components are subject to their respective licence terms, which remain unaffected by the above notices. This page does not restrict statutory or licensed rights of use.';

  @override
  String get imageCredits => 'Image Credits';

  @override
  String get imageCreditsGraphicsTitle => 'Graphics Used';

  @override
  String get imageCreditsOwnGraphicsTitle => 'Original Graphics';

  @override
  String get imageCreditsOwnGraphicsContent => 'The FilaLog logo was created with the assistance of artificial intelligence. The filament and spool graphics were created for FilaLog or designed with AI assistance, and some were further edited independently. Rights exist where the applicable legal requirements are met.';

  @override
  String get imageCreditsAppIconsTitle => 'App Icons';

  @override
  String get imageCreditsAppIconsContent => 'The user interface uses, in particular, the Material Icons provided with Flutter. The respective licence terms apply to the icons and software libraries used.';

  @override
  String get imageCreditsColorsDesignTitle => 'Colors & Design';

  @override
  String get imageCreditsInterfaceTitle => 'User Interface';

  @override
  String get imageCreditsInterfaceContent => 'The design of FilaLog was independently developed.';

  @override
  String get imageCreditsBrandsTitle => 'Brands';

  @override
  String get imageCreditsBrandsContent => 'Manufacturer and product names are used to identify and classify filaments. Trademark rights remain with their respective holders. Their mention does not imply a partnership or manufacturer endorsement.';

  @override
  String get imageCreditsNoticeTitle => 'Notice';

  @override
  String get imageCreditsUpdateTitle => 'Updates';

  @override
  String get imageCreditsUpdateContent => 'Information about images, data sources and licences is updated when the service changes.';

  @override
  String get imageCreditsFlagsTitle => 'Language selection flags';

  @override
  String get imageCreditsFlagsContent => 'The German and British flags identify the language options. The PNG graphics are sourced from Flagpedia (Flagcdn), which identifies them as public domain and permits commercial use.';

  @override
  String get imageCreditsFlagsSource => 'Flagpedia – source and terms of use';

  @override
  String get imageCreditsGoogleTitle => 'Google sign-in';

  @override
  String get imageCreditsGoogleContent => 'The Google symbol identifies sign-in using a Google Account. The rights to the trademark and logo remain with their respective holder. Use is subject to Google’s branding guidelines.';

  @override
  String get imageCreditsCatalogTitle => 'Filament catalogue and data sources';

  @override
  String get imageCreditsCatalogContent => 'The filament catalogue was compiled largely independently and supplemented with data from the open filament database SpoolmanDB. This source is provided under the MIT License. Its original licence and copyright notice are retained.';

  @override
  String get imageCreditsMitTitle => 'SpoolmanDB – MIT License (original text)';

  @override
  String get imageCreditsSoftwareTitle => 'Software and open-source licences';

  @override
  String get imageCreditsSoftwareContent => 'FilaLog uses Flutter and other software libraries. The licence notices supplied with the application can be viewed here.';

  @override
  String get imageCreditsGoogleSource => 'Google branding guidelines';

  @override
  String get imageCreditsCatalogSource => 'SpoolmanDB – source project and licence';

  @override
  String get account => 'Account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get signInFailed => 'Sign in failed.';

  @override
  String get signInSubtitle => 'Sign in with an existing account.';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Sign in with your user account.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordSubtitle => 'Enter your email address. We will send you a link to reset your password.';

  @override
  String get sendingResetLink => 'Sending link...';

  @override
  String get sendResetLink => 'Send Link';

  @override
  String get resetLinkSent => 'Link sent';

  @override
  String get resetPasswordSent => 'We have sent you an email to reset your password.';

  @override
  String get resetPasswordFailed => 'Password reset failed.';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get createAccount => 'Create Account';

  @override
  String get createAccountSubtitle => 'Create a new user account.';

  @override
  String get registerAppBarTitle => 'Create Account';

  @override
  String get registerTitle => 'New User Account';

  @override
  String get registerSubtitle => 'Create your personal user account.';

  @override
  String get repeatPassword => 'Repeat Password';

  @override
  String get registerButton => 'Create Account';

  @override
  String get or => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get registrationFailed => 'Registration failed.';

  @override
  String get emailAlreadyInUse => 'This email address is already in use.';

  @override
  String get weakPassword => 'The password is too weak.';

  @override
  String get invalidEmail => 'The email address is invalid.';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutSubtitle => 'Sign out of the current account.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSubtitle => 'Permanently delete your account and stored data.';

  @override
  String get deleteAccountTitle => 'Permanently delete account?';

  @override
  String get deleteAccountWarning => 'Your FilaLog account, filaments, print jobs and associated account data will be permanently deleted. This action cannot be undone.';

  @override
  String get deleteAccountSubscriptionWarning => 'Important: Deleting your account does not automatically cancel an existing subscription. Cancel your subscription separately through Google Play or Paddle to prevent future renewals. You can still delete your account.';

  @override
  String get deleteAccountGooglePlay => 'Manage Google Play subscriptions';

  @override
  String get deleteAccountPaddle => 'Manage Paddle subscription';

  @override
  String get deleteAccountConfirm => 'Permanently delete account';

  @override
  String get deleteAccountInProgress => 'Deleting account…';

  @override
  String get deleteAccountReauthentication => 'For security reasons, you need to sign in again before your account can be deleted.';

  @override
  String get deleteAccountFailed => 'Account deletion could not be completed. Please try again or contact support.';

  @override
  String get deleteAccountCancelled => 'Account deletion cancelled';

  @override
  String get deleteAccountPending => 'Your account deletion is being processed. Please do not try to sign in again.';

  @override
  String get deleteAccountSuccess => 'Your account has been deleted.';

  @override
  String get deleteAccountNoSubscriptionCancellation => 'I understand that I must cancel any existing subscription separately.';

  @override
  String get deleteAccountDataLossAcknowledgement => 'I understand that my account data will be permanently deleted.';

  @override
  String signOutFailed(String error) {
    return 'Sign out failed: $error';
  }

  @override
  String get about => 'About';

  @override
  String get appName => 'FilaLog';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get developer => 'Developer';

  @override
  String get technology => 'Technology';

  @override
  String get website => 'Website';

  @override
  String get thankYou => 'Thank You';

  @override
  String get thankYouMessage => 'Thank you for using FilaLog.';

  @override
  String get openSourceLicenses => 'Open-Source Licenses';

  @override
  String get feedbackMailGreeting => 'Hello,\n\n';

  @override
  String get feedbackMailDescription => 'I have the following feedback or suggestion for improvement:\n\n';

  @override
  String get errorReportMailGreeting => 'Hello,\n\n';

  @override
  String get errorReportMailDescription => 'I found the following error.\n\n';

  @override
  String get appVersionLabel => 'App Version:';

  @override
  String get deviceLabel => 'Device:';

  @override
  String get browserLabel => 'Browser (Web):';

  @override
  String get descriptionLabel => 'Description:';

  @override
  String get stepsToReproduceLabel => 'Steps to Reproduce:';

  @override
  String get supportMailGreeting => 'Hello,\n\n';

  @override
  String get supportMailDescription => 'I need help with the following topic.\n\n';

  @override
  String get thankYouMail => 'Thank you.';

  @override
  String get details => 'Details';

  @override
  String get totalInventory => 'Total Inventory';

  @override
  String get inventoryValue => 'Inventory Value';

  @override
  String get noFilamentsAvailable => 'No filaments available';

  @override
  String get printJobs => 'Print Jobs';

  @override
  String get statisticsPrints => 'Prints';

  @override
  String get statisticsMaterials => 'Materials';

  @override
  String get statisticsConsumption => 'Consumption';

  @override
  String get printed => 'Printed';

  @override
  String get totalPrintCosts => 'Total Print Costs';

  @override
  String get averageCostPerPrint => 'Avg. Cost per Print';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get calculatePrint => 'Calculate print';

  @override
  String get newManufacturer => 'New manufacturer';

  @override
  String get manufacturerName => 'Manufacturer name';

  @override
  String get newMaterial => 'New material';

  @override
  String get materialName => 'Material name';

  @override
  String get newVariant => 'New variant';

  @override
  String get variantName => 'Variant name';

  @override
  String get newColor => 'New color';

  @override
  String get colorName => 'Color name';

  @override
  String get searchManufacturer => 'Search manufacturer...';

  @override
  String get searchMaterial => 'Search material...';

  @override
  String get searchVariant => 'Search variant...';

  @override
  String get searchColor => 'Search color...';

  @override
  String get add => 'Add';

  @override
  String get fillAllRequiredFields => 'Please fill in all required fields.';

  @override
  String get temperatures => 'Temperatures';

  @override
  String get inventoryAndCost => 'Inventory & Cost';

  @override
  String get spoolWeight => 'Spool weight';

  @override
  String get custom => 'Custom...';

  @override
  String get weightInGrams => 'Weight in g';

  @override
  String get printSettings => 'Print Settings';

  @override
  String get printSaved => 'Print saved';

  @override
  String get addPrinter => 'Add printer';

  @override
  String get editPrinter => 'Edit printer';

  @override
  String get printerName => 'Printer name';

  @override
  String get averageWatt => 'Average power';

  @override
  String get enterPrinterNameAndWatt => 'Please enter a printer name and power.';

  @override
  String get managePrinters => 'Manage printers';

  @override
  String get noCustomPrinters => 'No custom printers available.';

  @override
  String get edit => 'Edit';

  @override
  String get deletePrinter => 'Delete printer';

  @override
  String confirmDeletePrinter(String printerName) {
    return 'Are you sure you want to delete printer $printerName?';
  }

  @override
  String get searchPrinter => 'Search printer...';

  @override
  String get calculateCosts => 'Calculate costs';

  @override
  String get project => 'Project';

  @override
  String get projectName => 'Project name';

  @override
  String get date => 'Date';

  @override
  String get selectDate => 'Select date';

  @override
  String get selectFilament => 'Select filament';

  @override
  String get selectPrinter => 'Select printer';

  @override
  String get calculation => 'Calculation';

  @override
  String get watt => 'Watts';

  @override
  String get objectWeight => 'Object weight';

  @override
  String get printTimeMinutes => 'Print time in minutes';

  @override
  String get spoolPrice => 'Spool price';

  @override
  String get electricityCostPerKwh => 'Electricity cost per kWh';

  @override
  String get subtractFromStock => 'Deduct from inventory';

  @override
  String get filamentCost => 'Filament cost';

  @override
  String get electricityCost => 'Electricity cost';

  @override
  String get totalCost => 'Total cost';

  @override
  String get usageByMaterial => 'Usage by material';

  @override
  String get usageByMonth => 'Usage by month';

  @override
  String get costsByMaterial => 'Costs by material';

  @override
  String get costsByMonth => 'Costs by month';

  @override
  String get overallOverview => 'Overall overview';

  @override
  String get printTime => 'Print time';

  @override
  String get costs => 'Costs';

  @override
  String get welcomeTrialTitle => 'Try for 7 days free';

  @override
  String get welcomeTrialDescription => 'Try FilaLog free for 7 days and decide afterwards whether you want to continue with Premium.';

  @override
  String get welcomePerMonth => 'per month';

  @override
  String get welcomePerYear => 'per year';

  @override
  String get welcomeCheaper => 'Better value';

  @override
  String get welcomeTrialFooter => 'After the trial period, you can decide whether you want to continue using FilaLog Premium.';

  @override
  String get averagePerPrint => 'Average per print';

  @override
  String get topMaterial => 'Top material';

  @override
  String get usageByMaterialWithUnit => 'Usage by material (g)';

  @override
  String get usageByMonthWithUnit => 'Usage by month (g)';

  @override
  String get costsByMaterialWithUnit => 'Costs by material (€)';

  @override
  String get costsByMonthWithUnit => 'Costs by month (€)';

  @override
  String get noPrintData => 'No print data available.';

  @override
  String get sortByDateNewest => 'Date (newest → oldest)';

  @override
  String get sortByDateOldest => 'Date (oldest → newest)';

  @override
  String get sortByCost => 'Cost';

  @override
  String get sortByWeight => 'Weight';

  @override
  String get sortByProjectName => 'Project name';

  @override
  String get today => 'Today';

  @override
  String get thisWeek => 'This week';

  @override
  String get thisMonth => 'This month';

  @override
  String get thisYear => 'This year';

  @override
  String get printHistory => 'Print History';

  @override
  String get searchProject => 'Search project...';

  @override
  String get resetFilters => 'Reset filters';

  @override
  String get noPrintsAvailable => 'No print jobs available.';

  @override
  String historyJobs(int count) {
    return '$count job(s)';
  }

  @override
  String get guestMode => 'Guest Mode';

  @override
  String get guestModeDescription => 'Try FilaLog free for 7 days without registration.';

  @override
  String get guestModeDataInfo => 'All data created during this period will be retained and can later be transferred to a user account.';

  @override
  String get startAsGuest => 'Start as Guest';

  @override
  String get login => 'Sign In';

  @override
  String get loginDescription => 'Sign in with your existing user account.';

  @override
  String get loginDataInfo => 'Your data is automatically synchronized and available on Android and in the web version.';

  @override
  String get registerAccount => 'Create Account';

  @override
  String get registerAccountDescription => 'Create a new user account and keep your data permanently secure.';

  @override
  String get registerAccountDataInfo => 'Your existing data from Guest Mode will be automatically transferred and will then be available on all supported devices.';

  @override
  String get accountCreated => 'Account Created';

  @override
  String get accountSuccessfullyCreated => 'Account Successfully Created';

  @override
  String get accountCreatedDescription => 'Your user account has been successfully created.';

  @override
  String get verifyEmailTitle => 'Verify email';

  @override
  String get verifyEmailAlmostDone => 'Almost done';

  @override
  String get verifyEmailInstructions => 'We sent you a verification email.\n\nPlease open the link in the email to activate your account.';

  @override
  String get verifyEmailNotVerified => 'Email has not been verified yet.';

  @override
  String get verifyEmailCheckFailed => 'The email verification could not be checked. Please try again.';

  @override
  String get verifyEmailResent => 'Verification email has been sent again.';

  @override
  String get verifyEmailSendFailed => 'The verification email could not be sent.';

  @override
  String get verifyEmailChecking => 'Checking...';

  @override
  String get verifyEmailCheckAgain => 'Check again';

  @override
  String get verifyEmailSending => 'Sending...';

  @override
  String get verifyEmailResend => 'Resend email';

  @override
  String get accountCreatedEmailVerificationInfo => 'Please confirm your email address now. You can then sign in and start using FilaLog.';

  @override
  String get emailConfirmed => 'Email Confirmed';

  @override
  String get emailRequired => 'Please enter your email address.';

  @override
  String get emailInvalid => 'Please enter a valid email address.';

  @override
  String get passwordRequired => 'Please enter your password.';

  @override
  String get passwordTooShort => 'The password must be at least 8 characters long.';

  @override
  String get confirmPasswordRequired => 'Please repeat your password.';

  @override
  String get passwordsDoNotMatch => 'The passwords do not match.';

  @override
  String get back => 'Back';

  @override
  String get trialExpiredTitle => 'Your trial has ended';

  @override
  String get trialExpiredSubtitle => 'You have tested FilaLog free of charge for 7 days.';

  @override
  String get trialExpiredLoginHint => 'Sign in with your FilaLog account to activate Premium.';

  @override
  String get trialExpiredPremiumHint => 'Choose your Premium subscription now and continue using all features without restrictions.';

  @override
  String get trialExpiredLoginButton => 'Sign in';

  @override
  String get trialExpiredRegisterButton => 'Create account';

  @override
  String get trialExpiredLoginRequiredInfo => 'A Premium subscription can only be clearly assigned to your FilaLog account after you sign in.';

  @override
  String get trialExpiredMonthlyTitle => 'Monthly';

  @override
  String get trialExpiredMonthlyPrice => '€2.49';

  @override
  String get trialExpiredMonthlyPeriod => 'per month';

  @override
  String get trialExpiredYearlyTitle => 'Yearly';

  @override
  String get trialExpiredYearlyPrice => '€19.99';

  @override
  String get trialExpiredYearlyPeriod => 'per year';

  @override
  String get trialExpiredYearlyBadge => 'Best value';

  @override
  String get trialExpiredWebCheckoutOpened => 'Paddle has been opened. Complete the subscription there.';

  @override
  String get trialExpiredWebCheckoutOpenedInfo => 'The Paddle checkout has been opened. Complete the subscription there. Premium access will then be activated automatically.';

  @override
  String get trialExpiredPurchaseSuccessTitle => 'Thank you for your purchase!';

  @override
  String get trialExpiredPurchaseSuccessMessage => 'Your Premium access has been activated successfully. You will now be redirected to the dashboard.';

  @override
  String get trialExpiredWebCheckoutStartError => 'The Premium subscription could not be started.';

  @override
  String get trialExpiredWebManagementInfo => 'Payment and management of the web subscription are handled through Paddle.';

  @override
  String get trialExpiredAndroidManagementInfo => 'Payment and management of the Android subscription are handled through Google Play.';

  @override
  String get trialExpiredRestorePurchases => 'Restore purchases';

  @override
  String get trialExpiredAndroidUnavailableInfo => 'Google Play Billing is currently being set up.';

  @override
  String get trialExpiredRestoreError => 'Google Play purchases could not be restored.';

  @override
  String get premiumSettingsTitle => 'Premium Subscription';

  @override
  String get premiumSettingsTrialActive => 'Your free trial is active.';

  @override
  String get premiumSettingsTrialInfo => 'You can activate Premium now and continue using FilaLog without interruption.';

  @override
  String get premiumSettingsActive => 'FilaLog Premium is active.';

  @override
  String get premiumSettingsActiveInfo => 'You already have access to all Premium features.';

  @override
  String get premiumSettingsPurchaseSuccess => 'Premium has been activated successfully.';

  @override
  String get premiumSettingsLoginRequired => 'Sign in to purchase a Premium subscription.';

  @override
  String get premiumSettingsPurchaseStartError => 'The Google Play purchase could not be started.';

  @override
  String get v12Color => 'Color';

  @override
  String get v12Variant => 'Variant';

  @override
  String get v12PrintData => 'Print data';

  @override
  String get v12Weight => 'Weight';

  @override
  String get v12PrintTime => 'Print time';

  @override
  String get v12Costs => 'Costs (€)';

  @override
  String get v12Date => 'Date';

  @override
  String get v12ProductionCosts => 'Production costs';

  @override
  String get v12TotalProductionCost => 'Total production cost';

  @override
  String get v12SalesCalculation => 'Sales calculation';

  @override
  String get v12NetSellingPrice => 'Net selling price';

  @override
  String get v12GrossSellingPrice => 'Gross selling price';

  @override
  String get v12CostBreakdown => 'Cost breakdown';

  @override
  String get v12EditPrintJob => 'Edit print job';

  @override
  String get v12ProjectName => 'Project name';

  @override
  String get v12WeightG => 'Weight (g)';

  @override
  String get v12PrintTimeMin => 'Print time (min)';

  @override
  String get v12Cancel => 'Cancel';

  @override
  String get v12Save => 'Save';

  @override
  String get v12PrintDetails => 'Print details';

  @override
  String get v12Edit => 'Edit';

  @override
  String get v12PrintedOn => 'Printed on';

  @override
  String get v12FilamentCost => 'Filament cost';

  @override
  String get v12ElectricityCost => 'Electricity cost';

  @override
  String get v12PrinterDepreciation => 'Printer depreciation';

  @override
  String get v12Maintenance => 'Maintenance';

  @override
  String get v12AdditionalWear => 'Additional wear';

  @override
  String get v12Preparation => 'Preparation';

  @override
  String get v12PostProcessing => 'Post-processing';

  @override
  String get v12PackagingLabor => 'Packaging labor';

  @override
  String get v12FailedPrints => 'Failed prints';

  @override
  String get v12SupportAndWaste => 'Support and waste';

  @override
  String get v12AdditionalMaterials => 'Additional materials';

  @override
  String get v12PackagingAndShipping => 'Packaging and shipping';

  @override
  String get v12Overhead => 'Overhead';

  @override
  String get v12ProfitMarkup => 'Profit markup';

  @override
  String get v12PlatformFees => 'Platform fees';

  @override
  String get v12Vat => 'VAT';

  @override
  String get v12ActualProfit => 'Actual profit';

  @override
  String get v12AdditionalProductionCosts => 'Additional production costs';

  @override
  String get v12InvalidSellingFees => 'Invalid selling fees. Please check the percentage.';

  @override
  String get v12DeleteJobStockQuestion => 'Delete this print job and return the consumed filament to its original spools?';

  @override
  String get v12DeleteJobNoRefund => 'A safe stock refund is unavailable for this print job. You can delete it without changing inventory.';

  @override
  String get v12DeleteWithoutRefund => 'Delete only';

  @override
  String get v12DeleteAndRefund => 'Delete & refund stock';

  @override
  String get v12StockRefundUnavailable => 'Unable to refund stock. The print job was not deleted.';

  @override
  String get selectSpool => 'Select spool';

  @override
  String get selectSpoolRequired => 'Select spool (required)';

  @override
  String get chooseSpoolFirst => 'Please select a spool first.';

  @override
  String get checkAllSpoolDetails => 'Please check the details of all spools.';

  @override
  String get overallRemainingSpoolWeight => 'Total remaining weight';

  @override
  String get overallSpoolPurchasePrice => 'Total purchase price';

  @override
  String get whatsNewVersion121 => 'Version 1.2.1';

  @override
  String get whatsNewVersion121Content => '• Improved app usage tracking for technical diagnostics\n• Optimizations when starting in guest mode\n• Stability improvements and minor bug fixes';

  @override
  String get accountDeletionErrorAuthentication => 'Your identity could not be verified. Please check your sign-in details.';

  @override
  String get accountDeletionErrorCancelled => 'Identity verification was cancelled.';

  @override
  String get accountDeletionErrorSession => 'Your sign-in session has changed. Please reopen this page.';

  @override
  String get accountDeletionErrorUnavailable => 'Identity verification is currently unavailable. Please try again.';

  @override
  String get accountDeletionErrorRecovery => 'The secure transition could not be completed. Please restart FilaLog.';

  @override
  String get accountDeletionTitle => 'Delete account';

  @override
  String get accountDeletionHeading => 'Permanently delete your FilaLog account';

  @override
  String get accountDeletionIrreversible => 'This action cannot be undone.';

  @override
  String get accountDeletionDataTitle => 'The following data will be deleted';

  @override
  String get accountDeletionDataAccount => 'Your FilaLog account';

  @override
  String get accountDeletionDataInventory => 'Your saved filament inventory and spools';

  @override
  String get accountDeletionDataJobs => 'Your saved print jobs';

  @override
  String get accountDeletionRetention => 'Purchase and payment records, aggregated usage statistics and records safeguarding deletion may be retained. Older guest statistics that cannot be linked to your account are not automatically removed by account deletion.';

  @override
  String get accountDeletionPremiumTitle => 'Important Premium notice';

  @override
  String get accountDeletionPremiumNotice => 'Deleting your FilaLog account does not automatically cancel an existing Premium subscription.\n\nIf you want to avoid further paid renewals, you must cancel your subscription separately through the relevant provider:\n\n• Google Play subscription: through subscription management in the Google Play Store.\n• Paddle subscription: through Paddle’s subscription management.\n\nWithout separate cancellation, your subscription may continue to renew and incur charges. We recommend cancelling your subscription before deleting your account.';

  @override
  String get accountDeletionNoAccount => 'No signed-in account available.';

  @override
  String get accountDeletionCancel => 'Cancel';

  @override
  String get accountDeletionAuthTitle => 'Verify your identity';

  @override
  String get accountDeletionAuthDescription => 'Verify your identity before deleting your account.';

  @override
  String get accountDeletionPassword => 'Password';

  @override
  String get accountDeletionPasswordMethod => 'Email and password';

  @override
  String get accountDeletionGoogleMethod => 'Verify with Google';

  @override
  String get accountDeletionNoMethod => 'No supported sign-in method available.';

  @override
  String get accountDeletionHandoff => 'Preparing secure transition …';

  @override
  String get accountDeletionProcessing => 'Processing account deletion …';

  @override
  String get accountDeletionCompleted => 'Account deletion completed.';

  @override
  String get accountDeletionRecovery => 'Recovery initiated.';

  @override
  String get accountDeletionConfirm => 'I have read the notices and want to permanently delete my account.';

  @override
  String get accountDeletionSubmit => 'Permanently delete account';

  @override
  String get accountDeletionOpenFailed => 'The account deletion page could not be opened. Please try again.';

  @override
  String get subscriptionCancellationLink => 'Cancel subscription';

  @override
  String get subscriptionCancellationOpenError => 'Could not open the cancellation page. Open filalog.de/cancellation/ in your browser.';

  @override
  String get monitoringV2DashboardScreen => 'Dashboard';

  @override
  String get monitoringV2FilamentsScreen => 'Filaments';

  @override
  String get monitoringV2CalculatorScreen => 'Print cost calculator';

  @override
  String get monitoringV2HistoryScreen => 'Print history';

  @override
  String get monitoringV2StatisticsScreen => 'Statistics';

  @override
  String get monitoringV2SettingsScreen => 'Settings';

  @override
  String get monitoringV2AppStartedEvent => 'App started';

  @override
  String get monitoringV2AppResumedEvent => 'App resumed';

  @override
  String get monitoringV2GuestStartedEvent => 'Guest mode started';

  @override
  String get monitoringV2ScreenViewedEvent => 'Screen opened';

  @override
  String get monitoringV2RegistrationOpenedEvent => 'Registration opened';

  @override
  String get monitoringV2RegistrationAttemptedEvent => 'Registration attempted';

  @override
  String get monitoringV2RegistrationCompletedEvent => 'Registration completed';

  @override
  String get monitoringV2EmailVerifiedEvent => 'Email verified';

  @override
  String get monitoringV2LoginOpenedEvent => 'Login opened';

  @override
  String get monitoringV2LoginCompletedEvent => 'Login completed';

  @override
  String get monitoringV2FilamentAddedEvent => 'Filament added';

  @override
  String get monitoringV2FilamentUpdatedEvent => 'Filament updated';

  @override
  String get monitoringV2FilamentDeletedEvent => 'Filament deleted';

  @override
  String get monitoringV2SpoolAddedEvent => 'Spool added';

  @override
  String get monitoringV2SpoolDeletedEvent => 'Spool deleted';

  @override
  String get monitoringV2CalculationCompletedEvent => 'Calculation completed';

  @override
  String get monitoringV2PrintJobSaveAttemptedEvent => 'Print job save attempted';

  @override
  String get monitoringV2PrintJobSavedEvent => 'Print job saved';

  @override
  String get monitoringV2PrintJobSaveFailedEvent => 'Print job save failed';

  @override
  String get monitoringV2PrintJobUpdatedEvent => 'Print job updated';

  @override
  String get monitoringV2PrintJobDeletedEvent => 'Print job deleted';

  @override
  String get monitoringV2TrialStartedEvent => 'Trial started';

  @override
  String get monitoringV2TrialExpiredEvent => 'Trial expired';

  @override
  String get monitoringV2PremiumPageOpenedEvent => 'Premium page opened';

  @override
  String get monitoringV2PremiumPurchaseStartedEvent => 'Premium purchase started';

  @override
  String get monitoringV2PremiumPurchaseCompletedEvent => 'Premium purchase completed';

  @override
  String get monitoringV2Label0 => 'No function usage recorded yet.';

  @override
  String get monitoringV2Label1 => 'No screen views recorded yet.';

  @override
  String get monitoringV2Label2 => 'Total';

  @override
  String get monitoringV2Label3 => 'Web';

  @override
  String get monitoringV2Label4 => 'Android';

  @override
  String get monitoringV2Label5 => 'Screen / function';

  @override
  String get monitoringV2Label6 => 'Show used functions only';

  @override
  String get monitoringV2Label7 => 'Show all functions';

  @override
  String get monitoringV2Label8 => 'FilaLog – Usage statistics';

  @override
  String get monitoringV2Label9 => 'No statistics available.';

  @override
  String get monitoringV2Label10 => 'Usage statistics are disabled.';

  @override
  String get monitoringV2Label11 => 'App usage and guests';

  @override
  String get monitoringV2Label12 => 'App starts today';

  @override
  String get monitoringV2Label13 => 'App starts total';

  @override
  String get monitoringV2Label14 => 'Guest starts today';

  @override
  String get monitoringV2Label15 => 'Guest starts total';

  @override
  String get monitoringV2Label16 => 'Recorded events total';

  @override
  String get monitoringV2Label17 => 'Registered accounts';

  @override
  String get monitoringV2Label18 => 'Currently registered accounts';

  @override
  String get monitoringV2Label19 => 'Accounts registered today';

  @override
  String get monitoringV2Label20 => 'Registered in the last 7 days';

  @override
  String get monitoringV2Label21 => 'Accounts with filaments';

  @override
  String get monitoringV2Label22 => 'Premium';

  @override
  String get monitoringV2Label23 => 'Accounts with active paid subscriptions';

  @override
  String get monitoringV2Label24 => 'Active monthly subscriptions (Android)';

  @override
  String get monitoringV2Label25 => 'Active annual subscriptions (Android)';

  @override
  String get monitoringV2Label26 => 'Active Paddle subscriptions';

  @override
  String get monitoringV2Label27 => 'Manual or unverified premium';

  @override
  String get monitoringV2Label28 => 'Recorded payments and purchases';

  @override
  String get monitoringV2Label29 => 'Paddle live transactions';

  @override
  String get monitoringV2Label30 => 'Recorded Google Play purchases';

  @override
  String get monitoringV2Label31 => 'Paddle payments less refunds';

  @override
  String get monitoringV2Label32 => 'Estimated Google Play purchase amount';

  @override
  String get monitoringV2Label33 => 'Platform usage';

  @override
  String get monitoringV2Label34 => 'Web events';

  @override
  String get monitoringV2Label35 => 'Android events';

  @override
  String get monitoringV2Label36 => 'Screen views';

  @override
  String get monitoringV2Label37 => 'Function usage';

  @override
  String get monitoringV2Note0 => 'Accounts: Firebase Authentication. Inventory and premium: Firestore. Usage events: since monitoring rollout. Day boundaries: UTC.';

  @override
  String get monitoringV2Note1 => 'Guest starts and app starts are events, not distinct people.';

  @override
  String get monitoringV2Note2 => 'Deleted accounts are excluded. Accounts with filaments refer to existing app records.';

  @override
  String get monitoringV2Note3 => 'Paddle amounts include recorded live payments and renewals less recorded refunds. Google Play amounts are estimates based on recorded purchases and configured prices. Neither represents complete revenue or payouts.';

  @override
  String get monitoringV2Note4 => 'Events are counted, not distinct users. Other platforms may be included in the total.';

  @override
  String get monitoringV2ResumesToday => 'App resumes today';

  @override
  String get monitoringV2ResumesTotal => 'App resumes total';

  @override
  String get monitoringV2PremiumTotal => 'Total active premium accounts';

  @override
  String get monitoringV2Error0 => 'Sign in with the administrator account.';

  @override
  String get monitoringV2Error1 => 'Statistics could not be read.';

  @override
  String get monitoringV2Error2 => 'Access to administrator statistics denied.';

  @override
  String get monitoringV2Error3 => 'The statistics function has not been deployed.';

  @override
  String get monitoringV2Error4 => 'Monitoring is currently disabled.';

  @override
  String get monitoringV2Error5 => 'Statistics are currently unavailable.';

  @override
  String get monitoringV2Refresh => 'Refresh';
}
