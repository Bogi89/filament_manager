import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:filament_manager_v2/state/app_state.dart';
import 'package:filament_manager_v2/services/storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:filament_manager_v2/config/app_environment.dart';
import 'package:filament_manager_v2/auth/pages/welcome_page.dart';
import 'package:filament_manager_v2/auth/pages/register_page.dart';
import 'package:filament_manager_v2/auth/pages/verify_email_page.dart';
import 'package:filament_manager_v2/auth/widgets/guest_card.dart';
import 'package:filament_manager_v2/auth/services/guest_service.dart';
import 'package:filament_manager_v2/pages/main_navigation.dart';
import 'package:filament_manager_v2/pages/settings_page.dart';
import 'package:filament_manager_v2/widgets/settings/account_settings_card.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:filament_manager_v2/main.dart' as app;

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
  debugPrint('FILALOG_TEST: Tap $finder; matches=${finder.evaluate().length}');
  expect(finder, findsOneWidget, reason: 'Unique tap target');
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 350));
  expect(finder.hitTestable(), findsOneWidget, reason: 'Tap target reachable');
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Restart and register again after account deletion', (tester) async {
    expect(AppEnvironment.isEmulator, isTrue);
    AppEnvironment.validate();
    expect(_email.endsWith('@example.invalid'), isTrue);
    expect(_password, isNotEmpty);
    expect(_uid, isNotEmpty);
    expect(Firebase.apps, isEmpty);
    await tester.runAsync(() async {
      app.main();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    final welcome = find.byType(WelcomePage);
    await _waitFor(tester, () => welcome.evaluate().length == 1, 'restart welcome');
    expect(Firebase.app().options.projectId, AppEnvironment.demoProjectId);
    expect(FirebaseAuth.instance.currentUser, isNull);
    final persisted = await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('filalog_test_restart_marker'), _uid);
      expect(await StorageService.loadPendingCloudInventory(_uid), isNull);
      expect(await StorageService.loadLatestUnsyncedCloudInventory(_uid), isNull);
      return true;
    });
    expect(persisted, isTrue);
    final l10n = AppLocalizations.of(tester.element(welcome))!;
    await _tap(tester, find.descendant(of: find.byType(GuestCard),
      matching: find.text(l10n.startAsGuest)));
    final navigation = find.byType(MainNavigation);
    await _waitFor(tester, () => navigation.evaluate().length == 1, 'guest dashboard');
    final guestState = tester.element(navigation).read<AppState>();
    await _waitFor(tester, () => !guestState.inventoryEditingBlocked, 'guest inventory ready');
    expect(guestState.filaments, isEmpty);
    expect(guestState.jobs, isEmpty);
    expect(FirebaseAuth.instance.currentUser, isNull);
    final guestStart = await tester.runAsync(GuestService.getGuestStartDate);
    expect(guestStart, isNotNull);
    debugPrint('FILALOG_TEST: Neustart, Profilmarker und leerer Gastbestand OK');
    final bottomBar = find.descendant(of: navigation,
      matching: find.byType(BottomNavigationBar));
    await _waitFor(tester, () => bottomBar.evaluate().length == 1,
      'guest bottom navigation');
    final settingsIcon = find.descendant(of: bottomBar,
      matching: find.byIcon(Icons.settings)).hitTestable();
    await _waitFor(tester, () => settingsIcon.evaluate().length == 1,
      'guest settings icon hit test');
    expect(settingsIcon, findsOneWidget);
    await tester.tap(settingsIcon);
    await _waitFor(tester, () => bottomBar.evaluate().length == 1 &&
      tester.widget<BottomNavigationBar>(bottomBar).currentIndex == 5,
      'guest settings selected');
    debugPrint('FILALOG_TEST: Gast-Einstellungen ausgewaehlt');
    final settings = find.descendant(of: navigation,
      matching: find.byType(SettingsPage));
    await _waitFor(tester, () => settings.evaluate().length == 1,
      'guest settings');
    final settingsList = find.descendant(of: settings,
      matching: find.byType(ListView));
    debugPrint('FILALOG_TEST: Settings ListViews=${settingsList.evaluate().length}');
    expect(settingsList, findsOneWidget, reason: 'Unique settings ListView');
    final scroll = find.descendant(of: settingsList,
      matching: find.byWidgetPredicate((widget) => widget is Scrollable &&
        (widget.axisDirection == AxisDirection.down ||
         widget.axisDirection == AxisDirection.up)));
    debugPrint('FILALOG_TEST: Settings vertical scrollables=${scroll.evaluate().length}');
    expect(scroll, findsOneWidget, reason: 'Unique vertical settings scrollable');
    final account = find.descendant(of: settings,
      matching: find.byType(AccountSettingsCard));
    await tester.scrollUntilVisible(account, 300, scrollable: scroll,
      maxScrolls: 60, duration: const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 350));
    expect(account, findsOneWidget);
    debugPrint('FILALOG_TEST: Gast-Kontoeinstellungen erreicht');
    await _tap(tester, find.descendant(of: account, matching: find.text(l10n.account)));
    final create = find.descendant(of: account, matching: find.widgetWithText(ListTile, l10n.createAccount));
    await _waitFor(tester, () => create.evaluate().length == 1 &&
      tester.widget<ListTile>(create).enabled &&
      tester.widget<ListTile>(create).onTap != null, 'guest registration entry enabled');
    debugPrint('FILALOG_TEST: Gast-Registrierungseintrag aktiv');
    await _tap(tester, create);
    final register = find.byType(RegisterPage);
    await _waitFor(tester, () => register.evaluate().length == 1, 'registration page');
    debugPrint('FILALOG_TEST: Registrierungsseite erreicht');
    final fields = find.descendant(of: register, matching: find.byType(TextFormField));
    expect(fields, findsNWidgets(3));
    await _setField(tester, fields.at(0), _email);
    await _setField(tester, fields.at(1), _password);
    await _setField(tester, fields.at(2), _password);
    final submit = find.descendant(of: register,
      matching: find.widgetWithText(FilledButton, l10n.registerButton));
    await _waitFor(tester, () => submit.evaluate().length == 1 &&
      tester.widget<FilledButton>(submit).onPressed != null,
      'registration submit button enabled');
    debugPrint('FILALOG_TEST: Registrierungsschaltflaeche eindeutig und aktiv');
    await _tap(tester, submit);
    final verify = find.byType(VerifyEmailPage);
    await _waitFor(tester, () => verify.evaluate().length == 1, 'registration verification page');
    final user = FirebaseAuth.instance.currentUser!;
    expect(user.uid, isNot(_uid));
    expect(user.email, _email);
    final checked = await tester.runAsync(() async {
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(user.uid)
        .collection('appData').doc('main').get(const GetOptions(source: Source.server));
      final data = snapshot.data()!;
      expect(data['trialUsed'], isTrue);
      expect(DateTime.parse(data['trialStart'] as String).isAtSameMomentAs(guestStart!), isTrue);
      expect(data['filaments'] ?? [], isEmpty);
      expect(data['jobs'] ?? [], isEmpty);
      return true;
    });
    expect(checked, isTrue);
    // The local runner verifies the new account only after its trial document exists.
    final deadline = DateTime.now().add(const Duration(seconds: 45));
    while (FirebaseAuth.instance.currentUser?.emailVerified != true) {
      if (DateTime.now().isAfter(deadline)) fail('Emulator email verification timeout');
      await tester.runAsync(() async {
        await FirebaseAuth.instance.currentUser!.reload();
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();
    }
    if (verify.evaluate().isNotEmpty) {
      final checkAgain = find.descendant(of: verify,
        matching: find.widgetWithText(FilledButton, l10n.verifyEmailCheckAgain));
      await _waitFor(tester, () => verify.evaluate().isEmpty ||
        (checkAgain.evaluate().length == 1 &&
         tester.widget<FilledButton>(checkAgain).onPressed != null),
        'verification button enabled or verification page closed');
      if (verify.evaluate().isNotEmpty) {
        await _tap(tester, checkAgain);
      }
    }
    await _waitFor(tester, () => navigation.evaluate().length == 1, 'new account dashboard');
    final state = tester.element(navigation).read<AppState>();
    await _waitFor(tester, () => !state.inventoryEditingBlocked, 'new account inventory ready');
    expect(FirebaseAuth.instance.currentUser?.uid, user.uid);
    expect(state.filaments, isEmpty);
    expect(state.jobs, isEmpty);
    final clean = await tester.runAsync(() async {
      expect(await StorageService.loadPendingCloudInventory(_uid), isNull);
      expect(await StorageService.loadLatestUnsyncedCloudInventory(_uid), isNull);
      return true;
    });
    expect(clean, isTrue);
    expect(tester.takeException(), isNull);
    debugPrint('FILALOG_TEST: Neue UID, Testzeitraum und leerer Bestand OK');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
