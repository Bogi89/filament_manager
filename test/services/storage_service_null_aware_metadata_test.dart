import 'package:filament_manager_v2/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const uid = 'account';
  const key = 'pending_cloud_inventory_v1_account';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('regular pending backup omits null fingerprint and preserves revision zero',
      () async {
    await StorageService.savePendingCloudInventory(
      uid: uid,
      expectedRevision: 0,
      filaments: [],
      jobs: [],
    );
    final prefs = await SharedPreferences.getInstance();
    // Exact JSON string is important: the storage service compares snapshots
    // byte-for-byte, including key order and omitted optional values.
    expect(
      prefs.getString(key),
      '{"uid":"account","expectedRevision":0,"origin":"regular",'
      '"filaments":[],"jobs":[]}',
    );
    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: uid,
        expectedRevision: 0,
        origin: 'regular',
        filaments: [],
        jobs: [],
      ),
      isTrue,
    );
    expect(prefs.containsKey(key), isFalse);
  });

  test('guest-import metadata preserves all non-null fields and their order',
      () async {
    await StorageService.savePendingCloudInventory(
      uid: uid,
      expectedRevision: 7,
      origin: 'guestImport',
      guestSourceFingerprint: 'source',
      filaments: [],
      jobs: [],
    );
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(key),
      '{"uid":"account","expectedRevision":7,"origin":"guestImport",'
      '"guestSourceFingerprint":"source","filaments":[],"jobs":[]}',
    );
    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: uid,
        expectedRevision: 7,
        origin: 'guestImport',
        filaments: [],
        jobs: [],
      ),
      isFalse,
    );
    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: uid,
        expectedRevision: 7,
        origin: 'guestImport',
        guestSourceFingerprint: 'source',
        filaments: [],
        jobs: [],
      ),
      isTrue,
    );
  });

  test('legacy backup without optional metadata is still matched exactly',
      () async {
    final prefs = await SharedPreferences.getInstance();
    const legacy = '{"uid":"account","filaments":[],"jobs":[]}';
    await prefs.setString(key, legacy);

    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: uid,
        expectedRevision: 0,
        filaments: [],
        jobs: [],
      ),
      isFalse,
    );
    expect(prefs.getString(key), legacy);
    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: uid,
        expectedRevision: null,
        filaments: [],
        jobs: [],
      ),
      isTrue,
    );
    expect(prefs.containsKey(key), isFalse);
  });
}
