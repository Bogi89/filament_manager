import 'package:shared_preferences/shared_preferences.dart';

/// Compatibility adapter for removed legacy guest monitoring.
///
/// None of these methods sends data or creates a guest identifier.
/// Actual guest filament/job transfer is performed by AppState and is not
/// affected by disabling analytics.
class GuestAnalyticsService {
  GuestAnalyticsService._();

  static const List<String> _legacyKeys = <String>[
    'guest_analytics_id',
    'guest_pending_filament_status',
    'guest_pending_filament_mode',
    'guest_pending_filament_revision',
  ];

  static Future<void> trackGuestStart() async {}

  static Future<void> ensureGuestRegistered() async {}

  static Future<void> trackGuestActivity() async {}

  static Future<void> trackRegisteredUserActivity() async {}

  static Future<void> trackGuestFilamentStatus({
    required bool hasFilaments,
  }) async {}

  static Future<void> completeGuestAccountTransfer() async {}

  static Future<void> retryPendingFilamentStatus() async {}

  /// Best-effort local cleanup. Failed removals are retried on the next start.
  /// No identifiers are created and no data is sent to a server.
  static Future<void> clearLegacyAnalyticsData({
    Future<SharedPreferences> Function()? loadPreferences,
    Future<bool> Function(SharedPreferences, String)? removePreference,
  }) async {
    try {
      final preferences =
          await (loadPreferences ?? SharedPreferences.getInstance)();
      for (final key in _legacyKeys) {
        try {
          if (preferences.containsKey(key)) {
            await (removePreference ?? _removePreference)(preferences, key);
          }
        } catch (_) {
          // Continue with the remaining keys; retry on the next startup.
        }
      }
    } catch (_) {
      // Local preference failures must not prevent application startup.
    }
  }

  static Future<bool> _removePreference(
    SharedPreferences preferences,
    String key,
  ) => preferences.remove(key);
}
