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

  /// Removes only obsolete analytics preferences; never touches guest data.
  static Future<void> clearLegacyAnalyticsData() async {
    final preferences = await SharedPreferences.getInstance();
    for (final key in _legacyKeys) {
      await preferences.remove(key);
    }
  }
}
