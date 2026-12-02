import 'package:filament_manager_v2/services/account_deletion_status_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore implements AccountDeletionStatusStore {
  final values = <String, String>{};
  bool failWrite = false;

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    if (failWrite) throw StateError('Write failed');
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async { values.remove(key); }
}

void main() {
  late _MemoryStore store;
  late AccountDeletionStatusService service;
  setUp(() {
    store = _MemoryStore();
    service = AccountDeletionStatusService(store: store);
  });

  test('empty journal', () async { expect(await service.read(), isNull); });
  test('prepared journal survives service recreation', () async {
    final status = await service.prepare('uid-a');
    final restored = await AccountDeletionStatusService(store: store).read();
    expect(restored?.toJson(), status.toJson());
    expect(status.statusKey.length, 43);
  });
  test('invalid UID rejected', () async {
    await expectLater(service.prepare(' '), throwsArgumentError);
    expect(await service.read(), isNull);
  });
  test('concurrent preparation cannot overwrite journal', () async {
    final first = service.prepare('uid-a');
    final second = expectLater(service.prepare('uid-b'), throwsStateError);
    await first;
    await second;
    expect((await service.read())?.uid, 'uid-a');
  });
  test('two service instances cannot overwrite a journal', () async {
    final other = AccountDeletionStatusService(store: store);
    final first = service.prepare('uid-a');
    final second = expectLater(other.prepare('uid-b'), throwsStateError);
    final original = await first;
    await second;
    expect((await other.read())?.statusKey, original.statusKey);
  });
  test('failed mutation does not poison shared lock', () async {
    final other = AccountDeletionStatusService(store: store);
    await expectLater(service.prepare(' '), throwsArgumentError);
    expect((await other.prepare('uid-a')).uid, 'uid-a');
  });
  test('prepared request can be cancelled', () async {
    final s = await service.prepare('uid-a');
    await service.cancelPrepared(s.uid, s.statusKey);
    expect(await service.read(), isNull);
  });
  test('submitted request cannot be cancelled after restart', () async {
    final s = await service.prepare('uid-a');
    await service.markSubmitted(s.uid, s.statusKey);
    final restarted = AccountDeletionStatusService(store: store);
    await expectLater(restarted.cancelPrepared(s.uid, s.statusKey), throwsStateError);
    expect((await restarted.read())?.phase, AccountDeletionPhase.submitted);
  });
  test('wrong UID or key cannot advance journal', () async {
    final s = await service.prepare('uid-a');
    await expectLater(service.markSubmitted('uid-b', s.statusKey), throwsStateError);
    await expectLater(service.markSubmitted(s.uid, 'wrong'), throwsStateError);
    expect((await service.read())?.phase, AccountDeletionPhase.prepared);
  });
  test('confirmation and cleanup must follow submission', () async {
    final s = await service.prepare('uid-a');
    await expectLater(service.markConfirmed(s.uid, s.statusKey), throwsStateError);
    await service.markSubmitted(s.uid, s.statusKey);
    await expectLater(service.markCleaned(s.uid, s.statusKey), throwsStateError);
    await service.markConfirmed(s.uid, s.statusKey);
    await expectLater(service.clearCleaned(s.uid, s.statusKey), throwsStateError);
    await service.markCleaned(s.uid, s.statusKey);
    await service.clearCleaned(s.uid, s.statusKey);
    expect(await service.read(), isNull);
  });
  test('repeated phase update is idempotent', () async {
    final s = await service.prepare('uid-a');
    await service.markSubmitted(s.uid, s.statusKey);
    expect((await service.markSubmitted(s.uid, s.statusKey)).phase, AccountDeletionPhase.submitted);
  });
  test('write failure does not report success', () async {
    final s = await service.prepare('uid-a');
    store.failWrite = true;
    await expectLater(service.markSubmitted(s.uid, s.statusKey), throwsStateError);
    expect((await service.read())?.phase, AccountDeletionPhase.prepared);
  });
  test('corrupt journal is not treated as absent', () async {
    store.values[AccountDeletionStatusService.storageKey] = 'invalid';
    await expectLater(service.read(), throwsFormatException);
    await expectLater(service.prepare('uid-a'), throwsFormatException);
  });
  test('unrelated preferences remain untouched', () async {
    store.values['guest'] = 'inventory';
    final s = await service.prepare('uid-a');
    await service.cancelPrepared(s.uid, s.statusKey);
    expect(store.values, {'guest': 'inventory'});
  });
}
