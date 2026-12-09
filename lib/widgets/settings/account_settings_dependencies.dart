import 'package:flutter/material.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/pages/register_page.dart';
import '../../auth/pages/welcome_page.dart';
import '../../auth/services/guest_service.dart';
import '../../auth/widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract interface class AccountSettingsDependencies
    implements AccountDeletionEntryDependencies {
  Future<void> disableGuestMode();
  Future<void> signOut(String uid);
  Future<void> openLogin(BuildContext context);
  Future<void> openRegistration(BuildContext context);
  void openWelcome(BuildContext context);
}

class FirebaseAccountSettingsDependencies
    extends FirebaseAccountDeletionEntryDependencies
    implements AccountSettingsDependencies {
  @override
  Future<void> disableGuestMode() async { await GuestService.disableGuestMode(); }

  @override
  Future<void> signOut(String uid) async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser?.uid != uid) return;
    await auth.signOut();
  }

  @override
  Future<void> openLogin(BuildContext context) => Navigator.of(context)
      .push<void>(MaterialPageRoute<void>(builder: (_) => const LoginPage()));

  @override
  Future<void> openRegistration(BuildContext context) => Navigator.of(context)
      .push<void>(MaterialPageRoute<void>(builder: (_) => const RegisterPage()));

  @override
  void openWelcome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const WelcomePage()),
      (_) => false,
    );
  }
}
