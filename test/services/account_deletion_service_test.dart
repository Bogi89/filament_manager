import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/services/account_deletion_dependencies.dart';
import 'package:filament_manager_v2/services/account_deletion_service.dart';
import 'package:filament_manager_v2/services/account_deletion_status_service.dart';

class MemoryStore implements AccountDeletionStatusStore {
  String? value;
  @override
  Future<String?> getString(String key) async => value;
  @override
  Future<void> setString(String key, String value) async => this.value = value;
  @override
  Future<void> remove(String key) async => value = null;
}

class FakeDependencies implements AccountDeletionDependencies {
  FakeDependencies(this.journal);
  final AccountDeletionStatusService journal;
  final calls = <String>[];
  @override
  String? currentUid = 'user-a';
  bool authFails = false;
  bool submitFails = false;
  bool serverCompleted = false;
  bool cleanupFails = false;
  @override
  Future<void> reauthenticate(String uid, DeletionAuthentication method,
      {String? password}) async {
    calls.add('auth');
    if (authFails) throw StateError('Authentication failed');
  }
  @override
  Future<void> prepare(String uid) async { calls.add('prepare'); }
  @override
  Future<void> cancel(String uid) async { calls.add('cancel'); }
  @override
  Future<bool> submit(String uid, String statusKey) async {
    calls.add('submit');
    final status = await journal.read();
    expect(status?.phase, AccountDeletionPhase.submitted);
    expect(status?.statusKey, statusKey);
    expect(status?.uid, uid);
    if (submitFails) throw StateError('Transport failure');
    return serverCompleted;
  }
  @override
  Future<bool> isCompleted(String uid, String statusKey) async {
    calls.add('status');
    return serverCompleted;
  }
  @override
  Future<void> signOut(String uid) async {
    calls.add('signOut');
    currentUid = null;
  }
  @override
  Future<void> complete(String uid) async {
    calls.add('cleanup');
    expect(currentUid, isNull);
    expect((await journal.read())?.phase, AccountDeletionPhase.confirmed);
    if (cleanupFails) throw StateError('Local cleanup failed');
  }
}

void main() {
  late AccountDeletionStatusService journal;
  late FakeDependencies dependencies;
  late AccountDeletionService service;
  setUp(() {
    journal = AccountDeletionStatusService(store: MemoryStore());
    dependencies = FakeDependencies(journal);
    service = AccountDeletionService(dependencies: dependencies, journal: journal);
  });
  Future<AccountDeletionResult> start({bool confirmed = true}) =>
      service.deleteAccount(authentication: DeletionAuthentication.password,
        confirmed: confirmed, password: 'test-password');

  test('requires explicit confirmation', () async {
    await expectLater(start(confirmed: false), throwsArgumentError);
    expect(dependencies.calls, isEmpty);
  });
  test('requires signed-in user', () async {
    dependencies.currentUid = null;
    await expectLater(start(), throwsStateError);
    expect(dependencies.calls, isEmpty);
  });
  test('authentication failure never submits', () async {
    dependencies.authFails = true;
    await expectLater(start(), throwsStateError);
    expect(dependencies.calls, ['auth']);
    expect(await journal.read(), isNull);
  });
  test('confirmed deletion signs out before cleanup', () async {
    dependencies.serverCompleted = true;
    expect(await start(), AccountDeletionResult.completed);
    expect(dependencies.calls, ['auth', 'prepare', 'submit', 'signOut', 'cleanup']);
    expect(await journal.read(), isNull);
  });
  test('transport failure retains journal and lock', () async {
    dependencies.submitFails = true;
    expect(await start(), AccountDeletionResult.pending);
    expect((await journal.read())?.phase, AccountDeletionPhase.submitted);
    expect(dependencies.calls, ['auth', 'prepare', 'submit', 'status']);
  });
  test('status recovery after lost response does not resubmit', () async {
    dependencies.submitFails = true;
    await start();
    dependencies.serverCompleted = true;
    expect(await service.checkPendingDeletion(), AccountDeletionResult.completed);
    expect(dependencies.calls.where((c) => c == 'submit').length, 1);
    expect(await journal.read(), isNull);
  });
  test('local cleanup failure preserves confirmation for retry', () async {
    dependencies.serverCompleted = true;
    dependencies.cleanupFails = true;
    await expectLater(start(), throwsStateError);
    expect((await journal.read())?.phase, AccountDeletionPhase.confirmed);
    dependencies.cleanupFails = false;
    expect(await service.checkPendingDeletion(), AccountDeletionResult.completed);
  });
  test('different active account is not signed out or cleaned', () async {
    await start();
    dependencies.currentUid = 'user-b';
    dependencies.serverCompleted = true;
    await expectLater(service.checkPendingDeletion(), throwsStateError);
    expect(dependencies.currentUid, 'user-b');
    expect(dependencies.calls, isNot(contains('cleanup')));
  });
  test('existing journal blocks a new deletion', () async {
    await journal.prepare('user-a');
    await expectLater(start(), throwsStateError);
    expect(dependencies.calls, isEmpty);
  });
  test('parallel requests are rejected', () async {
    final first = start();
    await expectLater(start(), throwsStateError);
    expect(await first, AccountDeletionResult.pending);
    expect(dependencies.calls.where((c) => c == 'submit').length, 1);
  });
}
