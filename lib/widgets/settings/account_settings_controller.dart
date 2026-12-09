import 'dart:async';

import 'package:flutter/material.dart';

import '../../auth/widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'account_settings_dependencies.dart';

class AccountSettingsController {
  AccountSettingsController({required this.dependencies, required this.onChanged}) {
    _session = dependencies.currentSession;
    _subscription = dependencies.authStateChanges().listen(_update,
        onError: (Object error, StackTrace stack) {
      _streamFailed = true;
      _generation++;
      _notify();
    });
  }

  final AccountSettingsDependencies dependencies;
  final VoidCallback onChanged;
  late final StreamSubscription<AccountEntrySession?> _subscription;
  AccountEntrySession? _session;
  int _generation = 0;
  bool _streamFailed = false;
  bool _disposed = false;
  bool _busy = false;
  bool _signingOut = false;
  bool _expectedSignOut = false;

  static bool _same(AccountEntrySession? a, AccountEntrySession? b) =>
      a?.uid == b?.uid && a?.isAnonymous == b?.isAnonymous;

  int get generation => _generation;
  AccountEntrySession? get session => _session;
  bool get available => !_disposed && !_streamFailed &&
      _same(_session, dependencies.currentSession);
  bool get blocked => _busy || !available;

  void _notify() {
    if (!_disposed) {
      onChanged();
    }
  }

  void _update(AccountEntrySession? next) {
    if (_disposed) {
      return;
    }
    if (_streamFailed || !_same(_session, next)) {
      if (!_streamFailed && _signingOut && !_expectedSignOut &&
          _session != null && next == null) {
        _expectedSignOut = true;
      } else {
        _generation++;
      }
    }
    _streamFailed = false;
    _session = next;
    _notify();
  }

  bool _begin(int generation) {
    if (blocked || generation != _generation) {
      return false;
    }
    _busy = true;
    _notify();
    return true;
  }

  bool _valid(int generation) => available && generation == _generation;

  void _finish() {
    _busy = false;
    _signingOut = false;
    _expectedSignOut = false;
    _notify();
  }

  Future<void> openGuest(int generation, Future<void> Function() open) async {
    if (_session != null || !_begin(generation)) {
      return;
    }
    try {
      await open();
    } finally {
      _finish();
    }
  }

  Future<void> openDeletion(int generation, BuildContext context) async {
    if (_session?.isAnonymous != false || !_begin(generation)) {
      return;
    }
    try {
      await dependencies.openDeletion(context);
    } finally {
      _finish();
    }
  }

  Future<void> signOut(int generation, String uid, {
    required VoidCallback onSuccess,
    required void Function(Object) onError,
  }) async {
    if (_session?.uid != uid || !_begin(generation)) {
      return;
    }
    try {
      await dependencies.disableGuestMode();
      if (!_valid(generation)) {
        return;
      }
      _signingOut = true;
      await dependencies.signOut(uid);
      if (!_disposed && !_streamFailed && generation == _generation &&
          dependencies.currentSession == null) {
        onSuccess();
      }
    } catch (error) {
      if (_valid(generation)) {
        onError(error);
      }
    } finally {
      _finish();
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
  }
}

class SettingsDeletionDependencies implements AccountDeletionEntryDependencies {
  SettingsDeletionDependencies(this.controller, this.generation);
  final AccountSettingsController controller;
  final int generation;

  @override
  AccountEntrySession? get currentSession => controller.dependencies.currentSession;

  @override
  Stream<AccountEntrySession?> authStateChanges() =>
      controller.dependencies.authStateChanges();

  @override
  Future<void> openDeletion(BuildContext context) =>
      controller.openDeletion(generation, context);
}
