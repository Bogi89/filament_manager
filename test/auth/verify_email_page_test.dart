import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/auth/pages/verify_email_page.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';

import 'verify_email_controller_test.dart' show FakeDependencies, a, b;

void main() {
  late FakeDependencies fake;
  late AppLocalizations l10n;

  setUp(() { fake = FakeDependencies(); });
  tearDown(() async { await fake.events.close(); });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: VerifyEmailPage(dependencies: fake),
    ));
    await tester.pumpAndSettle();
    l10n = AppLocalizations.of(tester.element(find.byType(VerifyEmailPage)))!;
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pump();
  }

  testWidgets('registered user can open deletion', (tester) async {
    await show(tester);
    await tap(tester, l10n.accountDeletionTitle);
    await tester.pumpAndSettle();
    expect(fake.calls, ['delete']);
  });
  testWidgets('guest has no deletion entry', (tester) async {
    fake.currentSession = null;
    await show(tester);
    expect(find.text(l10n.accountDeletionTitle), findsNothing);
  });
  testWidgets('anonymous user has no deletion entry', (tester) async {
    fake.currentSession = const AccountEntrySession('a', isAnonymous: true);
    await show(tester);
    expect(find.text(l10n.accountDeletionTitle), findsNothing);
  });
  testWidgets('unverified result shows feedback', (tester) async {
    await show(tester);
    await tap(tester, l10n.verifyEmailCheckAgain);
    await tester.pumpAndSettle();
    expect(find.text(l10n.verifyEmailNotVerified), findsOneWidget);
    expect(fake.calls, ['check:a']);
  });
  testWidgets('verified result clears guest mode before navigation', (tester) async {
    fake.verified = true;
    await show(tester);
    await tap(tester, l10n.verifyEmailCheckAgain);
    await tester.pumpAndSettle();
    expect(fake.calls, ['check:a', 'guest', 'navigate']);
  });
  testWidgets('check failure shows localized feedback', (tester) async {
    fake.failCheck = true;
    await show(tester);
    await tap(tester, l10n.verifyEmailCheckAgain);
    await tester.pumpAndSettle();
    expect(find.text(l10n.verifyEmailCheckFailed), findsOneWidget);
  });
  testWidgets('resend shows localized feedback', (tester) async {
    await show(tester);
    await tap(tester, l10n.verifyEmailResend);
    await tester.pumpAndSettle();
    expect(find.text(l10n.verifyEmailResent), findsOneWidget);
    expect(fake.calls, ['send:a']);
  });
  testWidgets('resend failure shows localized feedback', (tester) async {
    fake.failSend = true;
    await show(tester);
    await tap(tester, l10n.verifyEmailResend);
    await tester.pumpAndSettle();
    expect(find.text(l10n.verifyEmailSendFailed), findsOneWidget);
  });
  testWidgets('pending check disables deletion and resend', (tester) async {
    fake.checkPending = Completer<bool>();
    await show(tester);
    await tap(tester, l10n.verifyEmailCheckAgain);
    expect(tester.widget<TextButton>(find.byWidgetPredicate((widget) => widget is TextButton)).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(find.byWidgetPredicate((widget) => widget is OutlinedButton)).onPressed, isNull);
    fake.checkPending!.complete(false);
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(find.byWidgetPredicate((widget) => widget is TextButton)).onPressed, isNotNull);
  });
  testWidgets('pending deletion disables verification actions', (tester) async {
    fake.deletionPending = Completer<void>();
    await show(tester);
    await tap(tester, l10n.accountDeletionTitle);
    expect(tester.widget<FilledButton>(find.byWidgetPredicate((widget) => widget is FilledButton)).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(find.byWidgetPredicate((widget) => widget is OutlinedButton)).onPressed, isNull);
    fake.deletionPending!.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byWidgetPredicate((widget) => widget is FilledButton)).onPressed, isNotNull);
  });
  testWidgets('account round trip prevents late navigation', (tester) async {
    fake.checkPending = Completer<bool>();
    await show(tester);
    await tap(tester, l10n.verifyEmailCheckAgain);
    fake.change(b);
    fake.change(a);
    fake.checkPending!.complete(true);
    await tester.pumpAndSettle();
    expect(fake.calls, ['check:a']);
    expect(tester.widget<FilledButton>(find.byWidgetPredicate((widget) => widget is FilledButton)).onPressed, isNull);
  });
  testWidgets('disposal prevents late navigation', (tester) async {
    fake.checkPending = Completer<bool>();
    await show(tester);
    await tap(tester, l10n.verifyEmailCheckAgain);
    await tester.pumpWidget(const SizedBox.shrink());
    fake.checkPending!.complete(true);
    await tester.pumpAndSettle();
    expect(fake.calls, ['check:a']);
    expect(tester.takeException(), isNull);
  });
}
