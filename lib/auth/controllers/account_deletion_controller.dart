import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../services/account_deletion_dependencies.dart';
import '../../services/account_deletion_service.dart';
import '../../services/account_deletion_status_service.dart';
import '../widgets/account_deletion_startup_dependencies.dart';

enum AccountDeletionUiPhase { idle, submitting, handingOff, completed, recovery, blocked }
enum AccountDeletionUiError { authentication, cancelled, sessionChanged, unavailable, recoveryRequired }

typedef SubmitAccountDeletion = Future<AccountDeletionResult> Function({
  required DeletionAuthentication authentication,
  required bool confirmed,
  String? password,
});

/// Owns UI state only. The deletion service owns the journal and server calls.
class AccountDeletionController extends ChangeNotifier {
  AccountDeletionController({
    required this.uid,
    required Set<DeletionAuthentication> methods,
    required String? Function() currentUid,
    required Future<AccountDeletionStatus?> Function() readJournal,
    required SubmitAccountDeletion submit,
    required Future<void> Function() enterRecovery,
  }) : methods = Set.unmodifiable(methods),
       _currentUid = currentUid,
       _readJournal = readJournal,
       _submit = submit,
       _enterRecovery = enterRecovery;

  factory AccountDeletionController.firebase({
    required AccountDeletionService service,
    required AccountDeletionRecoveryHandoff handoff,
  }) {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user == null) throw StateError('No signed-in account');
    final providers = user.providerData.map((p) => p.providerId).toSet();
    final journal = AccountDeletionStatusService();
    return AccountDeletionController(
      uid: user.uid,
      methods: {
        if (providers.contains('password')) DeletionAuthentication.password,
        if (providers.contains('google.com')) DeletionAuthentication.google,
      },
      currentUid: () => auth.currentUser?.uid,
      readJournal: journal.read,
      submit: service.deleteAccount,
      enterRecovery: handoff.enterRecovery,
    );
  }

  final String uid;
  final Set<DeletionAuthentication> methods;
  final String? Function() _currentUid;
  final Future<AccountDeletionStatus?> Function() _readJournal;
  final SubmitAccountDeletion _submit;
  final Future<void> Function() _enterRecovery;
  AccountDeletionUiPhase _phase = AccountDeletionUiPhase.idle;
  AccountDeletionUiError? _error;
  bool _confirmed = false;
  bool _disposed = false;

  AccountDeletionUiPhase get phase => _phase;
  AccountDeletionUiError? get error => _error;
  bool get confirmed => _confirmed;
  bool get canLeave => _phase == AccountDeletionUiPhase.idle;
  bool get canSubmit => !_disposed && canLeave && _confirmed && methods.isNotEmpty;

  void _publish() {
    if (!_disposed) notifyListeners();
  }

  void setConfirmed(bool value) {
    if (_disposed || !canLeave || _confirmed == value) return;
    _confirmed = value;
    _error = null;
    _publish();
  }

  Future<void> submit(DeletionAuthentication method, {String? password}) async {
    if (!canSubmit || !methods.contains(method)) return;
    if (method == DeletionAuthentication.password &&
        (password == null || password.isEmpty)) {
      return;
    }
    _phase = AccountDeletionUiPhase.submitting;
    _error = null;
    _confirmed = false;
    _publish();
    AccountDeletionResult result;
    try {
      if (await _readJournal() != null) {
        await _handoff(completed: false);
        return;
      }
      if (_disposed || _currentUid() != uid) {
        _phase = AccountDeletionUiPhase.idle;
        _error = AccountDeletionUiError.sessionChanged;
        _publish();
        return;
      }
      result = await _submit(authentication: method, confirmed: true,
        password: method == DeletionAuthentication.password ? password : null);
    } catch (error) {
      // Only recognized authentication failures with a verified empty journal
      // and the original session may return to the editable form.
      final authError = _authenticationError(error);
      if (authError != null) {
        try {
          if (await _readJournal() == null && _currentUid() == uid) {
            _phase = AccountDeletionUiPhase.idle;
            _error = authError;
            _publish();
            return;
          }
        } catch (_) {
          // Unreadable journal: fail closed through the startup gate.
        }
      }
      await _handoff(completed: false);
      return;
    }
    await _handoff(completed: result == AccountDeletionResult.completed);
  }

  AccountDeletionUiError? _authenticationError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'wrong-password':
        case 'invalid-credential':
        case 'invalid-login-credentials':
        case 'user-mismatch':
          return AccountDeletionUiError.authentication;
        case 'popup-closed-by-user':
        case 'cancelled-popup-request':
          return AccountDeletionUiError.cancelled;
        case 'network-request-failed':
        case 'too-many-requests':
        case 'popup-blocked':
          return AccountDeletionUiError.unavailable;
      }
    }
    if (error is GoogleSignInException &&
        error.code == GoogleSignInExceptionCode.canceled) {
      return AccountDeletionUiError.cancelled;
    }
    return null;
  }

  Future<void> _handoff({required bool completed}) async {
    _phase = AccountDeletionUiPhase.handingOff;
    _publish();
    try {
      await _enterRecovery();
      _phase = completed ? AccountDeletionUiPhase.completed : AccountDeletionUiPhase.recovery;
    } catch (_) {
      _phase = AccountDeletionUiPhase.blocked;
      _error = AccountDeletionUiError.recoveryRequired;
    }
    _publish();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
