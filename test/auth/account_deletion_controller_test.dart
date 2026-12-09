import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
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
  bool disposed = false;
  setUp(() {
    disposed = false;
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
  tearDown(() {
    if (!disposed) controller.dispose();
  });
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

  AccountDeletionStatus existingJournal() => AccountDeletionStatus.fromJson({
    'version': 1,
    'uid': 'a',
    'statusKey': List.filled(43, 'A').join(),
    'createdAt': '2026-01-01T00:00:00Z',
    'phase': 'submitted',
  });

  void replaceMethods(Set<DeletionAuthentication> methods) {
    controller.dispose();
    controller = AccountDeletionController(
      uid: 'a',
      methods: methods,
      currentUid: () => uid,
      readJournal: () => journal(),
      submit: ({required authentication, required confirmed, password}) async {
        submissions++;
        return outcome();
      },
      enterRecovery: () async { handoffs++; await handoff(); },
    );
  }

  test('no authentication methods prevents submission', () async {
    replaceMethods({});
    controller.setConfirmed(true);
    expect(controller.canSubmit, isFalse);
    await controller.submit(DeletionAuthentication.google);
    expect(submissions, 0);
    expect(handoffs, 0);
    expect(controller.canLeave, isTrue);
  });

  test('unsupported authentication method prevents submission', () async {
    replaceMethods({DeletionAuthentication.google});
    await start();
    expect(submissions, 0);
    expect(handoffs, 0);
    expect(controller.phase, AccountDeletionUiPhase.idle);
  });

  test('existing journal requires recovery without submission', () async {
    journal = () async => existingJournal();
    await start();
    expect(submissions, 0);
    expect(handoffs, 1);
    expect(controller.phase, AccountDeletionUiPhase.recovery);
    expect(controller.canLeave, isFalse);
  });

  test('authentication failure with a new journal requires recovery', () async {
    outcome = () async {
      journal = () async => existingJournal();
      throw FirebaseAuthException(code: 'wrong-password');
    };
    await start();
    expect(submissions, 1);
    expect(handoffs, 1);
    expect(controller.phase, AccountDeletionUiPhase.recovery);
    expect(controller.canSubmit, isFalse);
  });

  test('authentication failure after session change requires recovery', () async {
    outcome = () async {
      uid = 'b';
      throw FirebaseAuthException(code: 'wrong-password');
    };
    await start();
    expect(handoffs, 1);
    expect(controller.phase, AccountDeletionUiPhase.recovery);
    expect(controller.canLeave, isFalse);
  });

  test('authentication failure with unreadable journal requires recovery', () async {
    outcome = () async {
      journal = () async => throw StateError('read failed');
      throw FirebaseAuthException(code: 'wrong-password');
    };
    await start();
    expect(handoffs, 1);
    expect(controller.phase, AccountDeletionUiPhase.recovery);
    expect(controller.canLeave, isFalse);
  });

  test('disposal during empty journal check prevents submission', () async {
    final reading = Completer<AccountDeletionStatus?>();
    journal = () => reading.future;
    final request = start();
    controller.dispose();
    disposed = true;
    reading.complete(null);
    await request;
    expect(submissions, 0);
    expect(handoffs, 0);
  });

  test('disposal during submission preserves recovery handoff', () async {
    final entered = Completer<void>();
    final result = Completer<AccountDeletionResult>();
    outcome = () { entered.complete(); return result.future; };
    final request = start();
    await entered.future;
    controller.dispose();
    disposed = true;
    result.complete(AccountDeletionResult.pending);
    await request;
    expect(submissions, 1);
    expect(handoffs, 1);
    expect(controller.phase, AccountDeletionUiPhase.recovery);
  });

  test('incomplete handoff blocks navigation and repeated submission', () async {
    final entered = Completer<void>();
    final release = Completer<void>();
    handoff = () { entered.complete(); return release.future; };
    final request = start();
    await entered.future;
    expect(controller.phase, AccountDeletionUiPhase.handingOff);
    expect(controller.canLeave, isFalse);
    expect(controller.canSubmit, isFalse);
    await start();
    expect(submissions, 1);
    expect(handoffs, 1);
    release.complete();
    await request;
    expect(controller.phase, AccountDeletionUiPhase.completed);
  });

  test('confirmation cannot change during submission', () async {
    final result = Completer<AccountDeletionResult>();
    outcome = () => result.future;
    final request = start();
    controller.setConfirmed(true);
    expect(controller.confirmed, isFalse);
    expect(controller.canSubmit, isFalse);
    result.complete(AccountDeletionResult.pending);
    await request;
    expect(submissions, 1);
  });

  test('network auth error with empty journal allows explicit retry', () async {
    outcome = () async => throw FirebaseAuthException(code: 'network-request-failed');
    await start();
    expect(controller.error, AccountDeletionUiError.unavailable);
    expect(controller.canLeave, isTrue);
    expect(controller.confirmed, isFalse);
    expect(handoffs, 0);
    outcome = () async => AccountDeletionResult.completed;
    await controller.submit(DeletionAuthentication.password, password: 'secret');
    expect(submissions, 1);
    await start();
    expect(submissions, 2);
    expect(handoffs, 1);
    expect(controller.phase, AccountDeletionUiPhase.completed);
  });

  test('native Google cancellation permits retry with empty journal', () async {
    outcome = () async => throw GoogleSignInException(
      code: GoogleSignInExceptionCode.canceled,
    );
    controller.setConfirmed(true);
    await controller.submit(DeletionAuthentication.google);
    expect(controller.error, AccountDeletionUiError.cancelled);
    expect(controller.canLeave, isTrue);
    expect(controller.confirmed, isFalse);
    expect(handoffs, 0);
    expect(submissions, 1);
  });
}
