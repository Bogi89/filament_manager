import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/auth/controllers/verify_email_controller.dart';
import 'package:filament_manager_v2/auth/pages/verify_email_dependencies.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/account_deletion_entry_dependencies.dart';

const a = AccountEntrySession('a', isAnonymous: false);
const b = AccountEntrySession('b', isAnonymous: false);

class FakeDependencies implements VerifyEmailDependencies {
  final events = StreamController<AccountEntrySession?>.broadcast(sync: true);
  @override
  AccountEntrySession? currentSession = a;
  final calls = <String>[];
  bool verified = false;
  bool failCheck = false;
  bool failSend = false;
  Completer<bool>? checkPending;
  Completer<void>? sendPending;
  Completer<void>? guestPending;
  Completer<void>? deletionPending;
  void change(AccountEntrySession? session) {
    currentSession = session;
    events.add(session);
  }
  @override
  Stream<AccountEntrySession?> authStateChanges() => events.stream;
  @override
  Future<bool> reloadEmailVerification(String expectedUid) async {
    calls.add('check:$expectedUid');
    if (failCheck) { throw StateError('check'); }
    return checkPending == null ? verified : await checkPending!.future;
  }
  @override
  Future<void> sendVerificationEmail(String expectedUid) async {
    calls.add('send:$expectedUid');
    if (failSend) { throw StateError('send'); }
    await sendPending?.future;
  }
  @override
  Future<void> disableGuestMode() async {
    calls.add('guest');
    await guestPending?.future;
  }
  @override
  Future<void> openDeletion(BuildContext context) async {
    calls.add('delete');
    await deletionPending?.future;
  }
  @override
  void openMainNavigation(BuildContext context) => calls.add('navigate');
}

void main() {
  late FakeDependencies fake;
  late VerifyEmailController controller;
  late int changes;
  late int navigations;
  bool navigate() { navigations++; return true; }
  setUp(() {
    fake = FakeDependencies();
    changes = 0;
    navigations = 0;
    controller = VerifyEmailController(dependencies: fake, onChanged: () => changes++);
  });
  tearDown(() async {
    controller.dispose();
    await fake.events.close();
  });
  test('registered session is available', () {
    expect(controller.sameSession, isTrue);
    expect(controller.busy, isFalse);
  });
  test('missing session blocks actions', () async {
    fake.change(null);
    expect(await controller.resend(), VerifyEmailResult.ignored);
    expect(fake.calls, isEmpty);
  });
  test('anonymous session blocks actions', () async {
    fake.change(const AccountEntrySession('a', isAnonymous: true));
    expect(await controller.check(navigate: navigate), VerifyEmailResult.ignored);
    expect(fake.calls, isEmpty);
  });
  test('account round trip permanently invalidates session', () {
    fake.change(b);
    fake.change(a);
    expect(controller.sameSession, isFalse);
  });
  test('auth stream error invalidates session', () {
    fake.events.addError(StateError('auth'));
    expect(controller.busy, isTrue);
  });
  test('unverified account remains on page', () async {
    expect(await controller.check(navigate: navigate), VerifyEmailResult.notVerified);
    expect(fake.calls, ['check:a']);
    expect(navigations, 0);
    expect(controller.busy, isFalse);
  });
  test('verified account cleans guest mode before navigation', () async {
    fake.verified = true;
    await controller.check(navigate: () {
      expect(fake.calls, ['check:a', 'guest']);
      return navigate();
    });
    expect(navigations, 1);
    expect(controller.action, VerifyEmailAction.navigating);
  });
  test('navigation declined unlocks actions', () async {
    fake.verified = true;
    await controller.check(navigate: () => false);
    expect(controller.busy, isFalse);
  });
  test('check failure unlocks actions', () async {
    fake.failCheck = true;
    expect(await controller.check(navigate: navigate), VerifyEmailResult.checkFailed);
    expect(controller.busy, isFalse);
  });
  test('resend succeeds', () async {
    expect(await controller.resend(), VerifyEmailResult.resent);
    expect(fake.calls, ['send:a']);
    expect(controller.busy, isFalse);
  });
  test('resend failure unlocks actions', () async {
    fake.failSend = true;
    expect(await controller.resend(), VerifyEmailResult.sendFailed);
    expect(controller.busy, isFalse);
  });
  test('pending check blocks duplicate check and resend', () async {
    fake.checkPending = Completer<bool>();
    final pending = controller.check(navigate: navigate);
    expect(controller.action, VerifyEmailAction.checking);
    expect(await controller.check(navigate: navigate), VerifyEmailResult.ignored);
    expect(await controller.resend(), VerifyEmailResult.ignored);
    fake.checkPending!.complete(false);
    await pending;
    expect(fake.calls, ['check:a']);
  });
  test('late verification after account switch is ignored', () async {
    fake.checkPending = Completer<bool>();
    final pending = controller.check(navigate: navigate);
    fake.change(b);
    fake.change(a);
    fake.checkPending!.complete(true);
    expect(await pending, VerifyEmailResult.ignored);
    expect(fake.calls, ['check:a']);
    expect(navigations, 0);
  });
  test('account switch during guest cleanup blocks navigation', () async {
    fake.verified = true;
    fake.guestPending = Completer<void>();
    final pending = controller.check(navigate: navigate);
    await Future<void>.delayed(Duration.zero);
    expect(fake.calls, ['check:a', 'guest']);
    fake.change(b);
    fake.guestPending!.complete();
    await pending;
    expect(navigations, 0);
  });
  test('late resend result after account switch is ignored', () async {
    fake.sendPending = Completer<void>();
    final pending = controller.resend();
    fake.change(b);
    fake.sendPending!.complete();
    expect(await pending, VerifyEmailResult.ignored);
  });
  testWidgets('deletion blocks other actions and duplicate deletion', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox).last);
    fake.deletionPending = Completer<void>();
    final pending = controller.openDeletion(context);
    expect(controller.action, VerifyEmailAction.deleting);
    await controller.openDeletion(context);
    expect(await controller.resend(), VerifyEmailResult.ignored);
    expect(await controller.check(navigate: navigate), VerifyEmailResult.ignored);
    fake.deletionPending!.complete();
    await pending;
    expect(fake.calls, ['delete']);
    expect(controller.busy, isFalse);
  });
  testWidgets('pending check blocks deletion', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox).last);
    fake.checkPending = Completer<bool>();
    final pending = controller.check(navigate: navigate);
    await controller.openDeletion(context);
    fake.checkPending!.complete(false);
    await pending;
    expect(fake.calls, ['check:a']);
  });
  test('disposed controller ignores late verification', () async {
    fake.checkPending = Completer<bool>();
    final pending = controller.check(navigate: navigate);
    controller.dispose();
    final before = changes;
    fake.checkPending!.complete(true);
    expect(await pending, VerifyEmailResult.ignored);
    expect(changes, before);
    expect(navigations, 0);
  });
}
