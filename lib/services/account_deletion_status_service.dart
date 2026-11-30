import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

enum AccountDeletionPhase { prepared, submitted, confirmed, cleaned }

class AccountDeletionStatus {
  const AccountDeletionStatus._(this.uid, this.statusKey, this.createdAt, this.phase);

  final String uid;
  final String statusKey;
  final DateTime createdAt;
  final AccountDeletionPhase phase;

  Map<String, Object> toJson() => {
    'version': 1,
    'uid': uid,
    'statusKey': statusKey,
    'createdAt': createdAt.toIso8601String(),
    'phase': phase.name,
  };

  factory AccountDeletionStatus.fromJson(Map<String, dynamic> json) {
    final uid = json['uid'];
    final key = json['statusKey'];
    if (json['version'] != 1 || uid is! String || uid.trim().isEmpty ||
        key is! String || !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(key)) {
      throw const FormatException('Invalid account deletion status');
    }
    return AccountDeletionStatus._(uid, key,
      DateTime.parse(json['createdAt'] as String).toUtc(),
      AccountDeletionPhase.values.byName(json['phase'] as String));
  }
}

abstract interface class AccountDeletionStatusStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

class _PreferencesStatusStore implements AccountDeletionStatusStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<String?> getString(String key) => _preferences.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}

/// Local recovery journal. Not a server-side authorization or deletion lock.
/// Use one instance per application isolate. Persist submitted before sending
/// any deletion request. Never infer confirmation from a transport error.
class AccountDeletionStatusService {
  AccountDeletionStatusService({AccountDeletionStatusStore? store})
    : _preferences = store ?? _PreferencesStatusStore();

  static const storageKey = 'account_deletion_status_v1';
  final AccountDeletionStatusStore _preferences;
  Future<void> _tail = Future<void>.value();

  Future<T> _exclusive<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object error, StackTrace stack) {});
    return result;
  }

  Future<AccountDeletionStatus?> _read() async {
    final raw = await _preferences.getString(storageKey);
    if (raw == null) return null;
    return AccountDeletionStatus.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<AccountDeletionStatus?> read() => _exclusive(_read);

  Future<void> _write(AccountDeletionStatus status) async {
    await _preferences.setString(storageKey, jsonEncode(status.toJson()));
    final saved = await _read();
    if (saved == null || saved.uid != status.uid ||
        saved.statusKey != status.statusKey || saved.phase != status.phase) {
      throw StateError('Account deletion status could not be verified');
    }
  }

  Future<AccountDeletionStatus> prepare(String uid) => _exclusive(() async {
    if (uid.trim().isEmpty || uid != uid.trim()) {
      throw ArgumentError.value(uid, 'uid', 'Invalid UID');
    }
    if (await _read() != null) throw StateError('Deletion journal already exists');
    final random = Random.secure();
    final key = base64UrlEncode(List<int>.generate(32, (_) => random.nextInt(256))).replaceAll('=', '');
    final status = AccountDeletionStatus._(uid, key, DateTime.now().toUtc(), AccountDeletionPhase.prepared);
    await _write(status);
    return status;
  });

  Future<AccountDeletionStatus> _advance(String uid, String key, AccountDeletionPhase from, AccountDeletionPhase to) => _exclusive(() async {
    final current = await _require(uid, key);
    if (current.phase == to) return current;
    if (current.phase != from) throw StateError('Invalid deletion phase transition');
    final next = AccountDeletionStatus._(uid, key, current.createdAt, to);
    await _write(next);
    return next;
  });

  Future<AccountDeletionStatus> _require(String uid, String key) async {
    final current = await _read();
    if (current == null || current.uid != uid || current.statusKey != key) {
      throw StateError('Deletion journal does not match');
    }
    return current;
  }

  Future<AccountDeletionStatus> markSubmitted(String uid, String key) =>
      _advance(uid, key, AccountDeletionPhase.prepared, AccountDeletionPhase.submitted);

  /// Only call after authoritative server confirmation.
  Future<AccountDeletionStatus> markConfirmed(String uid, String key) =>
      _advance(uid, key, AccountDeletionPhase.submitted, AccountDeletionPhase.confirmed);

  /// Only call after successful local cleanup.
  Future<AccountDeletionStatus> markCleaned(String uid, String key) =>
      _advance(uid, key, AccountDeletionPhase.confirmed, AccountDeletionPhase.cleaned);

  Future<void> cancelPrepared(String uid, String key) =>
      _remove(uid, key, AccountDeletionPhase.prepared);

  Future<void> clearCleaned(String uid, String key) =>
      _remove(uid, key, AccountDeletionPhase.cleaned);

  Future<void> _remove(String uid, String key, AccountDeletionPhase allowed) => _exclusive(() async {
    final current = await _require(uid, key);
    if (current.phase != allowed) throw StateError('Deletion journal must be retained');
    await _preferences.remove(storageKey);
    if (await _read() != null) throw StateError('Deletion journal removal failed');
  });
}
