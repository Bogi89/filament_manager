import 'dart:async';
import 'dart:math';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'guest_analytics_service.dart';

/// Firebase Monitoring 2.0 client.
///
/// Sends events for registered users and previously registered guests.
/// Guest registration is ensured before sending guest events.
///
/// Monitoring failures never interrupt normal app operations.
class MonitoringV2Service {
  MonitoringV2Service({
    FirebaseAuth? auth,
    FirebaseFunctions? functions,
    bool enabled = true,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _functions =
           functions ?? FirebaseFunctions.instanceFor(region: 'europe-west1'),
       _enabled = enabled;

  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;
  final bool _enabled;

  /// Prevents simultaneous guest events from performing duplicate
  /// registration requests.
  static Future<bool>? _guestRegistrationFuture;

  static const Set<String> allowedEvents = <String>{
    'app_started',
    'app_resumed',
    'guest_started',
    'screen_viewed',
    'registration_opened',
    'registration_attempted',
    'registration_completed',
    'email_verified',
    'login_opened',
    'login_completed',
    'filament_added',
    'filament_updated',
    'filament_deleted',
    'spool_added',
    'spool_deleted',
    'calculation_completed',
    'print_job_save_attempted',
    'print_job_saved',
    'print_job_save_failed',
    'print_job_updated',
    'print_job_deleted',
    'trial_started',
    'trial_expired',
    'premium_page_opened',
    'premium_purchase_started',
    'premium_purchase_completed',
  };

  static const Set<String> allowedScreens = <String>{
    'dashboard',
    'filaments',
    'calculator',
    'history',
    'statistics',
    'settings',
  };

  /// Sends an event and returns true only if Firebase confirms storage.
  Future<bool> trackEvent(
    String eventName, {
    String? screenName,
    String? eventId,
    String? guestId,
  }) async {
    if (!_enabled || !allowedEvents.contains(eventName)) {
      return false;
    }

    if (eventName == 'screen_viewed') {
      if (screenName == null || !allowedScreens.contains(screenName)) {
        return false;
      }
    } else if (screenName != null) {
      return false;
    }

    final String id = eventId ?? _createEventId();

    if (!RegExp(r'^[a-zA-Z0-9_-]{16,128}$').hasMatch(id)) {
      return false;
    }

    try {
      final bool authenticated = _auth.currentUser != null;

      final String? effectiveGuestId =
          guestId ??
          (!authenticated
              ? await GuestAnalyticsService.existingGuestId()
              : null);

      if (!authenticated && effectiveGuestId == null) {
        debugPrint('Monitoring V2: guest ID unavailable');
        return false;
      }

      if (authenticated &&
          effectiveGuestId != null &&
          eventName != 'registration_completed') {
        return false;
      }

      if (effectiveGuestId != null &&
          !RegExp(r'^[a-f0-9]{32}$').hasMatch(effectiveGuestId)) {
        return false;
      }

      if (!authenticated) {
        final bool registered = await _ensureGuestRegistration();

        if (!registered) {
          debugPrint('Monitoring V2: guest registration failed');
          return false;
        }
      }

      // Authentication may change while guest registration is running.
      if ((_auth.currentUser != null) != authenticated) {
        debugPrint('Monitoring V2: authentication changed');
        return false;
      }

      final Map<String, dynamic> payload = <String, dynamic>{
        'eventId': id,
        'eventName': eventName,
        'platform': _platformName(),
        'guestId': ?effectiveGuestId,
        if (eventName == 'screen_viewed') 'screenName': screenName,
      };

      final HttpsCallable callable = _functions.httpsCallable(
        'monitoringV2TrackEvent',
      );

      final HttpsCallableResult<dynamic> response = await callable.call(
        payload,
      );

      final dynamic data = response.data;

      if (data is Map && data['recorded'] == true) {
        return true;
      }

      debugPrint(
        'Monitoring V2: event not recorded '
        '(${data is Map ? data['reason'] ?? 'unknown' : 'invalid response'})',
      );

      return false;
    } on FirebaseFunctionsException catch (error) {
      debugPrint('Monitoring V2: ${error.code}');
      return false;
    } catch (error) {
      debugPrint('Monitoring V2: event delivery failed ($error)');
      return false;
    }
  }

  Future<bool> trackScreen(String screenName) {
    return trackEvent('screen_viewed', screenName: screenName);
  }

  /// Ensures that a guest exists in the legacy guestAnalytics collection.
  ///
  /// A shared future prevents concurrent app_started and screen_viewed
  /// events from registering the same guest simultaneously.
  Future<bool> _ensureGuestRegistration() {
    final Future<bool>? pending = _guestRegistrationFuture;

    if (pending != null) {
      return pending;
    }

    final Future<bool> registration = _registerGuest();
    _guestRegistrationFuture = registration;

    unawaited(
      registration.whenComplete(() {
        if (identical(_guestRegistrationFuture, registration)) {
          _guestRegistrationFuture = null;
        }
      }),
    );

    return registration;
  }

  Future<bool> _registerGuest() async {
    try {
      final String? guestId = await GuestAnalyticsService.existingGuestId();

      if (guestId == null) {
        return false;
      }

      if (_auth.currentUser != null) {
        return false;
      }

      final HttpsCallableResult<dynamic> response = await _functions
          .httpsCallable('ensureGuestRegistered')
          .call({'guestId': guestId, 'platform': _platformName()});

      final dynamic data = response.data;

      return data is Map && data['recorded'] == true;
    } on FirebaseFunctionsException catch (error) {
      debugPrint('Monitoring V2: guest registration error (${error.code})');
      return false;
    } catch (error) {
      debugPrint('Monitoring V2: guest registration failed ($error)');
      return false;
    }
  }

  static String _createEventId() {
    final Random random = Random.secure();

    final List<int> bytes = List<int>.generate(16, (_) => random.nextInt(256));

    return bytes
        .map((int value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  static String _platformName() {
    if (kIsWeb) {
      return 'web';
    }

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
