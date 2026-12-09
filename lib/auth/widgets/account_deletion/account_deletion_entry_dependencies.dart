import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../pages/delete_account_page.dart';

class AccountEntrySession {
  const AccountEntrySession(this.uid, {required this.isAnonymous});
  final String uid;
  final bool isAnonymous;
}

abstract interface class AccountDeletionEntryDependencies {
  AccountEntrySession? get currentSession;
  Stream<AccountEntrySession?> authStateChanges();
  Future<void> openDeletion(BuildContext context);
}

class FirebaseAccountDeletionEntryDependencies
    implements AccountDeletionEntryDependencies {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  AccountEntrySession? _session(User? user) => user == null
      ? null
      : AccountEntrySession(user.uid, isAnonymous: user.isAnonymous);

  @override
  AccountEntrySession? get currentSession => _session(_auth.currentUser);

  @override
  Stream<AccountEntrySession?> authStateChanges() =>
      _auth.authStateChanges().map(_session);

  @override
  Future<void> openDeletion(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const DeleteAccountPage()),
    );
  }
}
