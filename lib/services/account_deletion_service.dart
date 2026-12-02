import '../state/app_state.dart';
import 'account_deletion_dependencies.dart';
import 'account_deletion_status_service.dart';

enum AccountDeletionResult { completed, pending }

/// One instance per application isolate. Startup recovery is added in step 3.4.
class AccountDeletionService {
  AccountDeletionService({required AccountDeletionDependencies dependencies,
      required AccountDeletionStatusService journal})
      : _dependencies = dependencies, _journal = journal;

  factory AccountDeletionService.firebase(AppState appState,
      AccountDeletionStatusService journal) => AccountDeletionService(
        dependencies: FirebaseAccountDeletionDependencies(appState),
        journal: journal,
      );

  final AccountDeletionDependencies _dependencies;
  final AccountDeletionStatusService _journal;
  bool _busy = false;
  String? _activeUid;
  bool _locallyCompleted = false;

  Future<T> _exclusive<T>(Future<T> Function() action) async {
    if (_busy) throw StateError('Account deletion already running');
    _busy = true;
    try { return await action(); } finally { _busy = false; }
  }

  void _requireUid(String uid) {
    if (_dependencies.currentUid != uid) throw StateError('Account session changed');
  }

  Future<AccountDeletionResult> deleteAccount({
    required DeletionAuthentication authentication,
    required bool confirmed,
    String? password,
  }) => _exclusive(() async {
    if (!confirmed) throw ArgumentError('Explicit confirmation required');
    final uid = _dependencies.currentUid;
    if (uid == null || uid.isEmpty) throw StateError('No signed-in account');
    if (_activeUid != null || await _journal.read() != null) {
      throw StateError('Existing account deletion requires recovery');
    }
    await _dependencies.reauthenticate(uid, authentication, password: password);
    _requireUid(uid);
    // Persist the journal before locking AppState. A storage failure cannot
    // result in an untracked server request.
    final status = await _journal.prepare(uid);
    _activeUid = uid;
    _locallyCompleted = false;
    await _dependencies.prepare(uid);
    try {
      _requireUid(uid);
    } catch (_) {
      await _dependencies.cancel(uid);
      await _journal.cancelPrepared(uid, status.statusKey);
      _activeUid = null;
      rethrow;
    }
    // If this write fails ambiguously, retain the lock and journal.
    final submitted = await _journal.markSubmitted(uid, status.statusKey);
    bool deleted;
    try {
      _requireUid(uid);
      deleted = await _dependencies.submit(uid, status.statusKey);
    } catch (_) {
      deleted = false;
    }
    if (!deleted) return _check(submitted);
    final confirmedStatus = await _journal.markConfirmed(uid, status.statusKey);
    return _finish(confirmedStatus);
  });

  /// Retry status verification or local cleanup in the same app session.
  /// Never submits a second destructive request.
  Future<AccountDeletionResult> checkPendingDeletion() => _exclusive(() async {
    final status = await _journal.read();
    if (status == null || status.uid != _activeUid) {
      throw StateError('No matching in-session deletion');
    }
    return _check(status);
  });

  Future<AccountDeletionResult> _check(AccountDeletionStatus status) async {
    if (status.phase == AccountDeletionPhase.prepared) {
      return AccountDeletionResult.pending;
    }
    if (status.phase == AccountDeletionPhase.submitted) {
      bool completed;
      try {
        completed = await _dependencies.isCompleted(status.uid, status.statusKey);
      } catch (_) {
        completed = false;
      }
      if (!completed) return AccountDeletionResult.pending;
      status = await _journal.markConfirmed(status.uid, status.statusKey);
    }
    return _finish(status);
  }

  Future<AccountDeletionResult> _finish(AccountDeletionStatus status) async {
    if (status.phase == AccountDeletionPhase.confirmed) {
      final current = _dependencies.currentUid;
      if (current != null && current != status.uid) {
        throw StateError('Different account is active');
      }
      if (!_locallyCompleted) {
        await _dependencies.signOut(status.uid);
        if (_dependencies.currentUid != null) throw StateError('Session still active');
        await _dependencies.complete(status.uid);
        _locallyCompleted = true;
      }
      status = await _journal.markCleaned(status.uid, status.statusKey);
    }
    if (status.phase != AccountDeletionPhase.cleaned) {
      throw StateError('Deletion is not confirmed');
    }
    await _journal.clearCleaned(status.uid, status.statusKey);
    _activeUid = null;
    _locallyCompleted = false;
    return AccountDeletionResult.completed;
  }
}
