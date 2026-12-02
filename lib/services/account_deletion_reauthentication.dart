import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../auth/services/google_auth_service.dart';
import 'account_deletion_dependencies.dart';

class AccountDeletionReauthentication {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User _requireUser(String uid) {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid) {
      throw StateError('Account session changed');
    }
    return user;
  }

  Future<void> reauthenticate(String uid, DeletionAuthentication method,
      {String? password}) async {
    final user = _requireUser(uid);
    final provider = method == DeletionAuthentication.password
        ? 'password' : 'google.com';
    if (!user.providerData.any((entry) => entry.providerId == provider)) {
      throw StateError('Authentication provider is not linked');
    }
    final UserCredential result;
    if (method == DeletionAuthentication.password) {
      final email = user.email;
      if (email == null || password == null || password.isEmpty) {
        throw ArgumentError('Password authentication requires credentials');
      }
      result = await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } else if (kIsWeb) {
      result = await user.reauthenticateWithPopup(GoogleAuthProvider());
    } else {
      await GoogleAuthService.initialize();
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw StateError('Google authentication returned no ID token');
      }
      _requireUser(uid);
      result = await user.reauthenticateWithCredential(
        GoogleAuthProvider.credential(idToken: token),
      );
    }
    if (result.user?.uid != uid) throw StateError('Account mismatch');
    await _requireUser(uid).getIdToken(true);
    _requireUser(uid);
  }

}
