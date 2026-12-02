import 'dart:async';

import 'package:filament_manager_v2/auth/services/account_deletion_transition_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('initial state permits normal operation', () {
    final service = AccountDeletionTransitionService(retire: () async {});
    expect(service.phase, AccountDeletionTransitionPhase.idle);
    expect(service.blocksNormalOperation, isFalse);
  });

  test('blocks immediately and waits for retirement', () async {
    final retirement = Completer<void>();
    final service = AccountDeletionTransitionService(
      retire: () => retirement.future,
    );
    final transition = service.enterRecovery();
    expect(service.blocksNormalOperation, isTrue);
    expect(service.phase, AccountDeletionTransitionPhase.retiring);
    retirement.complete();
    await transition;
    expect(service.phase, AccountDeletionTransitionPhase.ready);
    expect(service.blocksNormalOperation, isTrue);
  });

  test('concurrent and subsequent requests share one transition', () async {
    final retirement = Completer<void>();
    var calls = 0;
    final service = AccountDeletionTransitionService(retire: () {
      calls++;
      return retirement.future;
    });
    final first = service.enterRecovery();
    expect(service.enterRecovery(), same(first));
    retirement.complete();
    await first;
    expect(service.enterRecovery(), same(first));
    expect(calls, 1);
  });

  test('asynchronous failure remains blocked and cannot retry', () async {
    final retirement = Completer<void>();
    var calls = 0;
    final service = AccountDeletionTransitionService(retire: () {
      calls++;
      return retirement.future;
    });
    final first = service.enterRecovery();
    final error = StateError('retirement failed');
    final assertion = expectLater(first, throwsA(same(error)));
    retirement.completeError(error);
    await assertion;
    expect(service.phase, AccountDeletionTransitionPhase.failed);
    expect(service.blocksNormalOperation, isTrue);
    expect(service.enterRecovery(), same(first));
    await expectLater(service.enterRecovery(), throwsA(same(error)));
    expect(calls, 1);
  });

  test('synchronous retirement failure also remains blocked', () async {
    final service = AccountDeletionTransitionService(retire: () {
      throw StateError('cannot retire');
    });
    await expectLater(service.enterRecovery(), throwsStateError);
    expect(service.phase, AccountDeletionTransitionPhase.failed);
    expect(service.blocksNormalOperation, isTrue);
  });

  test('reentrant request shares the published future', () async {
    late AccountDeletionTransitionService service;
    Future<void>? nested;
    service = AccountDeletionTransitionService(retire: () async {
      nested = service.enterRecovery();
    });
    final first = service.enterRecovery();
    await first;
    expect(nested, same(first));
    expect(service.phase, AccountDeletionTransitionPhase.ready);
  });
}
