import 'dart:math';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GuestAnalyticsService {
  GuestAnalyticsService._();

  static const String _guestAnalyticsIdKey = 'guest_analytics_id';
  static const String _pendingFilamentStatusKey =
      'guest_pending_filament_status';
  static const String _pendingModeKey = 'guest_pending_filament_mode';
  static const String _pendingRevisionKey = 'guest_pending_filament_revision';
  static const String _guestMode = 'guest';
  static const String _transferMode = 'transfer';

  static Future<void> _filamentStatusQueue = Future<void>.value();

  static final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'europe-west1',
  );

  /// Returns an existing anonymous ID without creating a new guest.
  /// Used to link a successful Firebase registration to its guest history.
  static Future<String?> existingGuestId() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final id = preferences.getString(_guestAnalyticsIdKey);
      return id != null && _isValidGuestId(id) ? id : null;
    } catch (error) {
      debugPrint('Guest analytics ID unavailable: $error');
      return null;
    }
  }

  static Future<void> trackGuestStart() async {
    try {
      if (FirebaseAuth.instance.currentUser != null) return;
      final guestId = await _getOrCreateGuestId();
      if (FirebaseAuth.instance.currentUser != null) return;
      await _functions.httpsCallable('trackGuestStart').call({
        'guestId': guestId,
        'platform': _platformName,
      });
    } catch (error) {
      debugPrint('Guest analytics could not be recorded: $error');
    }
  }

  static Future<void> ensureGuestRegistered() async {
    try {
      if (FirebaseAuth.instance.currentUser != null) return;
      final guestId = await _getOrCreateGuestId();
      if (FirebaseAuth.instance.currentUser != null) return;
      await _ensureGuestRegisteredById(guestId);
    } catch (error) {
      debugPrint('Guest registration could not be ensured: $error');
    }
  }

  static Future<void> trackGuestActivity() async {
    try {
      if (FirebaseAuth.instance.currentUser != null) return;
      final guestId = await _getOrCreateGuestId();
      if (FirebaseAuth.instance.currentUser != null) return;
      await _functions.httpsCallable('trackGuestActivity').call({
        'guestId': guestId,
        'platform': _platformName,
      });
    } catch (error) {
      debugPrint('Guest activity could not be recorded: $error');
    }
  }

  static Future<void> trackRegisteredUserActivity() async {
    try {
      if (FirebaseAuth.instance.currentUser == null) return;
      await _functions.httpsCallable('trackRegisteredUserActivity').call();
    } catch (error) {
      debugPrint('Registered user activity could not be recorded: $error');
    }
  }

  /// Erfasst einen regulären Gastbestand. Eine Kontoübernahme verwendet
  /// ausschließlich completeGuestAccountTransfer().
  static Future<void> trackGuestFilamentStatus({
    required bool hasFilaments,
  }) async {
    if (FirebaseAuth.instance.currentUser != null) return;
    await _queueStatus(hasFilaments: hasFilaments, mode: _guestMode);
  }

  /// Nach erfolgreichem Cloud-Speichern und Löschen der lokalen Gastdaten:
  /// nur einen bereits existierenden Gastdatensatz auf leer setzen.
  /// Eine neue Gast-ID oder Gastregistrierung wird nicht erzeugt.
  static Future<void> completeGuestAccountTransfer() async {
    if (FirebaseAuth.instance.currentUser == null) return;
    final preferences = await SharedPreferences.getInstance();
    final guestId = preferences.getString(_guestAnalyticsIdKey);
    if (guestId == null || !_isValidGuestId(guestId)) return;
    await _queueStatus(hasFilaments: false, mode: _transferMode);
  }

  static Future<void> _queueStatus({
    required bool hasFilaments,
    required String mode,
  }) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final revision = (preferences.getInt(_pendingRevisionKey) ?? 0) + 1;
      await preferences.setBool(_pendingFilamentStatusKey, hasFilaments);
      await preferences.setString(_pendingModeKey, mode);
      await preferences.setInt(_pendingRevisionKey, revision);
      await retryPendingFilamentStatus();
    } catch (error) {
      debugPrint('Guest filament status could not be queued: $error');
    }
  }

  static Future<void> retryPendingFilamentStatus() {
    _filamentStatusQueue = _filamentStatusQueue
        .catchError((Object error) {
          debugPrint('Previous guest status attempt failed: $error');
        })
        .then((_) => _sendPendingFilamentStatus());
    return _filamentStatusQueue;
  }

  static Future<void> _sendPendingFilamentStatus() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final hasFilaments = preferences.getBool(_pendingFilamentStatusKey);
      if (hasFilaments == null) return;

      // Alte Einträge ohne Modus gelten ausschließlich als Gastmeldung.
      final mode = preferences.getString(_pendingModeKey) ?? _guestMode;
      final revision = preferences.getInt(_pendingRevisionKey) ?? 0;
      final authenticated = FirebaseAuth.instance.currentUser != null;

      if (mode == _transferMode) {
        if (hasFilaments || !authenticated) return;
      } else if (mode == _guestMode) {
        if (authenticated) return;
      } else {
        return;
      }

      String? guestId = preferences.getString(_guestAnalyticsIdKey);
      if (mode == _transferMode) {
        if (guestId == null || !_isValidGuestId(guestId)) return;
      } else {
        if (guestId == null || !_isValidGuestId(guestId)) {
          guestId = await _getOrCreateGuestId();
        }
        if (FirebaseAuth.instance.currentUser != null) return;
        await _ensureGuestRegisteredById(guestId);
      }

      if (!_isSamePending(preferences, hasFilaments, mode, revision)) return;
      if (mode == _guestMode && FirebaseAuth.instance.currentUser != null) {
        return;
      }
      if (mode == _transferMode && FirebaseAuth.instance.currentUser == null) {
        return;
      }

      final response = await _functions
          .httpsCallable('trackGuestFilamentStatus')
          .call({'guestId': guestId, 'hasFilaments': hasFilaments});
      final data = response.data;
      if (data is! Map || data['recorded'] != true) {
        debugPrint('Guest filament status not recorded; pending retained.');
        return;
      }

      if (_isSamePending(preferences, hasFilaments, mode, revision)) {
        await preferences.remove(_pendingFilamentStatusKey);
        await preferences.remove(_pendingModeKey);
      }
    } catch (error) {
      debugPrint('Pending guest filament status retry failed: $error');
    }
  }

  static bool _isSamePending(
    SharedPreferences preferences,
    bool hasFilaments,
    String mode,
    int revision,
  ) {
    return preferences.getBool(_pendingFilamentStatusKey) == hasFilaments &&
        (preferences.getString(_pendingModeKey) ?? _guestMode) == mode &&
        (preferences.getInt(_pendingRevisionKey) ?? 0) == revision;
  }

  static Future<void> _ensureGuestRegisteredById(String guestId) async {
    await _functions.httpsCallable('ensureGuestRegistered').call({
      'guestId': guestId,
      'platform': _platformName,
    });
  }

  static Future<String> _getOrCreateGuestId() async {
    final preferences = await SharedPreferences.getInstance();
    final existingId = preferences.getString(_guestAnalyticsIdKey);
    if (existingId != null && _isValidGuestId(existingId)) return existingId;
    final guestId = _generateGuestId();
    await preferences.setString(_guestAnalyticsIdKey, guestId);
    return guestId;
  }

  static bool _isValidGuestId(String guestId) {
    return RegExp(r'^[a-f0-9]{32}$').hasMatch(guestId);
  }

  static String _generateGuestId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  static String get _platformName {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.linux:
        return 'linux';
      case TargetPlatform.fuchsia:
        return 'fuchsia';
    }
  }
}
