import 'account_deletion_status_service.dart';
import 'account_deletion_dependencies.dart';

enum AccountDeletionRecoveryResult { ready, pending, differentAccount, authenticationRequired }

enum DeletionBackendStatus { completed, pending, unknown }

abstract interface class AccountDeletionRecoveryDependencies {
  Future<void> waitForAuth();
  String? get currentUid;
  Future<DeletionBackendStatus> getStatus(String uid, String statusKey);
  Future<void> reauthenticate(String uid, DeletionAuthentication method, {String? password});
  Future<bool> submit(String uid, String statusKey);
  Future<void> signOut(String uid);
  Future<void> clearBackups(String uid);
}

/// Runs before AppState exists, so no inventory reads or writes can race cleanup.
class AccountDeletionRecoveryService {
  AccountDeletionRecoveryService({required this.journal, required this.dependencies});

  final AccountDeletionStatusService journal;
  final AccountDeletionRecoveryDependencies dependencies;
  bool _busy = false;

  Future<AccountDeletionRecoveryResult> recover({DeletionAuthentication? authentication, String? password}) async {
    if (_busy) throw StateError('Recovery already running');
    _busy = true;
    try {
      await dependencies.waitForAuth();
      var status = await journal.read();
      if (status == null) return AccountDeletionRecoveryResult.ready;
      final uid = status.uid;
      final key = status.statusKey;
      if (status.phase == AccountDeletionPhase.prepared) {
        await journal.cancelPrepared(uid, key);
        return AccountDeletionRecoveryResult.ready;
      }
      if (status.phase == AccountDeletionPhase.cleaned) {
        await journal.clearCleaned(uid, key);
        return AccountDeletionRecoveryResult.ready;
      }
      if (_differentAccount(uid)) return AccountDeletionRecoveryResult.differentAccount;
      if (status.phase == AccountDeletionPhase.submitted) {
        var remote = await dependencies.getStatus(uid, key);
        if (remote == DeletionBackendStatus.unknown && dependencies.currentUid == uid) {
          if (authentication == null) return AccountDeletionRecoveryResult.authenticationRequired;
          await dependencies.reauthenticate(uid, authentication, password: password);
          final latest = await journal.read();
          if (dependencies.currentUid != uid || latest?.uid != uid ||
              latest?.statusKey != key || latest?.phase != AccountDeletionPhase.submitted) {
            throw StateError('Deletion session changed');
          }
          remote = await dependencies.getStatus(uid, key);
          if (remote == DeletionBackendStatus.unknown) {
            if (dependencies.currentUid != uid) throw StateError('Account changed');
            if (await dependencies.submit(uid, key)) {
              remote = DeletionBackendStatus.completed;
            } else {
              remote = await dependencies.getStatus(uid, key);
            }
          }
        }
        if (remote != DeletionBackendStatus.completed) return AccountDeletionRecoveryResult.pending;
        status = await journal.markConfirmed(uid, key);
      }
      if (_differentAccount(uid)) return AccountDeletionRecoveryResult.differentAccount;
      if (status.phase != AccountDeletionPhase.confirmed) {
        throw StateError('Unexpected recovery phase');
      }
      await dependencies.signOut(uid);
      if (dependencies.currentUid != null) throw StateError('Session still active');
      await dependencies.clearBackups(uid);
      if (dependencies.currentUid != null) throw StateError('Session changed during cleanup');
      await journal.markCleaned(uid, key);
      await journal.clearCleaned(uid, key);
      return AccountDeletionRecoveryResult.ready;
    } finally {
      _busy = false;
    }
  }

  bool _differentAccount(String uid) {
    final current = dependencies.currentUid;
    return current != null && current != uid;
  }
}
