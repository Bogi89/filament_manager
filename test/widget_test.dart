import 'dart:async';

import 'package:filament_manager_v2/auth/pages/account_deletion_recovery_page.dart';
import 'package:filament_manager_v2/auth/services/auth_loading_service.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion_startup_dependencies.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion_startup_gate.dart';
import 'package:filament_manager_v2/services/account_deletion_recovery_service.dart';
import 'package:filament_manager_v2/services/account_deletion_service.dart';
import 'package:filament_manager_v2/services/account_deletion_status_service.dart';
import 'package:filament_manager_v2/state/app_state.dart';
import 'package:filament_manager_v2/state/app_state_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/account_deletion_recovery_test.dart' show RecoveryFake;
import 'services/account_deletion_service_test.dart'
    show MemoryStore, FakeDependencies;

class _RecoveryBackend extends RecoveryFake {
  final authReady = Completer<void>.sync();

  @override
  Future<void> waitForAuth() async {
    await authReady.future;
    await super.waitForAuth();
  }
}

class _GuestDependencies extends AppStateDependencies {
  @override
  String? get currentUid => null;

  @override
  Stream<String?> authStateChanges() => const Stream<String?>.empty();

  @override
  Future<void> loadCatalog() async {}

  @override
  Future<bool> trackEvent(String eventName) async => false;
}

class _StartupDependencies extends AccountDeletionStartupDependencies {
  final states = <AppState>[];
  final services = <AccountDeletionService>[];

  @override
  bool get passwordAvailable => false;

  @override
  bool get googleAvailable => false;

  @override
  AppState createAppState() {
    final state = AppState(dependencies: _GuestDependencies());
    states.add(state);
    return state;
  }

  @override
  AccountDeletionService createDeletionService(
    AppState state,
    AccountDeletionStatusService journal,
  ) {
    final service = AccountDeletionService(
      dependencies: FakeDependencies(journal),
      journal: journal,
    );
    services.add(service);
    return service;
  }
}

void main() {
  const appKey = Key('normal-app');
  late AccountDeletionStatusService journal;
  late _RecoveryBackend backend;
  late _StartupDependencies startup;

  void initializeTest() {
    SharedPreferences.setMockInitialValues({});
    journal = AccountDeletionStatusService(store: MemoryStore());
    backend = _RecoveryBackend()..currentUid = null;
    startup = _StartupDependencies();
  }

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      AccountDeletionStartupGate(
        recovery: AccountDeletionRecoveryService(
          journal: journal,
          dependencies: backend,
        ),
        dependencies: startup,
        child: Builder(
          builder: (context) {
            final state = context.watch<AppState>();
            expect(state, same(startup.states.last));
            expect(state.isInitialized, isTrue);
            expect(
              context.read<AccountDeletionService>(),
              same(startup.services.last),
            );
            expect(
              context.read<AuthLoadingService>(),
              isA<AuthLoadingService>(),
            );
            expect(
              context.read<AccountDeletionRecoveryHandoff>(),
              isA<AccountDeletionRecoveryHandoff>(),
            );
            return const SizedBox(key: appKey);
          },
        ),
      ),
    );
  }

  AccountDeletionRecoveryPage page(WidgetTester tester) =>
      tester.widget<AccountDeletionRecoveryPage>(
        find.byType(AccountDeletionRecoveryPage),
      );

  Future<void> waitForScreen(
    WidgetTester tester, {
    required bool normal,
  }) async {
    for (var frame = 0; frame < 100; frame++) {
      await tester.pump(const Duration(milliseconds: 20));

      final exception = tester.takeException();

      if (exception != null) {
        throw exception;
      }

      if (normal && find.byKey(appKey).evaluate().isNotEmpty) {
        return;
      }

      if (!normal &&
          find.byType(AccountDeletionRecoveryPage).evaluate().isNotEmpty &&
          !page(tester).busy) {
        return;
      }
    }

    fail(
      'Startup did not reach expected screen (normal: $normal). '
      'Backend calls: ${backend.calls}; states: ${startup.states.length}; '
      'initialized: ${startup.states.map((state) => state.isInitialized).toList()}; '
      'services: ${startup.services.length}',
    );
  }

  testWidgets('startup waits for auth and provides initialized real AppState', (
    tester,
  ) async {
    initializeTest();
    await mount(tester);

    expect(page(tester).busy, isTrue);
    expect(startup.states, isEmpty);
    expect(find.byKey(appKey), findsNothing);

    backend.authReady.complete();

    await waitForScreen(tester, normal: true);

    expect(find.byKey(appKey), findsOneWidget);
    expect(startup.states, hasLength(1));
    expect(startup.states.single.inventoryEditingBlocked, isFalse);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
