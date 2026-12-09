import 'dart:async';

import 'package:flutter/material.dart';

import '../pages/trial_expired_dependencies.dart';
import '../widgets/account_deletion/account_deletion_entry_dependencies.dart';

/// Coordinates account actions and server-confirmed premium navigation.
class TrialExpiredController {
  TrialExpiredController({required this.dependencies, required this.onChanged,
    required this.navigate}) : _uid = dependencies.currentSession?.uid;

  final TrialExpiredDependencies dependencies;
  final VoidCallback onChanged;
  final VoidCallback navigate;
  final String? _uid;
  bool _disposed = false;
  bool _invalid = false;
  bool _deleting = false;
  bool _switching = false;
  bool _premium = false;
  Timer? _timer;

  bool get sameSession => !_disposed && !_invalid &&
      dependencies.currentSession?.uid == _uid;
  bool get blocked => !sameSession || _deleting || _switching;

  void observeSession(AccountEntrySession? session) {
    if (session?.uid != _uid) {
      invalidate();
    }
  }

  void invalidate() {
    if (_disposed || _invalid) return;
    _invalid = true;
    _timer?.cancel();
    if (!_disposed) onChanged();
  }

  bool beginSwitch() {
    if (blocked || !sameSession) return false;
    _switching = true;
    _timer?.cancel();
    onChanged();
    return true;
  }

  void endSwitch() {
    if (_disposed) return;
    _switching = false;
    onChanged();
    _schedule();
  }

  Future<void> openDeletion(BuildContext context) async {
    if (blocked || !sameSession || _uid == null ||
        dependencies.currentSession?.isAnonymous != false) {
      return;
    }
    _deleting = true;
    _timer?.cancel();
    onChanged();
    try {
      await dependencies.openDeletion(context);
    } finally {
      if (!_disposed) {
        _deleting = false;
        onChanged();
        _schedule();
      }
    }
  }

  void clearPremium() {
    _premium = false;
    _timer?.cancel();
  }

  void confirmPremium() {
    if (!sameSession || _uid == null || _premium) return;
    _premium = true;
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (!_premium || blocked || !sameSession) return;
    _timer = Timer(const Duration(milliseconds: 1500), () {
      if (!blocked && sameSession) navigate();
    });
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }
}

/// Keeps the route lock owned by the page, not by the entry widget.
class TrialDeletionDependencies implements AccountDeletionEntryDependencies {
  TrialDeletionDependencies(this.dependencies, this.controller);
  final TrialExpiredDependencies dependencies;
  final TrialExpiredController controller;

  @override
  AccountEntrySession? get currentSession => dependencies.currentSession;

  @override
  Stream<AccountEntrySession?> authStateChanges() => dependencies.authStateChanges();

  @override
  Future<void> openDeletion(BuildContext context) => controller.openDeletion(context);
}
