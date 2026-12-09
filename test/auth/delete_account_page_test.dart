import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:filament_manager_v2/auth/controllers/account_deletion_controller.dart';
import 'package:filament_manager_v2/auth/pages/delete_account_page.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/services/account_deletion_dependencies.dart';
import 'package:filament_manager_v2/services/account_deletion_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Harness {
  String? uid = 'a';
  int submissions = 0;
  int handoffs = 0;
  String? password;
  DeletionAuthentication? method;
  Future<AccountDeletionResult> Function() outcome =
      () async => AccountDeletionResult.completed;
  Future<void> Function() handoff = () async {};
  late AppLocalizations l10n;

  Future<void> open(WidgetTester tester, {
    String language = 'en',
    Set<DeletionAuthentication> methods = const {
      DeletionAuthentication.password, DeletionAuthentication.google,
    },
    bool noAccount = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(900, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: Builder(builder: (context) {
        l10n = AppLocalizations.of(context)!;
        return TextButton(onPressed: () {
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) =>
            DeleteAccountPage(createController: () {
              if (noAccount) throw StateError('No account');
              return AccountDeletionController(
                uid: 'a', methods: methods, currentUid: () => uid,
                readJournal: () async => null,
                submit: ({required authentication, required confirmed, password}) {
                  expect(confirmed, isTrue);
                  submissions++;
                  method = authentication;
                  this.password = password;
                  return outcome();
                },
                enterRecovery: () { handoffs++; return handoff(); },
              );
            }),
          ));
        }, child: const Text('Open deletion'));
      })),
    ));
    await tester.tap(find.text('Open deletion'));
    await tester.pumpAndSettle();
  }

  Finder get field => find.byKey(const ValueKey('deletionPassword'));
  Finder get checkbox => find.byType(CheckboxListTile);
  Finder get button => find.widgetWithText(FilledButton, l10n.accountDeletionSubmit);
  bool enabled(WidgetTester tester) => tester.widget<FilledButton>(button).onPressed != null;
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
  }
  Future<void> prepare(WidgetTester tester, {bool google = false}) async {
    if (!google) await tester.enterText(field, 'test-secret');
    await tap(tester, checkbox);
    expect(enabled(tester), isTrue);
  }
  Future<void> submit(WidgetTester tester) => tap(tester, button);
  void locked(WidgetTester tester) {
    expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isFalse);
    expect(enabled(tester), isFalse);
    expect(tester.widget<CheckboxListTile>(checkbox).onChanged, isNull);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, l10n.accountDeletionCancel)).onPressed, isNull);
  }
}

void main() {
  late _Harness h;
  setUp(() => h = _Harness());

  for (final language in ['de', 'en']) {
    testWidgets('page displays localized deletion and retention notices ($language)', (tester) async {
      await h.open(tester, language: language);
      for (final message in [h.l10n.accountDeletionTitle, h.l10n.accountDeletionHeading,
        h.l10n.accountDeletionIrreversible, h.l10n.accountDeletionDataAccount,
        h.l10n.accountDeletionDataInventory, h.l10n.accountDeletionDataJobs,
        h.l10n.accountDeletionRetention, h.l10n.accountDeletionPremiumNotice]) {
        expect(find.text(message), findsOneWidget);
      }
      expect(h.enabled(tester), isFalse);
    });
  }
  testWidgets('missing account permits cancellation without submission', (tester) async {
    await h.open(tester, noAccount: true);
    expect(find.text(h.l10n.accountDeletionNoAccount), findsOneWidget);
    expect(h.button, findsNothing);
    await h.tap(tester, find.text(h.l10n.accountDeletionCancel));
    await tester.pumpAndSettle();
    expect(find.byType(DeleteAccountPage), findsNothing);
    expect(h.submissions, 0);
  });
  testWidgets('no supported method prevents submission', (tester) async {
    await h.open(tester, methods: {});
    expect(find.text(h.l10n.accountDeletionNoMethod), findsOneWidget);
    await h.tap(tester, h.checkbox);
    expect(h.enabled(tester), isFalse);
  });
  testWidgets('password and explicit confirmation are both required', (tester) async {
    await h.open(tester, methods: {DeletionAuthentication.password});
    await h.tap(tester, h.checkbox);
    expect(h.enabled(tester), isFalse);
    await tester.enterText(h.field, 'test-secret');
    await tester.pump();
    expect(h.enabled(tester), isTrue);
    await h.tap(tester, h.checkbox);
    expect(h.enabled(tester), isFalse);
    expect(h.submissions, 0);
  });
  testWidgets('switching methods clears password and Google forwards none', (tester) async {
    await h.open(tester);
    await tester.enterText(h.field, 'test-secret');
    await h.tap(tester, find.text(h.l10n.accountDeletionGoogleMethod));
    expect(h.field, findsNothing);
    await h.tap(tester, find.text(h.l10n.accountDeletionPasswordMethod));
    expect(tester.widget<TextField>(h.field).controller!.text, isEmpty);
    await h.tap(tester, find.text(h.l10n.accountDeletionGoogleMethod));
    await h.prepare(tester, google: true);
    await h.submit(tester);
    await tester.pumpAndSettle();
    expect(h.method, DeletionAuthentication.google);
    expect(h.password, isNull);
    expect(h.submissions, 1);
  });
  testWidgets('busy page clears password and blocks duplicate submission and back', (tester) async {
    final pending = Completer<AccountDeletionResult>();
    h.outcome = () => pending.future;
    await h.open(tester);
    await h.prepare(tester);
    final submit = tester.widget<FilledButton>(h.button).onPressed!;
    await h.submit(tester);
    submit();
    await tester.pump();
    expect(h.submissions, 1);
    expect(h.password, 'test-secret');
    expect(tester.widget<TextField>(h.field).controller!.text, isEmpty);
    expect(tester.widget<TextField>(h.field).enabled, isFalse);
    expect(find.text(h.l10n.accountDeletionProcessing), findsOneWidget);
    h.locked(tester);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(DeleteAccountPage), findsOneWidget);
    pending.complete(AccountDeletionResult.completed);
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.accountDeletionCompleted), findsOneWidget);
    expect(h.handoffs, 1);
    h.locked(tester);
  });
  testWidgets('wrong password restores editable form without exposing input', (tester) async {
    h.outcome = () async => throw FirebaseAuthException(code: 'wrong-password', message: 'test-secret');
    await h.open(tester);
    await h.prepare(tester);
    await h.submit(tester);
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.accountDeletionErrorAuthentication), findsOneWidget);
    expect(find.text('test-secret'), findsNothing);
    expect(tester.widget<TextField>(h.field).controller!.text, isEmpty);
    expect(tester.widget<CheckboxListTile>(h.checkbox).value, isFalse);
    expect(h.enabled(tester), isFalse);
    expect(h.handoffs, 0);
    expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isTrue);
  });
  testWidgets('Google cancellation restores editable form', (tester) async {
    h.outcome = () async => throw FirebaseAuthException(code: 'popup-closed-by-user');
    await h.open(tester, methods: {DeletionAuthentication.google});
    expect(h.field, findsNothing);
    await h.prepare(tester, google: true);
    await h.submit(tester);
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.accountDeletionErrorCancelled), findsOneWidget);
    expect(h.handoffs, 0);
    expect(h.enabled(tester), isFalse);
    expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isTrue);
  });
  testWidgets('session change prevents service submission', (tester) async {
    await h.open(tester);
    await h.prepare(tester);
    h.uid = 'b';
    await h.submit(tester);
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.accountDeletionErrorSession), findsOneWidget);
    expect(h.submissions, 0);
  });
  testWidgets('pending result stays locked through handoff and recovery', (tester) async {
    final transition = Completer<void>();
    h.outcome = () async => AccountDeletionResult.pending;
    h.handoff = () => transition.future;
    await h.open(tester);
    await h.prepare(tester);
    await h.submit(tester);
    await tester.pump();
    expect(find.text(h.l10n.accountDeletionHandoff), findsOneWidget);
    h.locked(tester);
    transition.complete();
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.accountDeletionRecovery), findsOneWidget);
    expect(find.text(h.l10n.accountDeletionCompleted), findsNothing);
    h.locked(tester);
  });
  testWidgets('unknown service failure enters recovery without success message', (tester) async {
    h.outcome = () async => throw StateError('uncertain');
    await h.open(tester);
    await h.prepare(tester);
    await h.submit(tester);
    await tester.pumpAndSettle();
    expect(h.handoffs, 1);
    expect(find.text(h.l10n.accountDeletionRecovery), findsOneWidget);
    expect(find.text(h.l10n.accountDeletionCompleted), findsNothing);
    h.locked(tester);
  });
  testWidgets('failed handoff displays recovery error and remains locked', (tester) async {
    h.handoff = () async => throw StateError('handoff failed');
    await h.open(tester);
    await h.prepare(tester);
    await h.submit(tester);
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.accountDeletionErrorRecovery), findsOneWidget);
    expect(find.text(h.l10n.accountDeletionCompleted), findsNothing);
    h.locked(tester);
  });
  testWidgets('page disposal during request still hands off without UI exception', (tester) async {
    final pending = Completer<AccountDeletionResult>();
    h.outcome = () => pending.future;
    await h.open(tester);
    await h.prepare(tester);
    await h.submit(tester);
    expect(h.submissions, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    pending.complete(AccountDeletionResult.pending);
    await tester.pumpAndSettle();
    expect(h.handoffs, 1);
    expect(tester.takeException(), isNull);
  });
}
