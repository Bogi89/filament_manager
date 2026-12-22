import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:filament_manager_v2/models/filament.dart';
import 'package:filament_manager_v2/models/print_job.dart';
import 'package:filament_manager_v2/models/spool.dart';
import 'package:filament_manager_v2/services/firestore_service.dart';
import 'package:filament_manager_v2/state/app_state.dart';
import 'package:filament_manager_v2/state/app_state_dependencies.dart';

class _Dependencies extends AppStateDependencies {
  String? uid = 'account-a';
  final changes = StreamController<String?>.broadcast(sync: true);
  int loads = 0;
  int cleanups = 0;
  int saves = 0;
  bool failCleanup = false;
  Completer<void>? saveGate;
  final saveStarted = Completer<void>();
  final cleanedUids = <String>[];
  final events = <String>[];
  final eventChanges = StreamController<String>.broadcast();

  @override
  String? get currentUid => uid;
  @override
  Stream<String?> authStateChanges() => changes.stream;
  @override
  Future<void> loadCatalog() async {}
  @override
  Future<int> migrateMissingSpoolIds({required String expectedUid}) async => 0;
  @override
  Future<FirestoreData?> loadData({required String expectedUid}) async {
    loads++;
    return const FirestoreData(filaments: [], jobs: [], revision: 0);
  }
  @override
  Future<int> saveData({required List<Filament> filaments,
    required List<PrintJob> jobs, required String expectedUid,
    required int expectedRevision}) async {
    saves++;
    if (!saveStarted.isCompleted) saveStarted.complete();
    await saveGate?.future;
    return expectedRevision + 1;
  }
  @override
  Future<bool> trackEvent(String eventName) async {
    events.add(eventName);
    eventChanges.add(eventName);
    return true;
  }
  @override
  Future<void> clearDeletedAccountCloudBackups({required String uid}) async {
    cleanups++;
    if (failCleanup) throw StateError('Simulated cleanup failure');
    await super.clearDeletedAccountCloudBackups(uid: uid);
    cleanedUids.add(uid);
  }
  void signOut() {
    uid = null;
    changes.add(null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Dependencies dependencies;
  late AppState state;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dependencies = _Dependencies();
    state = AppState(dependencies: dependencies);
    await state.initialization;
    expect(state.inventoryEditingBlocked, isFalse);
  });
  tearDown(() async {
    state.dispose();
    await dependencies.changes.close();
    await dependencies.eventChanges.close();
  });

  test('rejects a different UID', () async {
    await expectLater(state.prepareAccountDeletion(uid: 'account-b'), throwsStateError);
    expect(state.accountDeletionInProgress, isFalse);
  });
  test('rejects a second deletion', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    await expectLater(state.prepareAccountDeletion(uid: 'account-a'), throwsStateError);
    expect(state.accountDeletionInProgress, isTrue);
  });
  test('blocks inventory mutations', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    final filament = Filament(brand: 'Test', material: 'PLA', variant: 'Basic',
      diameter: 1.75, density: 1.24, totalWeight: 1000, remainingWeight: 1000,
      price: 10, nozzleTemp: 200, bedTemp: 60, color: Colors.black);
    state.addFilament(filament);
    expect(state.filaments, isEmpty);
    expect(state.inventoryEditingBlocked, isTrue);
  });
  test('blocks new saves', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    await expectLater(state.saveData(), throwsStateError);
    expect(dependencies.saves, 0);
  });
  test('waits for an accepted save', () async {
    final gate = Completer<void>();
    dependencies.saveGate = gate;
    final save = state.saveData();
    try {
      await dependencies.saveStarted.future.timeout(const Duration(seconds: 5));
      var prepared = false;
      final preparation = state.prepareAccountDeletion(uid: 'account-a').then((_) { prepared = true; });
      await Future<void>.delayed(Duration.zero);
      expect(prepared, isFalse);
      expect(state.inventoryEditingBlocked, isTrue);
      gate.complete();
      await save;
      await preparation;
      expect(prepared, isTrue);
    } finally {
      if (!gate.isCompleted) gate.complete();
      await save;
    }
  });
  test('suppresses auth-triggered reload while locked', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    final loads = dependencies.loads;
    dependencies.changes.add('account-a');
    await Future<void>.delayed(Duration.zero);
    expect(dependencies.loads, loads);
    expect(state.accountDeletionInProgress, isTrue);
  });
  test('unknown result leaves lock until explicitly resolved', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    await Future<void>.delayed(Duration.zero);
    expect(state.accountDeletionInProgress, isTrue);
    expect(dependencies.cleanups, 0);
    await expectLater(state.saveData(), throwsStateError);
  });
  test('explicit cancellation reloads and unlocks', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    final loads = dependencies.loads;
    await state.cancelAccountDeletion(uid: 'account-a');
    expect(dependencies.loads, greaterThan(loads));
    expect(state.inventoryEditingBlocked, isFalse);
    expect(dependencies.cleanups, 0);
  });
  test('completion requires sign-out before cleanup', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    await expectLater(state.completeAccountDeletion(uid: 'account-a'), throwsStateError);
    expect(dependencies.cleanups, 0);
    expect(state.accountDeletionInProgress, isTrue);
    dependencies.signOut();
    await state.completeAccountDeletion(uid: 'account-a');
    expect(dependencies.cleanedUids, ['account-a']);
    expect(state.accountDeletionInProgress, isFalse);
  });
  test('cleanup failure retains lock and allows retry', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    dependencies.signOut();
    dependencies.failCleanup = true;
    await expectLater(state.completeAccountDeletion(uid: 'account-a'), throwsStateError);
    expect(state.accountDeletionInProgress, isTrue);
    await expectLater(state.cancelAccountDeletion(uid: 'account-a'), throwsStateError);
    dependencies.failCleanup = false;
    await state.completeAccountDeletion(uid: 'account-a');
    expect(dependencies.cleanedUids, ['account-a']);
    expect(state.accountDeletionInProgress, isFalse);
  });
  test('retirement blocks new saves and auth reloads permanently', () async {
    final loads = dependencies.loads;
    final retirement = state.retireForAccountDeletionRecovery();
    expect(state.isRetiring, isTrue);
    expect(state.inventoryEditingBlocked, isTrue);
    expect(state.retireForAccountDeletionRecovery(), same(retirement));
    await retirement;
    await expectLater(state.saveData(), throwsStateError);
    await expectLater(state.prepareAccountDeletion(uid: 'account-a'),
        throwsStateError);
    dependencies.changes.add('account-a');
    await Future<void>.delayed(Duration.zero);
    expect(dependencies.loads, loads);
  });

  test('retirement waits for an accepted save', () async {
    final gate = Completer<void>();
    dependencies.saveGate = gate;
    final save = state.saveData();
    try {
      await dependencies.saveStarted.future.timeout(const Duration(seconds: 5));
      var retired = false;
      final retirement = state.retireForAccountDeletionRecovery().then((_) {
        retired = true;
      });
      await Future<void>.delayed(Duration.zero);
      expect(retired, isFalse);
      expect(state.inventoryEditingBlocked, isTrue);
      gate.complete();
      await save;
      await retirement;
      expect(retired, isTrue);
    } finally {
      if (!gate.isCompleted) gate.complete();
      await save;
    }
  });

  test('retirement preserves the deletion lock', () async {
    await state.prepareAccountDeletion(uid: 'account-a');
    await state.retireForAccountDeletionRecovery();
    expect(state.accountDeletionInProgress, isTrue);
    await expectLater(state.cancelAccountDeletion(uid: 'account-a'),
        throwsStateError);
    expect(state.inventoryEditingBlocked, isTrue);
  });

  Filament multiSpoolFilament() => Filament(
    brand: 'Test', material: 'PLA', variant: 'Basic', diameter: 1.75,
    density: 1.24, totalWeight: 1000, remainingWeight: 1000,
    price: 10, nozzleTemp: 200, bedTemp: 60, color: Colors.black,
    colorNames: ['Black'],
    spools: List.generate(5, (_) => Spool(weight: 200)),
  );

  test('multiple added spools emit one spool action after save', () async {
    final filament = multiSpoolFilament();
    final observed = dependencies.eventChanges.stream.firstWhere(
      (event) => event == 'spool_added',
    );
    state.addFilament(filament);
    await observed.timeout(const Duration(seconds: 5));
    await Future<void>.delayed(Duration.zero);
    expect(dependencies.events, ['filament_added', 'spool_added']);
    expect(state.filaments.single.spools.length, 5);
  });

  test('multiple removed spools emit one spool action after update', () async {
    final filament = multiSpoolFilament();
    final added = dependencies.eventChanges.stream.firstWhere(
      (event) => event == 'spool_added',
    );
    state.addFilament(filament);
    await added.timeout(const Duration(seconds: 5));
    await Future<void>.delayed(Duration.zero);
    dependencies.events.clear();
    final previous = filament.spools.map((spool) => spool.id).toSet();
    filament.spools.removeRange(1, 5);
    final removed = dependencies.eventChanges.stream.firstWhere(
      (event) => event == 'spool_deleted',
    );
    state.updateFilament(filament, previousSpoolIds: previous);
    await removed.timeout(const Duration(seconds: 5));
    await Future<void>.delayed(Duration.zero);
    expect(dependencies.events, ['filament_updated', 'spool_deleted']);
    expect(state.filaments.single.spools.length, 1);
  });

}
