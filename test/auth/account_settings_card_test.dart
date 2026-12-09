import 'dart:async';

import 'package:filament_manager_v2/auth/widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/widgets/settings/account_settings_card.dart';
import 'package:filament_manager_v2/widgets/settings/account_settings_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const registered = AccountEntrySession('a', isAnonymous: false);
const other = AccountEntrySession('b', isAnonymous: false);
const anonymous = AccountEntrySession('a', isAnonymous: true);

class _Fake implements AccountSettingsDependencies {
  final events = StreamController<AccountEntrySession?>.broadcast();
  @override
  AccountEntrySession? currentSession = registered;
  final calls = <String>[];
  Completer<void>? guestPending;
  Completer<void>? deletionPending;
  bool failSignOut = false;
  @override
  Stream<AccountEntrySession?> authStateChanges() => events.stream;
  void change(AccountEntrySession? session) {
    currentSession = session;
    events.add(session);
  }
  @override
  Future<void> disableGuestMode() async {
    calls.add('guest');
    await guestPending?.future;
  }
  @override
  Future<void> signOut(String uid) async {
    calls.add('signOut:$uid');
    if (failSignOut) throw StateError('test failure');
    change(null);
  }
  @override
  Future<void> openLogin(BuildContext context) async { calls.add('login'); }
  @override
  Future<void> openRegistration(BuildContext context) async { calls.add('register'); }
  @override
  void openWelcome(BuildContext context) { calls.add('welcome'); }
  @override
  Future<void> openDeletion(BuildContext context) async {
    calls.add('deletion');
    await deletionPending?.future;
  }
}

void main() {
  late _Fake fake;
  late AppLocalizations l10n;
  setUp(() => fake = _Fake());
  tearDown(() async { await fake.events.close(); });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: SingleChildScrollView(child: Builder(builder: (context) {
        l10n = AppLocalizations.of(context)!;
        return AccountSettingsCard(dependencies: fake);
      }))),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.account));
    await tester.pumpAndSettle();
  }
  Finder tile(String label) => find.widgetWithText(ListTile, label);
  VoidCallback? action(WidgetTester tester, String label) =>
      tester.widget<ListTile>(tile(label)).onTap;
  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(tile(label));
    await tester.pumpAndSettle();
  }
  void guest() {
    expect(tile(l10n.signIn), findsOneWidget);
    expect(tile(l10n.createAccount), findsOneWidget);
    expect(tile(l10n.signOut), findsNothing);
    expect(tile(l10n.accountDeletionTitle), findsNothing);
  }
  void account() {
    expect(tile(l10n.signIn), findsNothing);
    expect(tile(l10n.createAccount), findsNothing);
    expect(tile(l10n.signOut), findsOneWidget);
    expect(tile(l10n.accountDeletionTitle), findsOneWidget);
  }
  testWidgets('guest actions only', (t) async {
    fake.currentSession = null; await show(t); guest();
  });
  testWidgets('registered actions only', (t) async { await show(t); account(); });
  testWidgets('anonymous cannot delete', (t) async {
    fake.currentSession = anonymous; await show(t);
    expect(tile(l10n.signOut), findsOneWidget);
    expect(tile(l10n.accountDeletionTitle), findsNothing);
  });
  testWidgets('sign in updates actions', (t) async {
    fake.currentSession = null; await show(t); fake.change(registered);
    await t.pumpAndSettle(); account();
  });
  testWidgets('sign out updates actions', (t) async {
    await show(t); fake.change(null); await t.pumpAndSettle(); guest();
  });
  testWidgets('login dispatches login navigation', (t) async {
    fake.currentSession = null; await show(t); await tap(t, l10n.signIn);
    expect(fake.calls, ['login']);
  });
  testWidgets('register dispatches registration navigation', (t) async {
    fake.currentSession = null; await show(t); await tap(t, l10n.createAccount);
    expect(fake.calls, ['register']);
  });
  testWidgets('guest mode disabled before sign out', (t) async {
    await show(t); await tap(t, l10n.signOut);
    expect(fake.calls.take(2), ['guest', 'signOut:a']);
  });
  testWidgets('successful sign out dispatches welcome', (t) async {
    await show(t); await tap(t, l10n.signOut);
    expect(fake.calls, ['guest', 'signOut:a', 'welcome']); guest();
  });
  testWidgets('duplicate sign out blocked', (t) async {
    fake.guestPending = Completer<void>(); await show(t);
    final press = action(t, l10n.signOut)!; press(); press();
    await t.pumpAndSettle(); expect(fake.calls, ['guest']);
    fake.guestPending!.complete(); await t.pumpAndSettle();
    expect(fake.calls, ['guest', 'signOut:a', 'welcome']);
  });
  testWidgets('stale UID blocks sign out', (t) async {
    await show(t); final press = action(t, l10n.signOut)!;
    fake.currentSession = other; press(); await t.pumpAndSettle();
    expect(fake.calls, isEmpty);
  });
  testWidgets('account switch during guest cleanup blocks sign out', (t) async {
    fake.guestPending = Completer<void>(); await show(t);
    await tap(t, l10n.signOut); fake.change(other);
    fake.guestPending!.complete(); await t.pumpAndSettle();
    expect(fake.calls, ['guest']); account();
  });
  testWidgets('deletion disabled during sign out', (t) async {
    fake.guestPending = Completer<void>(); await show(t);
    await tap(t, l10n.signOut);
    expect(action(t, l10n.accountDeletionTitle), isNull);
    fake.guestPending!.complete(); await t.pumpAndSettle();
    expect(fake.calls, ['guest', 'signOut:a', 'welcome']);
  });
  testWidgets('sign out disabled during deletion navigation', (t) async {
    fake.deletionPending = Completer<void>(); await show(t);
    final stale = action(t, l10n.signOut)!;
    await tap(t, l10n.accountDeletionTitle); stale();
    expect(action(t, l10n.signOut), isNull);
    expect(fake.calls, ['deletion']);
    fake.deletionPending!.complete(); await t.pumpAndSettle();
    expect(action(t, l10n.signOut), isNotNull);
  });
  testWidgets('sign out failure shows error and unlocks', (t) async {
    fake.failSignOut = true; await show(t); await tap(t, l10n.signOut);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(fake.calls, ['guest', 'signOut:a']);
    expect(action(t, l10n.signOut), isNotNull);
  });
  testWidgets('stream error hides account actions', (t) async {
    await show(t); fake.events.addError(StateError('test error'));
    await t.pumpAndSettle();
    expect(tile(l10n.signOut), findsNothing);
    expect(tile(l10n.accountDeletionTitle), findsNothing);
    expect(tile(l10n.signIn), findsNothing);
    expect(tile(l10n.createAccount), findsNothing);
  });
  testWidgets('disposal during cleanup prevents further actions', (t) async {
    fake.guestPending = Completer<void>(); await show(t);
    await tap(t, l10n.signOut); await t.pumpWidget(const SizedBox());
    fake.guestPending!.complete(); await t.pumpAndSettle();
    expect(fake.calls, ['guest']); expect(t.takeException(), isNull);
  });
  testWidgets('same frame logout blocks stale deletion callback', (t) async {
    fake.guestPending = Completer<void>();
    await show(t);
    final logout = action(t, l10n.signOut)!;
    final deletion = action(t, l10n.accountDeletionTitle)!;
    logout();
    deletion();
    await t.pumpAndSettle();
    expect(fake.calls, ['guest']);
    fake.guestPending!.complete();
    await t.pumpAndSettle();
    expect(fake.calls, ['guest', 'signOut:a', 'welcome']);
  });

  testWidgets('same frame deletion blocks stale logout callback', (t) async {
    fake.deletionPending = Completer<void>();
    await show(t);
    final logout = action(t, l10n.signOut)!;
    final deletion = action(t, l10n.accountDeletionTitle)!;
    deletion();
    logout();
    await t.pumpAndSettle();
    expect(fake.calls, ['deletion']);
    fake.deletionPending!.complete();
    await t.pumpAndSettle();
    expect(action(t, l10n.signOut), isNotNull);
  });

  testWidgets('A B A during cleanup invalidates old logout', (t) async {
    fake.guestPending = Completer<void>();
    await show(t);
    await tap(t, l10n.signOut);
    fake.change(other);
    fake.change(registered);
    await t.pumpAndSettle();
    fake.guestPending!.complete();
    await t.pumpAndSettle();
    expect(fake.calls, ['guest']);
    expect(action(t, l10n.signOut), isNotNull);
    await tap(t, l10n.signOut);
    expect(fake.calls, ['guest', 'guest', 'signOut:a', 'welcome']);
  });

  testWidgets('old callbacks cannot act after A B A', (t) async {
    await show(t);
    final logout = action(t, l10n.signOut)!;
    final deletion = action(t, l10n.accountDeletionTitle)!;
    fake.change(other);
    fake.change(registered);
    await t.pumpAndSettle();
    logout();
    deletion();
    await t.pumpAndSettle();
    expect(fake.calls, isEmpty);
    await tap(t, l10n.accountDeletionTitle);
    expect(fake.calls, ['deletion']);
  });

  testWidgets('stream error invalidates pending logout even after recovery', (t) async {
    fake.guestPending = Completer<void>();
    await show(t);
    await tap(t, l10n.signOut);
    fake.events.addError(StateError('stream failure'));
    await t.pumpAndSettle();
    expect(tile(l10n.signOut), findsNothing);
    fake.change(registered);
    await t.pumpAndSettle();
    fake.guestPending!.complete();
    await t.pumpAndSettle();
    expect(fake.calls, ['guest']);
    expect(action(t, l10n.signOut), isNotNull);
  });

  testWidgets('removed deletion entry cannot leave parent locked', (t) async {
    fake.deletionPending = Completer<void>();
    await show(t);
    await tap(t, l10n.accountDeletionTitle);
    fake.change(null);
    await t.pumpAndSettle();
    guest();
    expect(action(t, l10n.signIn), isNull);
    fake.deletionPending!.complete();
    await t.pumpAndSettle();
    expect(action(t, l10n.signIn), isNotNull);
    fake.change(other);
    await t.pumpAndSettle();
    account();
    expect(action(t, l10n.accountDeletionTitle), isNotNull);
  });

  testWidgets('collapse during deletion releases parent lock on return', (t) async {
    fake.deletionPending = Completer<void>();
    await show(t);
    await tap(t, l10n.accountDeletionTitle);
    await t.tap(find.text(l10n.account));
    await t.pumpAndSettle();
    fake.deletionPending!.complete();
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.account));
    await t.pumpAndSettle();
    expect(action(t, l10n.signOut), isNotNull);
    expect(action(t, l10n.accountDeletionTitle), isNotNull);
  });
}
