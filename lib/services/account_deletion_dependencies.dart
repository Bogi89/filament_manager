import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'account_deletion_reauthentication.dart';
import '../state/app_state.dart';

enum DeletionAuthentication { password, google }

abstract interface class AccountDeletionDependencies {
  String? get currentUid;
  Future<void> reauthenticate(String uid, DeletionAuthentication method,
      {String? password});
  Future<void> prepare(String uid);
  Future<void> cancel(String uid);
  Future<void> complete(String uid);
  Future<bool> submit(String uid, String statusKey);
  Future<bool> isCompleted(String uid, String statusKey);
  Future<void> signOut(String uid);
}

class FirebaseAccountDeletionDependencies implements AccountDeletionDependencies {
  FirebaseAccountDeletionDependencies(this._appState);

  final AppState _appState;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'europe-west1');

  @override
  String? get currentUid => _auth.currentUser?.uid;

  User _requireUser(String uid) {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid) {
      throw StateError('Account session changed');
    }
    return user;
  }

  @override
  Future<void> reauthenticate(String uid, DeletionAuthentication method,
      {String? password}) => AccountDeletionReauthentication().reauthenticate(uid, method, password: password);

  @override
  Future<void> prepare(String uid) => _appState.prepareAccountDeletion(uid: uid);
  @override
  Future<void> cancel(String uid) => _appState.cancelAccountDeletion(uid: uid);
  @override
  Future<void> complete(String uid) => _appState.completeAccountDeletion(uid: uid);

  @override
  Future<bool> submit(String uid, String statusKey) async {
    _requireUser(uid);
    final result = await _functions.httpsCallable('deleteAccount',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 550)),
    ).call(<String, dynamic>{'confirm': true, 'statusKey': statusKey});
    final data = result.data;
    return data is Map && data['deleted'] == true;
  }

  @override
  Future<bool> isCompleted(String uid, String statusKey) async {
    final result = await _functions.httpsCallable('getAccountDeletionStatus',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 20)),
    ).call(<String, dynamic>{'uid': uid, 'statusKey': statusKey});
    final data = result.data;
    return data is Map && data['status'] == 'completed';
  }

  @override
  Future<void> signOut(String uid) async {
    if (currentUid == null) return;
    _requireUser(uid);
    await _auth.signOut();
    if (currentUid != null) throw StateError('Account session still active');
  }
}
