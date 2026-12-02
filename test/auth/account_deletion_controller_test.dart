import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/auth/controllers/account_deletion_controller.dart';
import 'package:filament_manager_v2/services/account_deletion_dependencies.dart';
import 'package:filament_manager_v2/services/account_deletion_service.dart';
import 'package:filament_manager_v2/services/account_deletion_status_service.dart';

void main() {
  late AccountDeletionController controller;
  late String? uid;
  late int submissions;
  late int handoffs;
  late Future<AccountDeletionResult> Function() outcome;
  late Future<AccountDeletionStatus?> Function() journal;
  late Future<void> Function() handoff;
  late String? receivedPassword;
  setUp(() {
    uid = 'a'; submissions = 0; handoffs = 0;
    receivedPassword = null;
    outcome = () async => AccountDeletionResult.completed;
    journal = () async => null;
    handoff = () async {};
    controller = AccountDeletionController(
      uid: 'a', methods: {DeletionAuthentication.password, DeletionAuthentication.google},
      currentUid: () => uid, readJournal: () => journal(),
      submit: ({required authentication, required confirmed, password}) {
        expect(confirmed, isTrue);
        submissions++; receivedPassword = password;
        return outcome();
      },
      enterRecovery: () { handoffs++; return handoff(); },
    );
  });
  tearDown(() => controller.dispose());
  Future<void> start() {
    controller.setConfirmed(true);
    return controller.submit(DeletionAuthentication.password, password: 'secret');
  }
  test('requires confirmation and nonempty password', () async {
    await controller.submit(DeletionAuthentication.password, password: 'secret');
    controller.setConfirmed(true);
    await controller.submit(DeletionAuthentication.password);
    expect(submissions, 0);
  });
  test('completed deletion hands off to gate', () async {
    await start();
    expect(submissions, 1); expect(handoffs, 1);
    expect(controller.phase, AccountDeletionUiPhase.completed);
    expect(controller.canLeave, isFalse);
  });
  test('pending deletion hands off without resubmitting', () async {
    outcome = () async => AccountDeletionResult.pending;
    await start(); await start();
    expect(submissions, 1); expect(handoffs, 1);
    expect(controller.phase, AccountDeletionUiPhase.recovery);
  });
  test('parallel requests are ignored', () async {
    final pending = Completer<AccountDeletionResult>();
    outcome = () => pending.future;
    final first = start();
    expect(controller.canLeave, isFalse);
    await start();
    pending.complete(AccountDeletionResult.pending);
    await first;
    expect(submissions, 1);
  });
  test('wrong password permits retry only with empty journal', () async {
    outcome = () async => throw FirebaseAuthException(code: 'wrong-password');
    await start();
    expect(controller.error, AccountDeletionUiError.authentication);
    expect(controller.canLeave, isTrue);
    expect(controller.confirmed, isFalse);
    expect(handoffs, 0);
  });
  test('popup cancellation permits retry', () async {
    outcome = () async => throw FirebaseAuthException(code: 'popup-closed-by-user');
    await start();
    expect(controller.error, AccountDeletionUiError.cancelled);
    expect(handoffs, 0);
  });
  test('unreadable journal prevents submission', () async {
    journal = () async => throw StateError('read failed');
    await start();
    expect(submissions, 0); expect(handoffs, 1);
  });
  test('unknown service failure requires recovery', () async {
    outcome = () async => throw StateError('uncertain');
    await start();
    expect(handoffs, 1); expect(controller.canLeave, isFalse);
  });
  test('changed session prevents submission', () async {
    uid = 'b'; await start();
    expect(submissions, 0);
    expect(controller.error, AccountDeletionUiError.sessionChanged);
  });
  test('failed handoff remains blocked', () async {
    handoff = () async => throw StateError('retirement failed');
    await start(); await start();
    expect(controller.phase, AccountDeletionUiPhase.blocked);
    expect(controller.canLeave, isFalse); expect(submissions, 1);
  });
  test('google never forwards a password', () async {
    controller.setConfirmed(true);
    await controller.submit(DeletionAuthentication.google, password: 'unused');
    expect(receivedPassword, isNull); expect(submissions, 1);
  });
}
