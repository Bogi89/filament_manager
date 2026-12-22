import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:filament_manager_v2/services/guest_analytics_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const legacy = <String, Object>{
    'guest_analytics_id': 'old-id',
    'guest_pending_filament_status': true,
    'guest_pending_filament_mode': 'old-mode',
    'guest_pending_filament_revision': 4,
  };
  const retained = <String, Object>{
    'filaments_data': 'filaments',
    'jobs_data': 'jobs',
    'guest_inventory_v2': 'inventory',
    'pending_cloud_inventory_v1_test': 'backup',
    'theme': 'dark',
    'locale': 'de',
    'guest_analytics_id_other': 'unrelated',
  };

  setUp(() {
    SharedPreferences.setMockInitialValues({...legacy, ...retained});
  });

  test('removes only the four obsolete preferences', () async {
    await GuestAnalyticsService.clearLegacyAnalyticsData();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), retained.keys.toSet());
    for (final entry in retained.entries) {
      expect(prefs.get(entry.key), entry.value);
    }
  });

  test('repeated cleanup does not perform additional removals', () async {
    await GuestAnalyticsService.clearLegacyAnalyticsData();
    var calls = 0;
    await GuestAnalyticsService.clearLegacyAnalyticsData(
      removePreference: (prefs, key) async {
        calls++;
        return prefs.remove(key);
      },
    );
    expect(calls, 0);
  });

  test('preference initialization failure does not escape', () async {
    await expectLater(
      GuestAnalyticsService.clearLegacyAnalyticsData(
        loadPreferences: () async => throw StateError('unavailable'),
      ),
      completes,
    );
  });

  test('failed removal does not prevent remaining cleanup and retry', () async {
    await GuestAnalyticsService.clearLegacyAnalyticsData(
      removePreference: (prefs, key) async {
        if (key == 'guest_analytics_id') throw StateError('unavailable');
        if (key == 'guest_pending_filament_status') return false;
        return prefs.remove(key);
      },
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {
      ...retained.keys,
      'guest_analytics_id',
      'guest_pending_filament_status',
    });
    await GuestAnalyticsService.clearLegacyAnalyticsData();
    expect(prefs.getKeys(), retained.keys.toSet());
  });
}
