import 'dart:async';

import 'package:filament_manager_v2/auth/widgets/account_deletion/account_deletion_entry.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const registered = AccountEntrySession('a', isAnonymous: false);
const anonymous = AccountEntrySession('a', isAnonymous: true);
const other = AccountEntrySession('b', isAnonymous: false);

class FakeEntryDependencies implements AccountDeletionEntryDependencies {
  final events = StreamController<AccountEntrySession?>.broadcast();
  @override
  AccountEntrySession? currentSession = registered;
  int opens = 0;
  bool failOpen = false;
  Completer<void>? pending;
  @override
  Stream<AccountEntrySession?> authStateChanges() => events.stream;
  void change(AccountEntrySession? session) {
    currentSession = session;
    events.add(session);
  }
  @override
  Future<void> openDeletion(BuildContext context) async {
    opens++;
    if (failOpen) {
      throw StateError('internal navigation failure');
    }
    await pending?.future;
  }
}

void main() {
  late FakeEntryDependencies fake;
  late List<bool> routeChanges;
  final button = find.byType(TextButton);
  setUp(() {
    fake = FakeEntryDependencies();
    routeChanges = [];
  });
  tearDown(() async { await fake.events.close(); });

  Future<void> show(WidgetTester tester, {bool enabled = true,
      Locale locale = const Locale('en'),
      AccountDeletionEntryStyle style = AccountDeletionEntryStyle.button}) async {
    await tester.pumpWidget(MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: AccountDeletionEntry(dependencies: fake,
        enabled: enabled, style: style, onRouteChanged: routeChanges.add)),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('guest has no entry', (tester) async {
    fake.currentSession = null;
    await show(tester);
    expect(button, findsNothing);
  });
  testWidgets('anonymous user has no entry', (tester) async {
    fake.currentSession = anonymous;
    await show(tester);
    expect(button, findsNothing);
  });
  testWidgets('registered user has entry', (tester) async {
    await show(tester);
    expect(find.text('Delete account'), findsOneWidget);
  });
  testWidgets('sign out hides entry', (tester) async {
    await show(tester);
    fake.change(null);
    await tester.pumpAndSettle();
    expect(button, findsNothing);
  });
  testWidgets('account change refreshes entry', (tester) async {
    await show(tester);
    fake.change(other);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    expect(fake.opens, 1);
  });
  testWidgets('stale UID blocks navigation', (tester) async {
    await show(tester);
    fake.currentSession = other;
    await tester.tap(button);
    await tester.pump();
    expect(fake.opens, 0);
  });
  testWidgets('disabled entry blocks navigation', (tester) async {
    await show(tester, enabled: false);
    expect(tester.widget<TextButton>(button).onPressed, isNull);
    expect(fake.opens, 0);
  });
  testWidgets('duplicate invocation opens once', (tester) async {
    fake.pending = Completer<void>();
    await show(tester);
    final press = tester.widget<TextButton>(button).onPressed!;
    press(); press();
    await tester.pump();
    expect(fake.opens, 1);
    fake.pending!.complete();
    await tester.pump();
  });
  testWidgets('closing route enables entry again', (tester) async {
    fake.pending = Completer<void>();
    await show(tester);
    await tester.tap(button);
    await tester.pump();
    expect(tester.widget<TextButton>(button).onPressed, isNull);
    fake.pending!.complete();
    await tester.pump();
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
  });
  testWidgets('opening reports true', (tester) async {
    fake.pending = Completer<void>();
    await show(tester);
    await tester.tap(button);
    await tester.pump();
    expect(routeChanges, [true]);
    fake.pending!.complete();
    await tester.pump();
  });
  testWidgets('closing reports false', (tester) async {
    await show(tester);
    await tester.tap(button);
    await tester.pump();
    expect(routeChanges, [true, false]);
  });
  testWidgets('disposal during navigation is safe', (tester) async {
    fake.pending = Completer<void>();
    await show(tester);
    await tester.tap(button);
    await tester.pumpWidget(const SizedBox());
    fake.pending!.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(routeChanges, [true]);
  });
  testWidgets('auth stream error hides entry', (tester) async {
    await show(tester);
    fake.events.addError(StateError('test error'));
    await tester.pumpAndSettle();
    expect(button, findsNothing);
  });
  testWidgets('list tile opens deletion', (tester) async {
    await show(tester, style: AccountDeletionEntryStyle.listTile);
    expect(button, findsNothing);
    await tester.tap(find.byType(ListTile));
    await tester.pump();
    expect(fake.opens, 1);
  });
  testWidgets('button opens deletion', (tester) async {
    await show(tester);
    await tester.tap(button);
    await tester.pump();
    expect(fake.opens, 1);
  });
  testWidgets('navigation failure releases lock and allows retry', (tester) async {
    fake.failOpen = true;
    await show(tester);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('The account deletion page could not be opened. Please try again.'), findsOneWidget);
    expect(find.textContaining('internal navigation failure'), findsNothing);
    expect(routeChanges, [true, false]);
    expect(tester.takeException(), isNull);
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
    fake.failOpen = false;
    await tester.tap(button);
    await tester.pump();
    expect(fake.opens, 2);
    expect(routeChanges, [true, false, true, false]);
  });
  testWidgets('list tile failure displays German message', (tester) async {
    fake.failOpen = true;
    await show(tester, locale: const Locale('de'),
        style: AccountDeletionEntryStyle.listTile);
    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();
    expect(find.text('Die Kontolöschungsseite konnte nicht geöffnet werden. Bitte versuche es erneut.'), findsOneWidget);
    expect(tester.widget<ListTile>(find.byType(ListTile)).onTap, isNotNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('late navigation failure after disposal is safe', (tester) async {
    fake.pending = Completer<void>();
    await show(tester);
    await tester.tap(button);
    await tester.pumpWidget(const SizedBox());
    fake.pending!.completeError(StateError('late failure'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(routeChanges, [true]);
  });
  testWidgets('late failure after account change shows no stale message', (tester) async {
    fake.pending = Completer<void>();
    await show(tester);
    await tester.tap(button);
    await tester.pump();
    fake.change(other);
    await tester.pumpAndSettle();
    fake.pending!.completeError(StateError('late failure'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.takeException(), isNull);
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
  });
}
