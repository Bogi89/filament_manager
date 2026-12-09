import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../pages/main_navigation.dart';
import '../../services/firestore_service.dart';
import '../../services/google_play_subscription_service.dart';
import '../../services/paddle_subscription_service.dart';
import '../services/guest_service.dart';
import '../widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'login_page.dart';
import 'register_page.dart';

abstract interface class TrialExpiredDependencies
    implements AccountDeletionEntryDependencies {
  bool get isWeb;
  Stream<UserAccessStatus?> watchAccessStatus();
  Stream<void> get checkoutCompleted;
  Stream<void> get purchaseCompleted;
  Stream<GooglePlaySubscriptionException> get purchaseFailed;
  Future<GooglePlaySubscriptionProduct?> getMonthlyProduct();
  Future<GooglePlaySubscriptionProduct?> getYearlyProduct();
  Future<void> purchaseMonthly();
  Future<void> purchaseYearly();
  Future<void> restorePurchases();
  Future<void> startWebYearlySubscription();
  Future<void> disableGuestMode();
  Future<void> signOut(String? expectedUid);
  Future<void> openLogin(BuildContext context);
  Future<void> openRegistration(BuildContext context);
  void openMainNavigation(BuildContext context);
  void returnToRoot(BuildContext context);
}

class FirebaseTrialExpiredDependencies
    extends FirebaseAccountDeletionEntryDependencies
    implements TrialExpiredDependencies {
  @override
  bool get isWeb => kIsWeb;

  @override
  Stream<UserAccessStatus?> watchAccessStatus() =>
      FirestoreService.watchUserAccessStatus();

  @override
  Stream<void> get checkoutCompleted =>
      PaddleSubscriptionService.checkoutCompleted;

  @override
  Stream<void> get purchaseCompleted =>
      GooglePlaySubscriptionService.purchaseCompleted;

  @override
  Stream<GooglePlaySubscriptionException> get purchaseFailed =>
      GooglePlaySubscriptionService.purchaseFailed;

  @override
  Future<GooglePlaySubscriptionProduct?> getMonthlyProduct() =>
      GooglePlaySubscriptionService.getMonthlyProduct();

  @override
  Future<GooglePlaySubscriptionProduct?> getYearlyProduct() =>
      GooglePlaySubscriptionService.getYearlyProduct();

  @override
  Future<void> purchaseMonthly() =>
      GooglePlaySubscriptionService.purchaseMonthly();

  @override
  Future<void> purchaseYearly() =>
      GooglePlaySubscriptionService.purchaseYearly();

  @override
  Future<void> restorePurchases() =>
      GooglePlaySubscriptionService.restorePurchases();

  @override
  Future<void> startWebYearlySubscription() =>
      PaddleSubscriptionService.startYearlySubscription();

  @override
  Future<void> disableGuestMode() async {
    await GuestService.disableGuestMode();
  }

  @override
  Future<void> signOut(String? expectedUid) async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser?.uid != expectedUid) {
      throw StateError('Authentication session changed.');
    }
    if (expectedUid != null) {
      await auth.signOut();
    }
  }

  @override
  Future<void> openLogin(BuildContext context) => Navigator.of(context)
      .push<void>(MaterialPageRoute<void>(builder: (_) => const LoginPage()));

  @override
  Future<void> openRegistration(BuildContext context) => Navigator.of(context)
      .push<void>(MaterialPageRoute<void>(builder: (_) => const RegisterPage()));

  @override
  void openMainNavigation(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const MainNavigation()),
      (_) => false,
    );
  }

  @override
  void returnToRoot(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
