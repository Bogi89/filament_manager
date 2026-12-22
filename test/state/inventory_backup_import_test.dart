import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:filament_manager_v2/models/filament.dart';
import 'package:filament_manager_v2/models/print_job.dart';
import 'package:filament_manager_v2/models/spool.dart';
import 'package:filament_manager_v2/services/firestore_service.dart';
import 'package:filament_manager_v2/services/inventory_backup_codec.dart';
import 'package:filament_manager_v2/services/storage_service.dart';
import 'package:filament_manager_v2/state/app_state.dart';
import 'package:filament_manager_v2/state/app_state_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Filament _filament(String id) => Filament(
  id: id,
  brand: 'Test',
  material: 'PLA',
  variant: 'Basic',
  diameter: 1.75,
  density: 1.24,
  totalWeight: 1000,
  remainingWeight: 750,
  price: 12,
  nozzleTemp: 200,
  bedTemp: 60,
  color: Colors.black,
  colorNames: ['Black'],
  spools: [Spool(id: '$id-spool', weight: 750)],
);

PrintJob _job(String id, {String? name}) => PrintJob(
  projectName: name ?? '$id-job',
  filamentId: id,
  filamentBrand: 'Test',
  material: 'PLA',
  variant: 'Basic',
  color: Colors.black,
  weightUsed: 50,
  printMinutes: 45,
  totalCost: 1.50,
  date: DateTime.utc(2026, 12, 22),
  stockDeducted: true,
  spoolUsage: {'$id-spool': 50},
);

Uint8List _backup(String id) => InventoryBackupCodec.encode(
  filaments: [_filament(id)],
  jobs: [_job(id)],
);

class _Dependencies extends AppStateDependencies {
  _Dependencies(this.uid);

  String? uid;
  final auth = StreamController<String?>.broadcast(sync: true);
  final cloud = <String, FirestoreData>{
    for (final id in ['account-a', 'account-b'])
      id: FirestoreData(
        filaments: [_filament(id)],
        jobs: [_job(id)],
        revision: 3,
      ),
  };
  final writeUids = <String>[];
  final writeRevisions = <int>[];
  final events = <String>[];
  int guestWrites = 0;
  bool failCloudWrite = false;
  bool failGuestWrite = false;
  Completer<void>? writeGate;
  final writeStarted = Completer<void>();

  @override
  String? get currentUid => uid;

  @override
  Stream<String?> authStateChanges() => auth.stream;

  @override
  Future<void> loadCatalog() async {}

  @override
  Future<int> migrateMissingSpoolIds({required String expectedUid}) async => 0;

  @override
  Future<FirestoreData?> loadData({required String expectedUid}) async {
    return cloud[expectedUid];
  }

  @override
  Future<int> saveData({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required String expectedUid,
    required int expectedRevision,
  }) async {
    writeUids.add(expectedUid);
    writeRevisions.add(expectedRevision);
    if (!writeStarted.isCompleted) writeStarted.complete();
    await writeGate?.future;
    if (failCloudWrite || uid != expectedUid) {
      throw StateError('Simulated cloud write failure');
    }
    final current = cloud[expectedUid]?.revision ?? 0;
    if (current != expectedRevision) {
      throw StateError('Simulated revision conflict');
    }
    cloud[expectedUid] = FirestoreData(
      filaments: filaments.map((f) => Filament.fromJson(f.toJson())).toList(),
      jobs: jobs.map((j) => PrintJob.fromJson(j.toJson())).toList(),
      revision: current + 1,
    );
    return current + 1;
  }

  @override
  Future<bool> saveGuestInventoryIfCurrent({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required bool Function() isCurrentGuest,
  }) async {
    guestWrites++;
    if (!writeStarted.isCompleted) writeStarted.complete();
    await writeGate?.future;
    if (failGuestWrite) throw StateError('Simulated local write failure');
    return super.saveGuestInventoryIfCurrent(
      filaments: filaments,
      jobs: jobs,
      isCurrentGuest: isCurrentGuest,
    );
  }

  @override
  Future<bool> trackEvent(String eventName) async {
    events.add(eventName);
    return true;
  }

  void changeAccount(String? nextUid) {
    uid = nextUid;
    auth.add(nextUid);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppState state;
  late _Dependencies dependencies;

  Future<void> start({String? uid}) async {
    SharedPreferences.setMockInitialValues({});
    dependencies = _Dependencies(uid);
    if (uid == null) {
      await StorageService.saveInventory(
        filaments: [_filament('guest-old')],
        jobs: [_job('guest-old')],
      );
    }
    state = AppState(dependencies: dependencies);
    addTearDown(() async {
      state.dispose();
      await dependencies.auth.close();
    });
    await state.initialization;
    expect(state.inventoryEditingBlocked, isFalse);
  }

  Future<void> waitForReload() async {
    if (!state.inventoryEditingBlocked) return;
    final loaded = Completer<void>();
    void listener() {
      if (!state.inventoryEditingBlocked && !loaded.isCompleted) {
        loaded.complete();
      }
    }
    state.addListener(listener);
    try {
      listener();
      await loaded.future.timeout(const Duration(seconds: 5));
    } finally {
      state.removeListener(listener);
    }
  }

  test('guest import persists both lists and unlocks after completion', () async {
    await start();
    final bytes = _backup('imported');
    final snapshot = InventoryBackupCodec.decode(bytes);
    await state.restoreInventoryBackup(
      bytes: bytes,
      ticket: state.beginInventoryBackupImport(),
    );
    final stored = await StorageService.loadInventory();
    expect(state.filaments.single.toJson(), snapshot.filaments.single.toJson());
    expect(state.jobs.single.toJson(), snapshot.jobs.single.toJson());
    expect(stored.filaments.single.toJson(), snapshot.filaments.single.toJson());
    expect(stored.jobs.single.toJson(), snapshot.jobs.single.toJson());
    expect(state.inventoryEditingBlocked, isFalse);
    expect(dependencies.writeUids, isEmpty);
    expect(dependencies.events, isEmpty);
  });

  test('empty backup explicitly replaces inventory and history', () async {
    await start();
    await state.restoreInventoryBackup(
      bytes: InventoryBackupCodec.encode(filaments: [], jobs: []),
      ticket: state.beginInventoryBackupImport(),
    );
    final stored = await StorageService.loadInventory();
    expect(state.filaments, isEmpty);
    expect(state.jobs, isEmpty);
    expect(stored.filaments, isEmpty);
    expect(stored.jobs, isEmpty);
  });

  test('invalid JSON never writes or replaces existing guest data', () async {
    await start();
    await expectLater(
      state.restoreInventoryBackup(
        bytes: Uint8List.fromList(utf8.encode('{"filaments": []}')),
        ticket: state.beginInventoryBackupImport(),
      ),
      throwsFormatException,
    );
    expect(state.filaments.single.id, 'guest-old');
    expect(state.jobs.single.projectName, 'guest-old-job');
    expect(dependencies.guestWrites, 0);
    expect(state.inventoryEditingBlocked, isFalse);
  });

  test('failed guest save does not publish imported data', () async {
    await start();
    dependencies.failGuestWrite = true;
    await expectLater(
      state.restoreInventoryBackup(
        bytes: _backup('imported'),
        ticket: state.beginInventoryBackupImport(),
      ),
      throwsStateError,
    );
    expect(state.filaments.single.id, 'guest-old');
    expect((await StorageService.loadInventory()).filaments.single.id, 'guest-old');
    expect(state.inventoryEditingBlocked, isFalse);
  });

  test('import lock keeps old lists visible and rejects another save', () async {
    await start();
    final gate = Completer<void>();
    dependencies.writeGate = gate;
    final ticket = state.beginInventoryBackupImport();
    final second = state.beginInventoryBackupImport();
    final restore = state.restoreInventoryBackup(
      bytes: _backup('imported'),
      ticket: ticket,
    );
    try {
      await dependencies.writeStarted.future.timeout(const Duration(seconds: 5));
      expect(state.backupImportInProgress, isTrue);
      expect(state.inventoryEditingBlocked, isTrue);
      expect(state.filaments.single.id, 'guest-old');
      state.addFilament(_filament('blocked'));
      expect(state.filaments.single.id, 'guest-old');
      await expectLater(state.saveData(), throwsStateError);
      await expectLater(
        state.restoreInventoryBackup(bytes: _backup('second'), ticket: second),
        throwsStateError,
      );
    } finally {
      gate.complete();
      await restore;
    }
    expect(state.filaments.single.id, 'imported');
    expect(dependencies.guestWrites, 1);
    expect(state.backupImportInProgress, isFalse);
    await expectLater(
      state.restoreInventoryBackup(bytes: _backup('imported'), ticket: ticket),
      throwsStateError,
    );
  });

  test('guest import cannot start its local write after sign-in', () async {
    await start();
    final gate = Completer<void>();
    dependencies.writeGate = gate;
    final result = state.restoreInventoryBackup(
      bytes: _backup('imported'),
      ticket: state.beginInventoryBackupImport(),
    );
    final rejected = expectLater(result, throwsStateError);
    try {
      await dependencies.writeStarted.future.timeout(const Duration(seconds: 5));
      dependencies.changeAccount('account-a');
    } finally {
      gate.complete();
      await rejected;
    }
    await waitForReload();
    // Normal sign-in may transfer the pre-existing guest inventory, but not
    // the rejected backup.
    expect(state.filaments.map((f) => f.id), contains('guest-old'));
    expect(state.filaments.map((f) => f.id), isNot(contains('imported')));
    expect(dependencies.cloud['account-a']!.filaments.map((f) => f.id),
        isNot(contains('imported')));
  });

  test('inventory changes while confirmation is open invalidate ticket', () async {
    await start();
    final ticket = state.beginInventoryBackupImport();
    state.filaments.single.spools.single.weight = 700;
    await expectLater(
      state.restoreInventoryBackup(bytes: _backup('imported'), ticket: ticket),
      throwsStateError,
    );
    expect(dependencies.guestWrites, 0);
    expect(state.filaments.single.spools.single.weight, 700);
  });

  test('ticket cannot be used by another AppState', () async {
    await start();
    final ticket = state.beginInventoryBackupImport();
    final other = AppState(dependencies: dependencies);
    addTearDown(other.dispose);
    await other.initialization;
    await expectLater(
      other.restoreInventoryBackup(bytes: _backup('imported'), ticket: ticket),
      throwsStateError,
    );
    expect(dependencies.guestWrites, 0);
  });

  test('cloud import uses current UID and revision and clears recovery data', () async {
    await start(uid: 'account-a');
    await state.restoreInventoryBackup(
      bytes: _backup('imported'),
      ticket: state.beginInventoryBackupImport(),
    );
    expect(dependencies.writeUids, ['account-a']);
    expect(dependencies.writeRevisions, [3]);
    expect(dependencies.cloud['account-a']!.filaments.single.id, 'imported');
    expect(dependencies.cloud['account-a']!.jobs.single.projectName, 'imported-job');
    expect(state.filaments.single.id, 'imported');
    expect(await StorageService.loadPendingCloudInventory('account-a'), isNull);
    expect(await StorageService.loadLatestUnsyncedCloudInventory('account-a'), isNull);
    expect(state.inventoryEditingBlocked, isFalse);
    expect(dependencies.events, isEmpty);
  });

  test('cloud import waits for earlier save and uses confirmed revision', () async {
    await start(uid: 'account-a');
    final gate = Completer<void>();
    dependencies.writeGate = gate;
    final previous = state.saveData();
    await dependencies.writeStarted.future.timeout(const Duration(seconds: 5));
    final restore = state.restoreInventoryBackup(
      bytes: _backup('imported'),
      ticket: state.beginInventoryBackupImport(),
    );
    try {
      expect(state.backupImportInProgress, isTrue);
      expect(dependencies.writeRevisions, [3]);
      expect(state.filaments.single.id, 'account-a');
    } finally {
      gate.complete();
      await previous;
      await restore;
    }
    expect(dependencies.writeRevisions, [3, 4]);
    expect(state.filaments.single.id, 'imported');
  });

  test('failed cloud import retains recovery snapshot and blocks writes', () async {
    await start(uid: 'account-a');
    dependencies.failCloudWrite = true;
    await expectLater(
      state.restoreInventoryBackup(
        bytes: _backup('imported'),
        ticket: state.beginInventoryBackupImport(),
      ),
      throwsStateError,
    );
    expect(state.filaments.single.id, 'account-a');
    expect(dependencies.cloud['account-a']!.filaments.single.id, 'account-a');
    expect(state.cloudLoadFailed, isTrue);
    expect(state.inventoryEditingBlocked, isTrue);
    expect(state.backupImportInProgress, isFalse);
    final pending = await StorageService.loadPendingCloudInventory('account-a');
    expect(pending!.filaments.single.id, 'imported');
    expect(pending.expectedRevision, 3);
    await expectLater(Future<void>.sync(state.saveData), throwsStateError);
  });

  test('sign-out before auth notification blocks old cloud inventory', () async {
    await start(uid: 'account-a');
    dependencies.uid = null; // Firebase currentUser changes before its event.
    expect(state.inventoryEditingBlocked, isTrue);
    expect(state.beginInventoryBackupImport, throwsStateError);
    expect(state.filaments.single.id, 'account-a');
    dependencies.changeAccount(null);
    await waitForReload();
    expect(state.filaments, isEmpty);
    expect(state.inventoryEditingBlocked, isFalse);
  });

  test('sign-out before auth notification also blocks cloud recovery data', () async {
    await start(uid: 'account-a');
    dependencies.failCloudWrite = true;
    await expectLater(
      state.restoreInventoryBackup(
        bytes: _backup('imported'),
        ticket: state.beginInventoryBackupImport(),
      ),
      throwsStateError,
    );
    dependencies.uid = null;
    expect(state.inventoryEditingBlocked, isTrue);
    expect(state.beginInventoryBackupImport, throwsStateError);
    expect(state.filaments.single.id, 'account-a');
    dependencies.changeAccount(null);
    await waitForReload();
    expect(state.filaments, isEmpty);
    expect(state.inventoryEditingBlocked, isFalse);
  });

  test('same UID reload invalidates confirmation ticket', () async {
    await start(uid: 'account-a');
    final ticket = state.beginInventoryBackupImport();
    dependencies.changeAccount('account-a');
    await waitForReload();
    await expectLater(
      state.restoreInventoryBackup(bytes: _backup('imported'), ticket: ticket),
      throwsStateError,
    );
    expect(dependencies.writeUids, isEmpty);
    expect(state.filaments.single.id, 'account-a');
  });

  test('account switch while cloud import writes never publishes into new account', () async {
    await start(uid: 'account-a');
    final gate = Completer<void>();
    dependencies.writeGate = gate;
    final result = state.restoreInventoryBackup(
      bytes: _backup('imported'),
      ticket: state.beginInventoryBackupImport(),
    );
    final rejected = expectLater(result, throwsStateError);
    try {
      await dependencies.writeStarted.future.timeout(const Duration(seconds: 5));
      dependencies.changeAccount('account-b');
    } finally {
      gate.complete();
      await rejected;
    }
    await waitForReload();
    expect(state.filaments.single.id, 'account-b');
    expect(dependencies.writeUids, ['account-a']);
    expect(dependencies.cloud['account-b']!.revision, 3);
    expect(await StorageService.loadPendingCloudInventory('account-a'), isNotNull);
    expect(await StorageService.loadPendingCloudInventory('account-b'), isNull);
  });

  test('account deletion invalidates confirmation and waits for accepted import', () async {
    await start(uid: 'account-a');
    final gate = Completer<void>();
    dependencies.writeGate = gate;
    final result = state.restoreInventoryBackup(
      bytes: _backup('imported'),
      ticket: state.beginInventoryBackupImport(),
    );
    final rejected = expectLater(result, throwsStateError);
    await dependencies.writeStarted.future.timeout(const Duration(seconds: 5));
    var prepared = false;
    final deletion = state.prepareAccountDeletion(uid: 'account-a').then((_) {
      prepared = true;
    });
    try {
      await Future<void>.delayed(Duration.zero);
      expect(prepared, isFalse);
      expect(state.inventoryEditingBlocked, isTrue);
    } finally {
      gate.complete();
      await rejected;
      await deletion;
    }
    expect(prepared, isTrue);
    expect(state.filaments.single.id, 'account-a');
    expect(state.accountDeletionInProgress, isTrue);
  });

  test('oversized cloud inventory is rejected before creating recovery data', () async {
    await start(uid: 'account-a');
    final bytes = InventoryBackupCodec.encode(
      filaments: [_filament('large')],
      jobs: [_job('large', name: List.filled(950 * 1024, 'x').join())],
    );
    await expectLater(
      state.restoreInventoryBackup(
        bytes: bytes,
        ticket: state.beginInventoryBackupImport(),
      ),
      throwsFormatException,
    );
    expect(dependencies.writeUids, isEmpty);
    expect(await StorageService.loadLatestUnsyncedCloudInventory('account-a'), isNull);
    expect(state.filaments.single.id, 'account-a');
    expect(state.inventoryEditingBlocked, isFalse);
  });
}
