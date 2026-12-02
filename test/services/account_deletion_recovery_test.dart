import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/services/account_deletion_recovery_service.dart';
import 'package:filament_manager_v2/services/account_deletion_status_service.dart';
import 'package:filament_manager_v2/services/account_deletion_dependencies.dart';
import 'account_deletion_service_test.dart' show MemoryStore;

class RecoveryFake implements AccountDeletionRecoveryDependencies {
  @override
  String? currentUid = 'a';
  bool completed = false;
  bool unknown = false;
  String? submittedKey;
  bool changeAccount = false;
  bool cleanupFails = false;
  bool statusFails = false;
  final calls = <String>[];
  @override
  Future<void> waitForAuth() async { calls.add('auth'); }
  @override
  Future<DeletionBackendStatus> getStatus(String uid, String statusKey) async {
    calls.add('status:$uid');
    if (statusFails) throw StateError('offline');
    return completed ? DeletionBackendStatus.completed : unknown ? DeletionBackendStatus.unknown : DeletionBackendStatus.pending;
  }
  @override
  Future<void> reauthenticate(String uid, DeletionAuthentication method, {String? password}) async {
    if (changeAccount) currentUid = 'b';
  }
  @override
  Future<bool> submit(String uid, String statusKey) async {
    submittedKey = statusKey;
    return true;
  }
  @override
  Future<void> signOut(String uid) async { calls.add('signout:$uid'); currentUid = null; }
  @override
  Future<void> clearBackups(String uid) async {
    calls.add('cleanup:$uid');
    if (cleanupFails) throw StateError('cleanup failed');
  }
}

void main() {
  late AccountDeletionStatusService journal;
  late RecoveryFake fake;
  late AccountDeletionRecoveryService recovery;
  setUp(() {
    journal = AccountDeletionStatusService(store: MemoryStore());
    fake = RecoveryFake();
    recovery = AccountDeletionRecoveryService(journal: journal, dependencies: fake);
  });
  Future<AccountDeletionStatus> submitted() async {
    final s = await journal.prepare('a');
    return journal.markSubmitted(s.uid, s.statusKey);
  }
  Future<AccountDeletionStatus> confirmed() async {
    final s = await submitted();
    return journal.markConfirmed(s.uid, s.statusKey);
  }
  test('no journal permits startup', () async {
    expect(await recovery.recover(), AccountDeletionRecoveryResult.ready);
    expect(fake.calls, ['auth']);
  });
  test('prepared journal can be cancelled without server call', () async {
    await journal.prepare('a');
    expect(await recovery.recover(), AccountDeletionRecoveryResult.ready);
    expect(await journal.read(), isNull);
    expect(fake.calls, ['auth']);
  });
  test('submitted unconfirmed remains blocked', () async {
    await submitted();
    expect(await recovery.recover(), AccountDeletionRecoveryResult.pending);
    expect((await journal.read())?.phase, AccountDeletionPhase.submitted);
    expect(fake.calls, ['auth', 'status:a']);
  });
  test('offline preserves submitted journal', () async {
    await submitted(); fake.statusFails = true;
    await expectLater(recovery.recover(), throwsStateError);
    expect((await journal.read())?.phase, AccountDeletionPhase.submitted);
  });
  test('completed status permits scoped cleanup after signout', () async {
    await submitted(); fake.completed = true;
    expect(await recovery.recover(), AccountDeletionRecoveryResult.ready);
    expect(fake.calls, ['auth', 'status:a', 'signout:a', 'cleanup:a']);
    expect(await journal.read(), isNull);
  });
  test('confirmed journal recovers with no Firebase user', () async {
    await confirmed(); fake.currentUid = null;
    expect(await recovery.recover(), AccountDeletionRecoveryResult.ready);
    expect(fake.calls, ['auth', 'signout:a', 'cleanup:a']);
  });
  test('different account is not signed out or cleaned', () async {
    await confirmed(); fake.currentUid = 'b';
    expect(await recovery.recover(), AccountDeletionRecoveryResult.differentAccount);
    expect(fake.calls, ['auth']);
    expect(fake.currentUid, 'b');
  });
  test('cleanup failure retains confirmed phase and permits retry', () async {
    await confirmed(); fake.cleanupFails = true;
    await expectLater(recovery.recover(), throwsStateError);
    expect((await journal.read())?.phase, AccountDeletionPhase.confirmed);
    fake.cleanupFails = false;
    expect(await recovery.recover(), AccountDeletionRecoveryResult.ready);
  });
  test('cleaned journal is removed without repeating cleanup', () async {
    final s = await confirmed(); await journal.markCleaned(s.uid, s.statusKey);
    expect(await recovery.recover(), AccountDeletionRecoveryResult.ready);
    expect(fake.calls, ['auth']);
    expect(await journal.read(), isNull);
  });
  test('unknown requires explicit authentication', () async {
    await submitted(); fake.unknown = true;
    expect(await recovery.recover(), AccountDeletionRecoveryResult.authenticationRequired);
    expect(fake.submittedKey, isNull);
  });
  test('authenticated retry uses original key', () async {
    final s = await submitted(); fake.unknown = true;
    expect(await recovery.recover(authentication: DeletionAuthentication.google), AccountDeletionRecoveryResult.ready);
    expect(fake.submittedKey, s.statusKey);
  });
  test('account change during authentication prevents retry', () async {
    await submitted(); fake.unknown = true; fake.changeAccount = true;
    await expectLater(recovery.recover(authentication: DeletionAuthentication.google), throwsStateError);
    expect(fake.submittedKey, isNull);
  });
  test('unknown without account never submits', () async {
    await submitted(); fake.unknown = true; fake.currentUid = null;
    expect(await recovery.recover(authentication: DeletionAuthentication.google), AccountDeletionRecoveryResult.pending);
    expect(fake.submittedKey, isNull);
  });
  test('parallel recovery rejected', () async {
    final first = recovery.recover();
    await expectLater(recovery.recover(), throwsStateError);
    expect(await first, AccountDeletionRecoveryResult.ready);
  });
}
