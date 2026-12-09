import 'dart:async';

import 'package:flutter/material.dart';

import '../pages/verify_email_dependencies.dart';
import '../widgets/account_deletion/account_deletion_entry_dependencies.dart';

enum VerifyEmailResult { ignored, notVerified, resent, checkFailed, sendFailed }
enum VerifyEmailAction { idle, checking, resending, deleting, navigating }

class VerifyEmailController {
  VerifyEmailController({required this.dependencies, required this.onChanged})
      : _uid = dependencies.currentSession?.uid {
    _subscription = dependencies.authStateChanges().listen(
      (session) {
        if (session?.uid != _uid || session?.isAnonymous != false) {
          _invalidate();
        }
      },
      onError: (Object error) => _invalidate(),
    );
  }

  final VerifyEmailDependencies dependencies;
  final VoidCallback onChanged;
  final String? _uid;
  late final StreamSubscription<AccountEntrySession?> _subscription;
  bool _disposed = false;
  bool _invalid = false;
  VerifyEmailAction _action = VerifyEmailAction.idle;

  VerifyEmailAction get action => _action;
  bool get sameSession => !_disposed && !_invalid && _uid != null &&
      dependencies.currentSession?.uid == _uid &&
      dependencies.currentSession?.isAnonymous == false;
  bool get busy => !sameSession || _action != VerifyEmailAction.idle;

  void _invalidate() {
    if (_disposed || _invalid) return;
    _invalid = true;
    onChanged();
  }

  bool _begin(VerifyEmailAction action) {
    if (busy) return false;
    _action = action;
    onChanged();
    return true;
  }

  void _finish() {
    if (_disposed || _action == VerifyEmailAction.navigating) return;
    _action = VerifyEmailAction.idle;
    onChanged();
  }

  Future<VerifyEmailResult> check({required bool Function() navigate}) async {
    if (!_begin(VerifyEmailAction.checking)) return VerifyEmailResult.ignored;
    try {
      final verified = await dependencies.reloadEmailVerification(_uid!);
      if (!sameSession) return VerifyEmailResult.ignored;
      if (!verified) return VerifyEmailResult.notVerified;
      await dependencies.disableGuestMode();
      if (!sameSession) return VerifyEmailResult.ignored;
      _action = VerifyEmailAction.navigating;
      onChanged();
      if (!navigate()) {
        _action = VerifyEmailAction.checking;
      }
      return VerifyEmailResult.ignored;
    } catch (_) {
      if (_action == VerifyEmailAction.navigating) {
        _action = VerifyEmailAction.checking;
      }
      return sameSession ? VerifyEmailResult.checkFailed : VerifyEmailResult.ignored;
    } finally {
      _finish();
    }
  }

  Future<VerifyEmailResult> resend() async {
    if (!_begin(VerifyEmailAction.resending)) return VerifyEmailResult.ignored;
    try {
      await dependencies.sendVerificationEmail(_uid!);
      return sameSession ? VerifyEmailResult.resent : VerifyEmailResult.ignored;
    } catch (_) {
      return sameSession ? VerifyEmailResult.sendFailed : VerifyEmailResult.ignored;
    } finally {
      _finish();
    }
  }

  Future<void> openDeletion(BuildContext context) async {
    if (!_begin(VerifyEmailAction.deleting)) return;
    try {
      await dependencies.openDeletion(context);
    } finally {
      _finish();
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
  }
}

class VerifyEmailDeletionDependencies implements AccountDeletionEntryDependencies {
  VerifyEmailDeletionDependencies(this.dependencies, this.controller);
  final VerifyEmailDependencies dependencies;
  final VerifyEmailController controller;

  @override
  AccountEntrySession? get currentSession => dependencies.currentSession;

  @override
  Stream<AccountEntrySession?> authStateChanges() => dependencies.authStateChanges();

  @override
  Future<void> openDeletion(BuildContext context) => controller.openDeletion(context);
}
