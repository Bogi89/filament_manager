import 'dart:async';

import 'package:filament_manager_v2/auth/controllers/trial_expired_controller.dart';
import 'package:filament_manager_v2/auth/pages/trial_expired_dependencies.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _a = AccountEntrySession('a', isAnonymous: false);
const _b = AccountEntrySession('b', isAnonymous: false);
const _anonymous = AccountEntrySession('a', isAnonymous: true);

// Only the controller's dependency surface is exercised here.
class _Fake implements TrialExpiredDependencies {
  @override
  AccountEntrySession? currentSession = _a;
  int opens = 0;
  Completer<void>? pending;
  bool fail = false;

  @override
  Future<void> openDeletion(BuildContext context) async {
    opens++;
    if (fail) {
      throw StateError('route failed');
    }
    await pending?.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Fake fake;
  late TrialExpiredController controller;
  late int navigations;
  late int changes;
  late BuildContext context;

  setUp(() {
    fake = _Fake();
    navigations = 0;
    changes = 0;
    controller = TrialExpiredController(
      dependencies: fake,
      onChanged: () => changes++,
      navigate: () => navigations++,
    );
  });
  tearDown(() => controller.dispose());

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (value) {
      context = value;
      return const SizedBox();
    })));
  }

  Future<void> wait(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 1500));

  test('initial registered session is valid', () {
    expect(controller.sameSession, isTrue);
    expect(controller.blocked, isFalse);
  });
  test('different current UID blocks immediately', () {
    fake.currentSession = _b;
    expect(controller.sameSession, isFalse);
    expect(controller.beginSwitch(), isFalse);
  });
  test('observed account switch permanently invalidates old controller', () {
    fake.currentSession = _b;
    controller.observeSession(_b);
    fake.currentSession = _a;
    controller.observeSession(_a);
    expect(controller.sameSession, isFalse);
    expect(controller.blocked, isTrue);
  });
  test('observed sign out invalidates session even after same UID returns', () {
    fake.currentSession = null;
    controller.observeSession(null);
    fake.currentSession = _a;
    controller.observeSession(_a);
    expect(controller.sameSession, isFalse);
  });
  test('same UID event does not invalidate session', () {
    controller.observeSession(_a);
    expect(controller.sameSession, isTrue);
  });
  test('explicit invalidation is idempotent', () {
    controller.invalidate();
    controller.invalidate();
    expect(changes, 1);
    expect(controller.blocked, isTrue);
  });
  test('switch lock prevents duplicate switching', () {
    expect(controller.beginSwitch(), isTrue);
    expect(controller.beginSwitch(), isFalse);
    controller.endSwitch();
    expect(controller.blocked, isFalse);
  });
  testWidgets('premium navigation waits 1500 milliseconds', (tester) async {
    controller.confirmPremium();
    await tester.pump(const Duration(milliseconds: 1499));
    expect(navigations, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(navigations, 1);
  });
  testWidgets('duplicate premium confirmation does not restart timer', (tester) async {
    controller.confirmPremium();
    await tester.pump(const Duration(milliseconds: 1000));
    controller.confirmPremium();
    await tester.pump(const Duration(milliseconds: 500));
    expect(navigations, 1);
  });
  testWidgets('premium loss cancels navigation', (tester) async {
    controller.confirmPremium();
    controller.clearPremium();
    await wait(tester);
    expect(navigations, 0);
  });
  testWidgets('premium can be confirmed again after status loss', (tester) async {
    controller.confirmPremium();
    controller.clearPremium();
    controller.confirmPremium();
    await wait(tester);
    expect(navigations, 1);
  });
  testWidgets('account switch cancels pending navigation', (tester) async {
    controller.confirmPremium();
    fake.currentSession = _b;
    controller.observeSession(_b);
    await wait(tester);
    expect(navigations, 0);
  });
  testWidgets('switch lock defers premium navigation', (tester) async {
    controller.beginSwitch();
    controller.confirmPremium();
    await wait(tester);
    expect(navigations, 0);
    controller.endSwitch();
    await wait(tester);
    expect(navigations, 1);
  });
  testWidgets('disposal cancels pending navigation', (tester) async {
    controller.confirmPremium();
    controller.dispose();
    await wait(tester);
    expect(navigations, 0);
  });
  testWidgets('deletion blocks duplicate deletion and switching', (tester) async {
    await mount(tester);
    fake.pending = Completer<void>();
    final opening = controller.openDeletion(context);
    await controller.openDeletion(context);
    expect(fake.opens, 1);
    expect(controller.beginSwitch(), isFalse);
    expect(controller.blocked, isTrue);
    fake.pending!.complete();
    await opening;
    expect(controller.blocked, isFalse);
  });
  testWidgets('switching blocks deletion', (tester) async {
    await mount(tester);
    controller.beginSwitch();
    await controller.openDeletion(context);
    expect(fake.opens, 0);
    controller.endSwitch();
  });
  testWidgets('anonymous session cannot delete', (tester) async {
    await mount(tester);
    fake.currentSession = _anonymous;
    await controller.openDeletion(context);
    expect(fake.opens, 0);
  });
  testWidgets('stale UID cannot open deletion', (tester) async {
    await mount(tester);
    fake.currentSession = _b;
    await controller.openDeletion(context);
    expect(fake.opens, 0);
  });
  testWidgets('premium confirmation during deletion is deferred', (tester) async {
    await mount(tester);
    fake.pending = Completer<void>();
    final opening = controller.openDeletion(context);
    controller.confirmPremium();
    await wait(tester);
    expect(navigations, 0);
    fake.pending!.complete();
    await opening;
    await wait(tester);
    expect(navigations, 1);
  });
  testWidgets('deletion cancels already scheduled navigation', (tester) async {
    await mount(tester);
    controller.confirmPremium();
    fake.pending = Completer<void>();
    final opening = controller.openDeletion(context);
    await wait(tester);
    expect(navigations, 0);
    controller.clearPremium();
    fake.pending!.complete();
    await opening;
    await wait(tester);
    expect(navigations, 0);
  });
  testWidgets('route failure releases deletion lock', (tester) async {
    await mount(tester);
    fake.fail = true;
    await expectLater(controller.openDeletion(context), throwsStateError);
    expect(controller.blocked, isFalse);
  });
  testWidgets('route completion after disposal does not notify', (tester) async {
    await mount(tester);
    fake.pending = Completer<void>();
    final opening = controller.openDeletion(context);
    controller.dispose();
    final before = changes;
    fake.pending!.complete();
    await opening;
    expect(changes, before);
    expect(controller.blocked, isTrue);
  });
  testWidgets('account change during deletion prevents later navigation', (tester) async {
    await mount(tester);
    fake.pending = Completer<void>();
    final opening = controller.openDeletion(context);
    controller.confirmPremium();
    fake.currentSession = _b;
    controller.observeSession(_b);
    fake.currentSession = _a;
    controller.observeSession(_a);
    fake.pending!.complete();
    await opening;
    await wait(tester);
    expect(navigations, 0);
    expect(controller.blocked, isTrue);
  });
}
