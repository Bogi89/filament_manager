import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'account_deletion_recovery_service.dart';
import 'storage_service.dart';
import 'account_deletion_dependencies.dart';
import 'account_deletion_reauthentication.dart';

class FirebaseAccountDeletionRecoveryDependencies
    implements AccountDeletionRecoveryDependencies {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(region: 'europe-west1');

  @override
  Future<void> waitForAuth() async {
    await _auth.authStateChanges().first.timeout(const Duration(seconds: 30));
  }

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Future<DeletionBackendStatus> getStatus(String uid, String statusKey) async {
    final result = await _functions.httpsCallable('getAccountDeletionStatus',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 20)),
    ).call(<String, dynamic>{'uid': uid, 'statusKey': statusKey});
    final data = result.data;
    if (data is! Map) throw StateError('Invalid deletion status');
    return switch (data['status']) {
      'completed' => DeletionBackendStatus.completed,
      'pending' => DeletionBackendStatus.pending,
      'unknown' => DeletionBackendStatus.unknown,
      _ => throw StateError('Invalid deletion status'),
    };
  }

  @override
  Future<void> reauthenticate(String uid, DeletionAuthentication method, {String? password}) =>
      AccountDeletionReauthentication().reauthenticate(uid, method, password: password);

  @override
  Future<bool> submit(String uid, String statusKey) async {
    if (currentUid != uid) throw StateError('Account changed');
    final result = await _functions.httpsCallable('deleteAccount',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 550)),
    ).call(<String, dynamic>{'confirm': true, 'statusKey': statusKey});
    final data = result.data;
    return data is Map && data['deleted'] == true;
  }

  @override
  Future<void> signOut(String uid) async {
    final current = currentUid;
    if (current == null) return;
    if (current != uid) throw StateError('Different account is active');
    await _auth.signOut();
  }

  @override
  Future<void> clearBackups(String uid) =>
      StorageService.clearDeletedAccountCloudBackups(uid: uid);
}
