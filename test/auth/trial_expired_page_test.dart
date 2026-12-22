import 'dart:async';

import 'package:filament_manager_v2/auth/pages/trial_expired_dependencies.dart';
import 'package:filament_manager_v2/auth/pages/trial_expired_page.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/consumer_information_page.dart';
import 'package:filament_manager_v2/legal/withdrawal_page.dart';
import 'package:filament_manager_v2/widgets/withdrawal_access_link.dart';
import 'package:filament_manager_v2/widgets/subscription_cancellation_link.dart';
import 'package:filament_manager_v2/services/firestore_service.dart';
import 'package:filament_manager_v2/services/google_play_subscription_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const a = AccountEntrySession('a', isAnonymous: false);
const b = AccountEntrySession('b', isAnonymous: false);

class FakeTrialDependencies implements TrialExpiredDependencies {
  @override
  AccountEntrySession? currentSession = a;
  @override
  bool isWeb = true;
  final auth = StreamController<AccountEntrySession?>.broadcast();
  final access = StreamController<UserAccessStatus?>.broadcast();
  final checkout = StreamController<void>.broadcast();
  final purchases = StreamController<void>.broadcast();
  final failures = StreamController<GooglePlaySubscriptionException>.broadcast();
  final calls = <String>[];
  Completer<void>? deletionPending;
  Completer<void>? cleanupPending;
  @override
  Stream<AccountEntrySession?> authStateChanges() => auth.stream;
  @override
  Stream<UserAccessStatus?> watchAccessStatus() => access.stream;
  @override
  Stream<void> get checkoutCompleted => checkout.stream;
  @override
  Stream<void> get purchaseCompleted => purchases.stream;
  @override
  Stream<GooglePlaySubscriptionException> get purchaseFailed => failures.stream;
  @override
  Future<GooglePlaySubscriptionProduct?> getMonthlyProduct() async => null;
  @override
  Future<GooglePlaySubscriptionProduct?> getYearlyProduct() async => null;
  @override
  Future<void> purchaseMonthly() async { calls.add('monthly'); }
  @override
  Future<void> purchaseYearly() async { calls.add('yearly'); }
  @override
  Future<void> restorePurchases() async { calls.add('restore'); }
  @override
  Future<void> startWebYearlySubscription() async { calls.add('checkout'); }
  @override
  Future<void> disableGuestMode() async {
    calls.add('cleanup');
    await cleanupPending?.future;
  }
  @override
  Future<void> signOut(String? expectedUid) async {
    calls.add('signOut');
    change(null);
  }
  @override
  Future<void> openLogin(BuildContext context) async { calls.add('login'); }
  @override
  Future<void> openRegistration(BuildContext context) async { calls.add('register'); }
  @override
  Future<void> openDeletion(BuildContext context) async {
    calls.add('delete');
    await deletionPending?.future;
  }
  @override
  void openMainNavigation(BuildContext context) { calls.add('main'); }
  @override
  void returnToRoot(BuildContext context) { calls.add('root'); }
  void change(AccountEntrySession? session) {
    currentSession = session;
    auth.add(session);
  }
  void premium() => access.add(const UserAccessStatus(
    trialStart: null, trialUsed: true, premiumActive: true, manualPremium: false,
  ));
  Future<void> close() async {
    await Future.wait([auth.close(), access.close(), checkout.close(), purchases.close(), failures.close()]);
  }
}

void main() {
  late FakeTrialDependencies fake;
  late AppLocalizations l10n;
  setUp(() { fake = FakeTrialDependencies(); });
  tearDown(() async { await fake.close(); });
  Future<void> show(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: TrialExpiredPage(dependencies: fake),
    ));
    await tester.pumpAndSettle();
    l10n = AppLocalizations.of(tester.element(find.byType(TrialExpiredPage)))!;
  }
  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }
  Future<void> advance(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }
  Future<void> checkConsumerInformation(WidgetTester tester) async {
    await show(tester);
    await tap(tester, l10n.consumerInformation);
    final information = find.byType(ConsumerInformationPage);
    expect(information, findsOneWidget);
    expect(fake.calls, isEmpty);
    Navigator.of(tester.element(information)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(TrialExpiredPage), findsOneWidget);
    expect(information, findsNothing);
    expect(fake.calls, isEmpty);
    expect(tester.takeException(), isNull);
  }

  Future<void> checkWithdrawalAccess(WidgetTester tester) async {
    await show(tester);
    final access = find.byType(WithdrawalAccessLink);
    expect(access, findsOneWidget);
    await tester.ensureVisible(access);
    await tester.tap(access);
    await tester.pumpAndSettle();
    final page = find.byType(WithdrawalPage);
    expect(page, findsOneWidget);
    expect(find.text(l10n.withdrawalGoogleFormLink), findsOneWidget);
    expect(fake.calls, isEmpty);
    Navigator.of(tester.element(page)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(TrialExpiredPage), findsOneWidget);
    expect(fake.calls, isEmpty);
    expect(tester.takeException(), isNull);
  }

  Future<void> checkCancellationAccess(WidgetTester tester) async {
    await show(tester);
    final access = find.byType(SubscriptionCancellationLink);
    expect(access, findsOneWidget);
    expect(find.descendant(
      of: access,
      matching: find.text(l10n.subscriptionCancellationLink),
    ), findsOneWidget);
    final button = find.descendant(
      of: access,
      matching: find.byType(TextButton),
    );
    expect(button, findsOneWidget);
    await tester.ensureVisible(button);
    expect(button.hitTestable(), findsOneWidget);
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
    expect(fake.calls, isEmpty);
    expect(tester.takeException(), isNull);
  }

  testWidgets('guest has enabled cancellation access without login', (tester) async {
    fake.currentSession = null;
    await checkCancellationAccess(tester);
  });
  testWidgets('web user has enabled cancellation access without buying', (tester) async {
    await checkCancellationAccess(tester);
  });
  testWidgets('Android user has enabled cancellation access without buying', (tester) async {
    fake.isWeb = false;
    await checkCancellationAccess(tester);
  });

  testWidgets('guest can access withdrawal without login', (tester) async {
    fake.currentSession = null;
    await checkWithdrawalAccess(tester);
  });
  testWidgets('web user can access withdrawal without purchasing', (tester) async {
    await checkWithdrawalAccess(tester);
  });
  testWidgets('Android user can access withdrawal without purchasing', (tester) async {
    fake.isWeb = false;
    await checkWithdrawalAccess(tester);
  });

  testWidgets('guest can read consumer information without login', (tester) async {
    fake.currentSession = null;
    await checkConsumerInformation(tester);
  });
  testWidgets('web user can read consumer information without buying', (tester) async {
    await checkConsumerInformation(tester);
  });
  testWidgets('Android user can read consumer information without buying', (tester) async {
    fake.isWeb = false;
    await checkConsumerInformation(tester);
  });
  testWidgets('guest sees login and registration without deletion', (tester) async {
    fake.currentSession = null;
    await show(tester);
    expect(find.text(l10n.accountDeletionTitle), findsNothing);
    await tap(tester, l10n.trialExpiredLoginButton);
    await tap(tester, l10n.trialExpiredRegisterButton);
    expect(fake.calls, ['login', 'register']);
  });
  testWidgets('anonymous session has no deletion entry', (tester) async {
    fake.currentSession = const AccountEntrySession('a', isAnonymous: true);
    await show(tester);
    expect(find.text(l10n.accountDeletionTitle), findsNothing);
  });
  testWidgets('registered web user can open deletion', (tester) async {
    await show(tester);
    await tap(tester, l10n.accountDeletionTitle);
    expect(fake.calls, ['delete']);
  });
  testWidgets('registered Android user can open deletion', (tester) async {
    fake.isWeb = false;
    await show(tester);
    await tap(tester, l10n.accountDeletionTitle);
    expect(fake.calls, ['delete']);
  });
  testWidgets('web checkout event alone cannot navigate', (tester) async {
    await show(tester);
    fake.checkout.add(null);
    await advance(tester);
    expect(fake.calls, isNot(contains('main')));
    expect(find.text(l10n.trialExpiredRestorePurchases), findsNothing);
    expect(find.text(l10n.accountDeletionTitle), findsOneWidget);
  });
  testWidgets('Android purchase event alone cannot navigate', (tester) async {
    fake.isWeb = false;
    await show(tester);
    fake.purchases.add(null);
    await advance(tester);
    expect(fake.calls, isNot(contains('main')));
  });
  testWidgets('server premium confirmation navigates', (tester) async {
    await show(tester);
    fake.premium();
    await advance(tester);
    expect(fake.calls, ['main']);
  });
  testWidgets('premium navigation waits for deletion route', (tester) async {
    await show(tester);
    fake.deletionPending = Completer<void>();
    await tap(tester, l10n.accountDeletionTitle);
    fake.premium();
    await advance(tester);
    expect(fake.calls, ['delete']);
    fake.deletionPending!.complete();
    await advance(tester);
    expect(fake.calls, ['delete', 'main']);
  });
  testWidgets('premium stream error does not prevent deletion', (tester) async {
    await show(tester);
    fake.access.addError(StateError('access unavailable'));
    await tester.pumpAndSettle();
    await tap(tester, l10n.accountDeletionTitle);
    expect(fake.calls, ['delete']);
  });
  testWidgets('account switch and return invalidate pending navigation', (tester) async {
    await show(tester);
    fake.premium();
    await tester.pumpAndSettle();
    fake.change(b);
    await tester.pumpAndSettle();
    fake.change(a);
    await advance(tester);
    expect(fake.calls, isNot(contains('main')));
  });
  testWidgets('sign out performs cleanup before leaving', (tester) async {
    await show(tester);
    await tap(tester, l10n.signOut);
    expect(fake.calls, ['cleanup', 'signOut', 'root']);
  });
  testWidgets('account switch during cleanup prevents sign out', (tester) async {
    await show(tester);
    fake.cleanupPending = Completer<void>();
    await tap(tester, l10n.signOut);
    fake.change(b);
    await tester.pumpAndSettle();
    fake.cleanupPending!.complete();
    await tester.pumpAndSettle();
    expect(fake.calls, ['cleanup']);
  });
}
