import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../pages/main_navigation.dart';
import '../services/guest_service.dart';
import '../widgets/account_deletion/account_deletion_entry_dependencies.dart';

abstract interface class VerifyEmailDependencies
    implements AccountDeletionEntryDependencies {
  Future<bool> reloadEmailVerification(String expectedUid);
  Future<void> sendVerificationEmail(String expectedUid);
  Future<void> disableGuestMode();
  void openMainNavigation(BuildContext context);
}

class FirebaseVerifyEmailDependencies
    extends FirebaseAccountDeletionEntryDependencies
    implements VerifyEmailDependencies {
  User _requireUser(String expectedUid) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.uid != expectedUid || user.isAnonymous) {
      throw StateError('Authentication session changed.');
    }
    return user;
  }

  @override
  Future<bool> reloadEmailVerification(String expectedUid) async {
    final user = _requireUser(expectedUid);
    await user.reload();
    return _requireUser(expectedUid).emailVerified;
  }

  @override
  Future<void> sendVerificationEmail(String expectedUid) async {
    final user = _requireUser(expectedUid);
    await user.sendEmailVerification();
    _requireUser(expectedUid);
  }

  @override
  Future<void> disableGuestMode() async {
    await GuestService.disableGuestMode();
  }

  @override
  void openMainNavigation(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const MainNavigation()),
      (_) => false,
    );
  }
}
