import 'dart:async';

import 'package:filament_manager_v2/auth/pages/account_deletion_recovery_page.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion_startup_dependencies.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion_startup_gate.dart';
import 'package:filament_manager_v2/services/account_deletion_dependencies.dart';
import 'package:filament_manager_v2/services/account_deletion_recovery_service.dart';
import 'package:filament_manager_v2/services/account_deletion_service.dart';
import 'package:filament_manager_v2/services/account_deletion_status_service.dart';
import 'package:filament_manager_v2/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../services/account_deletion_recovery_test.dart' show RecoveryFake;
import '../services/account_deletion_service_test.dart' show MemoryStore, FakeDependencies;

class _State extends ChangeNotifier implements AppState {
  _State(this.initialization);
  @override
  final Future<void> initialization;
  int disposals = 0;
  int retirements = 0;
  Future<void>? retirement;
  @override
  Future<void> retireForAccountDeletionRecovery() {
    retirements++;
    return retirement ?? Future<void>.value();
  }
  @override
  void dispose() {
    disposals++;
    super.dispose();
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StartupDependencies extends AccountDeletionStartupDependencies {
  int creations = 0;
  final states = <_State>[];
  Future<void>? initialization;
  @override
  bool get passwordAvailable => true;
  @override
  bool get googleAvailable => true;
  @override
  AppState createAppState() {
    creations++;
    final state = _State(initialization ?? Future<void>.value());
    states.add(state);
    return state;
  }
  @override
  AccountDeletionService createDeletionService(AppState state,
      AccountDeletionStatusService journal) => AccountDeletionService(
        dependencies: FakeDependencies(journal), journal: journal);
}

void main() {
  late AccountDeletionStatusService journal;
  late RecoveryFake backend;
  late AccountDeletionRecoveryService recovery;
  late _StartupDependencies startup;
  const inventory = Key('inventory');
  late AccountDeletionRecoveryHandoff handoff;

  setUp(() {
    journal = AccountDeletionStatusService(store: MemoryStore());
    backend = RecoveryFake();
    recovery = AccountDeletionRecoveryService(journal: journal, dependencies: backend);
    startup = _StartupDependencies();
  });

  Future<AccountDeletionStatus> submitted() async {
    final status = await journal.prepare('a');
    return journal.markSubmitted(status.uid, status.statusKey);
  }

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(AccountDeletionStartupGate(
      recovery: recovery,
      dependencies: startup,
      child: Builder(builder: (context) {
        handoff = context.read<AccountDeletionRecoveryHandoff>();
        expect(context.read<AppState>(), same(startup.states.last));
        expect(context.read<AccountDeletionService>(), isA<AccountDeletionService>());
        return const SizedBox(key: inventory);
      }),
    ));
    await tester.pump();
  }

  AccountDeletionRecoveryPage page(WidgetTester tester) =>
      tester.widget<AccountDeletionRecoveryPage>(find.byType(AccountDeletionRecoveryPage));

  testWidgets('empty journal starts inventory exactly once', (tester) async {
    await mount(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(inventory), findsOneWidget);
    expect(startup.creations, 1);
    await tester.pumpWidget(const SizedBox());
    expect(startup.states.single.disposals, 1);
  });

  testWidgets('pending journal blocks AppState creation', (tester) async {
    await submitted();
    await mount(tester);
    await tester.pumpAndSettle();
    expect(page(tester).result, AccountDeletionRecoveryResult.pending);
    expect(startup.creations, 0);
    expect(find.byKey(inventory), findsNothing);
  });

  testWidgets('confirmed retry cleans journal before inventory starts', (tester) async {
    await submitted();
    await mount(tester);
    await tester.pumpAndSettle();
    backend.completed = true;
    page(tester).onRetry();
    await tester.pumpAndSettle();
    expect(await journal.read(), isNull);
    expect(backend.calls, contains('cleanup:a'));
    expect(find.byKey(inventory), findsOneWidget);
    expect(startup.creations, 1);
  });

  testWidgets('unknown status resumes with original key via Google', (tester) async {
    final status = await submitted();
    backend.unknown = true;
    await mount(tester);
    await tester.pumpAndSettle();
    expect(page(tester).result, AccountDeletionRecoveryResult.authenticationRequired);
    page(tester).onAuthenticate(DeletionAuthentication.google, null);
    await tester.pumpAndSettle();
    expect(backend.submittedKey, status.statusKey);
    expect(find.byKey(inventory), findsOneWidget);
  });

  testWidgets('different account remains blocked', (tester) async {
    await submitted();
    backend.currentUid = 'b';
    await mount(tester);
    await tester.pumpAndSettle();
    expect(page(tester).result, AccountDeletionRecoveryResult.differentAccount);
    expect(startup.creations, 0);
    expect(backend.submittedKey, isNull);
  });

  testWidgets('offline failure retains journal and retry works', (tester) async {
    await submitted();
    backend.statusFails = true;
    await mount(tester);
    await tester.pumpAndSettle();
    expect(page(tester).failed, isTrue);
    expect((await journal.read())?.phase, AccountDeletionPhase.submitted);
    expect(startup.creations, 0);
    backend.statusFails = false;
    page(tester).onRetry();
    await tester.pumpAndSettle();
    expect(page(tester).result, AccountDeletionRecoveryResult.pending);
    expect(startup.creations, 0);
  });

  testWidgets('duplicate retry is ignored while running', (tester) async {
    await submitted();
    await mount(tester);
    await tester.pumpAndSettle();
    final retry = page(tester).onRetry;
    retry();
    retry();
    await tester.pumpAndSettle();
    expect(backend.calls.where((call) => call == 'status:a').length, 2);
    expect(startup.creations, 0);
  });

  testWidgets('inventory waits for initialization and disposes on removal', (tester) async {
    final gate = Completer<void>();
    startup.initialization = gate.future;
    await mount(tester);
    expect(startup.creations, 1);
    expect(find.byKey(inventory), findsNothing);
    await tester.pumpWidget(const SizedBox());
    gate.complete();
    await tester.pump();
    expect(startup.states.single.disposals, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('handoff waits for retirement before recovery', (tester) async {
    await mount(tester);
    await tester.pumpAndSettle();
    final old = startup.states.single;
    final retirement = Completer<void>();
    old.retirement = retirement.future;
    await submitted();
    final operation = handoff.enterRecovery();
    expect(handoff.enterRecovery(), same(operation));
    await tester.pump();
    expect(find.byKey(inventory), findsNothing);
    expect(old.disposals, 0);
    expect(old.retirements, 1);
    expect(startup.creations, 1);
    retirement.complete();
    await tester.pumpAndSettle();
    await operation;
    expect(old.disposals, 1);
    expect(page(tester).result, AccountDeletionRecoveryResult.pending);
    expect(startup.creations, 1);
    backend.completed = true;
    page(tester).onRetry();
    await tester.pumpAndSettle();
    expect(startup.creations, 2);
    expect(find.byKey(inventory), findsOneWidget);
    expect(await journal.read(), isNull);
  });

  testWidgets('failed retirement keeps normal operation blocked', (tester) async {
    await mount(tester);
    await tester.pumpAndSettle();
    final old = startup.states.single;
    final retirement = Completer<void>();
    old.retirement = retirement.future;
    await submitted();
    final operation = handoff.enterRecovery();
    final failure = expectLater(operation, throwsStateError);
    retirement.completeError(StateError('retirement failed'));
    await tester.pumpAndSettle();
    await failure;
    expect(page(tester).failed, isTrue);
    expect(find.byKey(inventory), findsNothing);
    page(tester).onRetry();
    await tester.pumpAndSettle();
    expect(startup.creations, 1);
    expect(old.disposals, 0);
    expect(await journal.read(), isNotNull);
  });

  testWidgets('runtime recovery failure retains journal and retries safely', (tester) async {
    await mount(tester);
    await tester.pumpAndSettle();
    final old = startup.states.single;
    await submitted();
    backend.statusFails = true;
    final operation = handoff.enterRecovery();
    await tester.pumpAndSettle();
    await operation;
    expect(old.disposals, 1);
    expect(page(tester).failed, isTrue);
    expect(find.byKey(inventory), findsNothing);
    expect(startup.creations, 1);
    expect(await journal.read(), isNotNull);
    backend.statusFails = false;
    backend.completed = true;
    page(tester).onRetry();
    await tester.pumpAndSettle();
    expect(await journal.read(), isNull);
    expect(startup.creations, 2);
    expect(old.disposals, 1);
    expect(find.byKey(inventory), findsOneWidget);
  });

  testWidgets('removal during retirement does not start recovery', (tester) async {
    await mount(tester);
    await tester.pumpAndSettle();
    final old = startup.states.single;
    final retirement = Completer<void>();
    old.retirement = retirement.future;
    await submitted();
    final operation = handoff.enterRecovery();
    await tester.pump();
    expect(find.byKey(inventory), findsNothing);
    await tester.pumpWidget(const SizedBox());
    retirement.complete();
    await tester.pump();
    await operation;
    expect(old.disposals, 1);
    expect(startup.creations, 1);
    expect(await journal.read(), isNotNull);
    expect(tester.takeException(), isNull);
  });
}
