import 'dart:math';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../config/app_environment.dart';


/// Datensparsamer Monitoring-V2-Client.
///
/// Erfasst keine dauerhaften Gastkennungen oder individuellen Nutzungsprofile.
/// Registrierungen, E-Mail-Verifizierung und Käufe dürfen ausschließlich
/// anhand vertrauenswürdiger serverseitiger Daten ausgewertet werden.
/// Standardmäßig deaktiviert; Aktivierung erst nach Datenschutzfreigabe.
/// Monitoring-Fehler unterbrechen die App nicht.
class MonitoringV2Service {
  MonitoringV2Service({
    FirebaseAuth? auth,
    FirebaseFunctions? functions,
    bool enabled = false,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _functions =
           functions ?? FirebaseFunctions.instanceFor(region: 'europe-west1'),
       _enabled = enabled && AppEnvironment.isProduction;

  final FirebaseAuth _auth;
  final FirebaseFunctions _functions;
  final bool _enabled;

  static const Set<String> allowedEvents = <String>{
    'app_started',
    'app_resumed',
    'guest_started',
    'screen_viewed',
    'registration_opened',
    'registration_attempted',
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
    'premium_page_opened',
    'premium_purchase_started',
  };

  static const Set<String> _guestEvents = <String>{
    'guest_started', 'app_started', 'app_resumed', 'screen_viewed',
    'registration_opened', 'registration_attempted', 'filament_added',
    'filament_updated', 'filament_deleted', 'spool_added', 'spool_deleted',
    'calculation_completed', 'print_job_save_attempted', 'print_job_saved',
    'print_job_save_failed', 'print_job_updated', 'print_job_deleted',
    'premium_page_opened',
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

      // No persistent guest identifier or legacy guest registration.
      if (!authenticated && !_guestEvents.contains(eventName)) {
        return false;
      }

      final Map<String, dynamic> payload = <String, dynamic>{
        'eventId': id,
        'eventName': eventName,
        'platform': _platformName(),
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
    } catch (_) {
      debugPrint('Monitoring V2: event delivery failed.');
      return false;
    }
  }

  Future<bool> trackScreen(String screenName) {
    return trackEvent('screen_viewed', screenName: screenName);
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
