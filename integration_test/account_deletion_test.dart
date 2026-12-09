import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:filament_manager_v2/state/app_state.dart';
import 'package:filament_manager_v2/models/filament.dart';
import 'package:filament_manager_v2/models/spool.dart';
import 'package:filament_manager_v2/models/print_job.dart';
import 'package:filament_manager_v2/services/storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:filament_manager_v2/main.dart' as app;
import 'package:filament_manager_v2/config/app_environment.dart';
import 'package:filament_manager_v2/auth/pages/welcome_page.dart';
import 'package:filament_manager_v2/auth/pages/account_deletion_recovery_page.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion_startup_gate.dart';
import 'package:filament_manager_v2/auth/pages/login_page.dart';
import 'package:filament_manager_v2/auth/pages/verify_email_page.dart';
import 'package:filament_manager_v2/auth/pages/trial_expired_page.dart';
import 'package:filament_manager_v2/auth/pages/delete_account_page.dart';
import 'package:filament_manager_v2/auth/widgets/login_card.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/account_deletion_entry.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/deletion_confirmation_section.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/deletion_subscription_notice.dart';
import 'package:filament_manager_v2/pages/main_navigation.dart';
import 'package:filament_manager_v2/pages/settings_page.dart';
import 'package:filament_manager_v2/widgets/settings/account_settings_card.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';

const _email = String.fromEnvironment('FILALOG_TEST_EMAIL');
const _password = String.fromEnvironment('FILALOG_TEST_PASSWORD');
const _uid = String.fromEnvironment('FILALOG_TEST_UID');

Future<void> _waitFor(WidgetTester tester, bool Function() condition,
    String description, {VoidCallback? onTimeout}) async {
  final deadline = DateTime.now().add(const Duration(seconds: 60));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      debugPrint('FILALOG_TEST: Timed out: $description');
      onTimeout?.call();
      fail('Timed out: $description');
    }
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump().timeout(const Duration(seconds: 10));
  }
  await tester.pump(const Duration(milliseconds: 350));
}

// Report only fixed labels and booleans; never print credentials or raw errors.
void _loginDiagnostics(WidgetTester tester) {
  final user = FirebaseAuth.instance.currentUser;
  final login = find.byType(LoginPage);
  debugPrint('FILALOG_TEST: Auth vorhanden=${user != null}; '
      'UID korrekt=${user?.uid == _uid}; verifiziert=${user?.emailVerified}');
  debugPrint('FILALOG_TEST: Login sichtbar=${login.evaluate().isNotEmpty}; '
      'Welcome sichtbar=${find.byType(WelcomePage).evaluate().isNotEmpty}; '
      'Navigation sichtbar=${find.byType(MainNavigation).evaluate().isNotEmpty}; '
      'SnackBar sichtbar=${find.byType(SnackBar).evaluate().isNotEmpty}; '
      'Ladeindikator=${find.byType(CircularProgressIndicator).evaluate().isNotEmpty}');
  debugPrint('FILALOG_TEST: VerifyEmail sichtbar=${find.byType(VerifyEmailPage).evaluate().isNotEmpty}; '
      'TrialExpired sichtbar=${find.byType(TrialExpiredPage).evaluate().isNotEmpty}');
  if (login.evaluate().length == 1) {
    final fields = find.descendant(of: login, matching: find.byType(TextFormField));
    if (fields.evaluate().length == 2) {
      final emailField = tester.widget<EditableText>(find.descendant(of: fields.at(0), matching: find.byType(EditableText)));
      final passwordField = tester.widget<EditableText>(find.descendant(of: fields.at(1), matching: find.byType(EditableText)));
      debugPrint('FILALOG_TEST: E-Mail korrekt=${emailField.controller.text == _email}; '
          'Passwort korrekt=${passwordField.controller.text == _password}');
    }
  }
}

// Set the actual widget controller without relying on browser keyboard simulation.
// Controller listeners remain active, including deletion password validation.
Future<void> _setField(WidgetTester tester, Finder field, String value) async {
  await tester.ensureVisible(field);
  final editable = find.descendant(of: field, matching: find.byType(EditableText));
  expect(editable, findsOneWidget);
  final controller = tester.widget<EditableText>(editable).controller;
  controller.value = TextEditingValue(
    text: value,
    selection: TextSelection.collapsed(offset: value.length),
  );
  await tester.pump();
  expect(controller.text == value, isTrue, reason: 'Controller input mismatch');
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 350));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Real emulator account deletion through settings', (tester) async {
    // Fail before invoking the application if the test is misconfigured.
    expect(AppEnvironment.isEmulator, isTrue);
    AppEnvironment.validate();
    expect(_email.endsWith('@example.invalid'), isTrue);
    expect(_password, isNotEmpty);
    expect(_uid, isNotEmpty);
    expect(Firebase.apps, isEmpty);

    debugPrint('FILALOG_TEST: App-Start');
    await tester.runAsync(() async {
      app.main();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    debugPrint('FILALOG_TEST: Startaufruf erfolgt; Firebase vorhanden=${Firebase.apps.isNotEmpty}');
    final welcome = find.byType(WelcomePage);
    await _waitFor(tester, () => welcome.evaluate().length == 1, 'welcome',
      onTimeout: () {
        debugPrint('FILALOG_TEST: Firebase vorhanden=${Firebase.apps.isNotEmpty}; '
            'StartupGate=${find.byType(AccountDeletionStartupGate).evaluate().isNotEmpty}; '
            'RecoveryPage=${find.byType(AccountDeletionRecoveryPage).evaluate().isNotEmpty}');
      });
    expect(Firebase.app().options.projectId, AppEnvironment.demoProjectId);
    expect(FirebaseAuth.instance.currentUser, isNull);
    debugPrint('FILALOG_TEST: Willkommensseite erreicht');
    final welcomeL10n = AppLocalizations.of(tester.element(welcome))!;
    await _tap(tester, find.descendant(of: find.byType(LoginCard),
      matching: find.text(welcomeL10n.login)).last);
    final login = find.byType(LoginPage);
    await _waitFor(tester, () => login.evaluate().length == 1, 'login');
    debugPrint('FILALOG_TEST: Anmeldeseite erreicht');
    final fields = find.descendant(of: login, matching: find.byType(TextFormField));
    expect(fields, findsNWidgets(2));
    await _setField(tester, fields.at(0), _email);
    await _setField(tester, fields.at(1), _password);
    final loginL10n = AppLocalizations.of(tester.element(login))!;
    final signIn = find.descendant(of: login,
      matching: find.widgetWithText(FilledButton, loginL10n.signIn));
    await tester.ensureVisible(signIn);
    await tester.pump(const Duration(milliseconds: 350));
    final emailMatches = tester.widget<EditableText>(find.descendant(of: fields.at(0), matching: find.byType(EditableText))).controller.text == _email;
    final passwordMatches = tester.widget<EditableText>(find.descendant(of: fields.at(1), matching: find.byType(EditableText))).controller.text == _password;
    debugPrint('FILALOG_TEST: Eingaben korrekt: E-Mail=$emailMatches; Passwort=$passwordMatches');
    expect(emailMatches, isTrue, reason: 'Email input mismatch');
    expect(passwordMatches, isTrue, reason: 'Password input mismatch');
    expect(signIn, findsOneWidget);
    expect(tester.widget<FilledButton>(signIn).onPressed != null, isTrue);
    expect(signIn.hitTestable(), findsOneWidget);
    debugPrint('FILALOG_TEST: Anmeldeschaltflaeche aktiv und erreichbar');
    await _tap(tester, signIn);
    debugPrint('FILALOG_TEST: Anmeldung ausgeloest; warte auf Firebase Auth');
    await _waitFor(tester, () => FirebaseAuth.instance.currentUser != null ||
        find.byType(SnackBar).evaluate().isNotEmpty, 'Firebase authentication',
        onTimeout: () => _loginDiagnostics(tester));
    _loginDiagnostics(tester);
    expect(FirebaseAuth.instance.currentUser?.uid == _uid, isTrue,
        reason: 'Expected emulator account not authenticated');
    debugPrint('FILALOG_TEST: Firebase Auth erfolgreich; warte auf verifiziertes Konto');
    await _waitFor(tester, () => FirebaseAuth.instance.currentUser?.emailVerified == true,
        'email verification', onTimeout: () => _loginDiagnostics(tester));
    debugPrint('FILALOG_TEST: E-Mail verifiziert; warte auf Dashboard');
    final navigation = find.byType(MainNavigation);
    await _waitFor(tester, () => navigation.evaluate().length == 1, 'dashboard',
        onTimeout: () => _loginDiagnostics(tester));
    expect(FirebaseAuth.instance.currentUser?.uid == _uid, isTrue);
    expect(FirebaseAuth.instance.currentUser?.emailVerified, isTrue);
    debugPrint('FILALOG_TEST: Dashboard und Konto bestätigt');
    final state = tester.element(navigation).read<AppState>();
    await _waitFor(tester, () => !state.inventoryEditingBlocked,
        'inventory ready');
    final filament = Filament(
      id: 'deletion-test-filament', brand: 'Test PLA', material: 'PLA',
      variant: 'Basic', diameter: 1.75, density: 1.24,
      totalWeight: 2000, remainingWeight: 1500, price: 20,
      nozzleTemp: 200, bedTemp: 60, color: Colors.black,
      colorNames: ['Black'], spools: [
        Spool(id: 'deletion-test-spool-a', weight: 1000),
        Spool(id: 'deletion-test-spool-b', weight: 500),
      ],
    );
    final job = PrintJob(
      projectName: 'Deletion test project', filamentId: filament.id,
      filamentBrand: filament.brand, material: filament.material,
      variant: filament.variant, color: filament.color, weightUsed: 250,
      printMinutes: 120, totalCost: 5, date: DateTime.utc(2026, 12, 8),
      spoolUsage: {'deletion-test-spool-a': 250},
    );
    final prepared = await tester.runAsync(() async {
      state.addFilament(filament);
      if (!state.addJob(job, true)) {
        throw StateError('Test print job rejected');
      }
      await state.saveData().timeout(const Duration(seconds: 30));
      final snapshot = await FirebaseFirestore.instance
          .doc('users/$_uid/appData/main')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 30));
      final data = snapshot.data()!;
      final storedFilament = Filament.fromJson(Map<String, dynamic>.from(
          (data['filaments'] as List).single as Map));
      final storedJob = PrintJob.fromJson(Map<String, dynamic>.from(
          (data['jobs'] as List).single as Map));
      expect(storedFilament.id, filament.id);
      expect(storedFilament.spools.map((s) => s.weight), [750.0, 500.0]);
      expect(storedJob.projectName, job.projectName);
      expect(storedJob.filamentId, filament.id);
      expect(storedJob.spoolUsage, {'deletion-test-spool-a': 250.0});
      expect(storedJob.stockDeducted, isTrue);
      final revision = data['inventoryRevision'] as int;
      await StorageService.savePendingCloudInventory(uid: _uid,
          expectedRevision: revision, filaments: [filament], jobs: [job]);
      await StorageService.saveLatestUnsyncedCloudInventory(uid: _uid,
          filaments: [filament], jobs: [job]);
      expect(await StorageService.loadPendingCloudInventory(_uid), isNotNull);
      expect(await StorageService.loadLatestUnsyncedCloudInventory(_uid), isNotNull);
      return true;
    });
    expect(prepared, isTrue, reason: 'Inventory preparation failed');
    debugPrint('FILALOG_TEST: Cloud-Bestand und lokale Sicherungen geprüft');
    final l10n = AppLocalizations.of(tester.element(navigation))!;
    final bottomBar = find.descendant(of: navigation,
      matching: find.byType(BottomNavigationBar));
    await _waitFor(tester, () => bottomBar.evaluate().length == 1,
      'bottom navigation');
    final settingsIcon = find.descendant(of: bottomBar,
      matching: find.byIcon(Icons.settings));
    debugPrint('FILALOG_TEST: BottomNavigationBar vorhanden; '
        'Einstellungssymbole=${settingsIcon.evaluate().length}');
    expect(settingsIcon, findsOneWidget);
    expect(tester.widget<BottomNavigationBar>(bottomBar).items.length, 6);
    await _waitFor(tester, () => settingsIcon.hitTestable().evaluate().length == 1,
      'settings icon hit test');
    debugPrint('FILALOG_TEST: Einstellungssymbol erreichbar');
    await tester.tap(settingsIcon);
    await _waitFor(tester, () => bottomBar.evaluate().length == 1 &&
      tester.widget<BottomNavigationBar>(bottomBar).currentIndex == 5,
      'settings navigation selected');
    debugPrint('FILALOG_TEST: Einstellungen ausgewählt; Index=5');
    final settings = find.descendant(of: navigation,
      matching: find.byType(SettingsPage));
    await _waitFor(tester, () => settings.evaluate().length == 1,
      'settings page');
    final settingsList = find.descendant(of: settings,
      matching: find.byType(ListView));
    expect(settingsList, findsOneWidget);
    final settingsScroll = find.descendant(of: settingsList,
      matching: find.byType(Scrollable));
    expect(settingsScroll, findsOneWidget);
    debugPrint('FILALOG_TEST: Einstellungsseite und Scrollbereich vorhanden');
    final account = find.descendant(of: settings,
      matching: find.byType(AccountSettingsCard));
    await tester.scrollUntilVisible(account, 300,
      scrollable: settingsScroll, maxScrolls: 60,
      duration: const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 350));
    expect(account, findsOneWidget);
    debugPrint('FILALOG_TEST: Kontoeinstellungen vorhanden');
    await _tap(tester, find.descendant(of: account, matching: find.text(l10n.account)));
    debugPrint('FILALOG_TEST: Kontoeinstellungen geöffnet');
    final entry = find.descendant(of: account, matching: find.byType(AccountDeletionEntry));
    await _waitFor(tester, () => entry.evaluate().length == 1, 'deletion entry');
    await _tap(tester, find.descendant(of: entry, matching: find.text(l10n.accountDeletionTitle)));
    debugPrint('FILALOG_TEST: Löschseite angefordert');
    final deletion = find.byType(DeleteAccountPage);
    await _waitFor(tester, () => deletion.evaluate().length == 1, 'deletion page');
    debugPrint('FILALOG_TEST: Löschseite erreicht');
    final scroll = find.descendant(of: deletion, matching: find.byType(Scrollable)).first;
    final notice = find.byType(DeletionSubscriptionNotice);
    await tester.scrollUntilVisible(notice, 200, scrollable: scroll);
    final noticeWidget = tester.widget<DeletionSubscriptionNotice>(notice);
    expect(noticeWidget.title, l10n.accountDeletionPremiumTitle);
    expect(noticeWidget.message, l10n.accountDeletionPremiumNotice);
    expect(noticeWidget.message, contains('Google Play'));
    expect(noticeWidget.message, contains('Paddle'));
    debugPrint('FILALOG_TEST: Abo-Hinweis geprüft');
    final password = find.byKey(const ValueKey('deletionPassword'));
    await tester.scrollUntilVisible(password, 180, scrollable: scroll);
    await _setField(tester, password, _password);
    debugPrint('FILALOG_TEST: Passwort eingegeben');
    final confirmation = find.byType(DeletionConfirmationSection);
    await tester.scrollUntilVisible(confirmation, 180, scrollable: scroll);
    final submit = find.descendant(of: confirmation, matching: find.byType(FilledButton));
    final checkbox = find.descendant(of: confirmation, matching: find.byType(CheckboxListTile));
    expect(tester.widget<CheckboxListTile>(checkbox).value, isFalse);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(FirebaseAuth.instance.currentUser?.uid, _uid);
    await _tap(tester, checkbox);
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    debugPrint('FILALOG_TEST: Bestätigung geprüft; Löschung starten');
    await _tap(tester, submit);
    await _waitFor(tester, () => FirebaseAuth.instance.currentUser == null &&
      welcome.evaluate().length == 1 && deletion.evaluate().isEmpty,
      'signed-out welcome after deletion');
    expect(FirebaseAuth.instance.currentUser, isNull);
    debugPrint('FILALOG_TEST: Abmeldung und Willkommensseite erreicht');
    final cleaned = await tester.runAsync(() async {
      expect(await StorageService.loadPendingCloudInventory(_uid), isNull);
      expect(await StorageService.loadLatestUnsyncedCloudInventory(_uid), isNull);
      return true;
    });
    expect(cleaned, isTrue, reason: 'Local backup cleanup failed');
    final currentState = tester.element(welcome).read<AppState>();
    expect(currentState.filaments, isEmpty);
    expect(currentState.jobs, isEmpty);
    debugPrint('FILALOG_TEST: Lokale Kontosicherungen und AppState bereinigt');
    final markerSaved = await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.setString('filalog_test_restart_marker', _uid);
    });
    expect(markerSaved, isTrue);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
