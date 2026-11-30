import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:filament_manager_v2/models/filament.dart';
import 'package:filament_manager_v2/models/print_job.dart';
import 'package:filament_manager_v2/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Filament filament(String id) => Filament(
        id: id,
        brand: 'Test',
        material: 'PLA',
        variant: 'Basic',
        diameter: 1.75,
        totalWeight: 1000,
        remainingWeight: 800,
        price: 20,
        nozzleTemp: 210,
        bedTemp: 60,
        color: Colors.blue,
      );

  PrintJob job(String name) => PrintJob(
        projectName: name,
        filamentBrand: 'Test',
        material: 'PLA',
        variant: 'Basic',
        color: Colors.blue,
        weightUsed: 20,
        printMinutes: 60,
        totalCost: 1,
        date: DateTime.utc(2026, 11, 19),
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Legacy-Gastdaten werden ohne Migration gelesen', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      StorageService.filamentsKey,
      jsonEncode([filament('legacy').toJson()]),
    );
    await prefs.setString(
      StorageService.jobsKey,
      jsonEncode([job('Alt').toJson()]),
    );
    final inventory = await StorageService.loadInventory();
    expect(inventory.filaments.single.id, 'legacy');
    expect(inventory.jobs.single.projectName, 'Alt');
  });

  test('Filamente und Jobs werden gemeinsam gespeichert', () async {
    await StorageService.saveInventory(
      filaments: [filament('a')],
      jobs: [job('Druck')],
    );
    final inventory = await StorageService.loadInventory();
    expect(inventory.filaments.single.id, 'a');
    expect(inventory.jobs.single.projectName, 'Druck');
  });

  test('Parallele Teil-Speicherungen verlieren keine Daten', () async {
    await Future.wait([
      StorageService.saveFilaments([filament('parallel')]),
      StorageService.saveJobs([job('Parallel')]),
    ]);
    final inventory = await StorageService.loadInventory();
    expect(inventory.filaments.single.id, 'parallel');
    expect(inventory.jobs.single.projectName, 'Parallel');
  });

  test('Geänderte Gastdaten werden nicht gelöscht', () async {
    final original = filament('original');
    await StorageService.saveInventory(filaments: [original], jobs: []);
    await StorageService.saveInventory(
      filaments: [original, filament('new')],
      jobs: [],
    );
    expect(
      await StorageService.clearLocalDataIfUnchanged(
        filaments: [original],
        jobs: [],
      ),
      isFalse,
    );
    expect((await StorageService.loadInventory()).filaments.length, 2);
  });

  test('Unveränderte Gastdaten können bereinigt werden', () async {
    final original = filament('original');
    await StorageService.saveInventory(filaments: [original], jobs: []);
    expect(
      await StorageService.clearLocalDataIfUnchanged(
        filaments: [original],
        jobs: [],
      ),
      isTrue,
    );
    expect((await StorageService.loadInventory()).filaments, isEmpty);
  });

  test('Cloud-Sicherungen sind pro Benutzer getrennt', () async {
    await StorageService.savePendingCloudInventory(
      uid: 'account-a', expectedRevision: 0, filaments: [filament('a')], jobs: [],
    );
    await StorageService.savePendingCloudInventory(
      uid: 'account-b', expectedRevision: 0, filaments: [filament('b')], jobs: [],
    );
    expect(
      (await StorageService.loadPendingCloudInventory('account-a'))!
          .filaments.single.id,
      'a',
    );
    expect(
      (await StorageService.loadPendingCloudInventory('account-b'))!
          .filaments.single.id,
      'b',
    );
  });

  test('Abweichende unbestätigte Sicherung bleibt geschützt', () async {
    await StorageService.savePendingCloudInventory(
      uid: 'account', expectedRevision: 2, filaments: [filament('old')], jobs: [],
    );
    await expectLater(
      StorageService.savePendingCloudInventory(
        uid: 'account', expectedRevision: 2, filaments: [filament('new')], jobs: [],
      ),
      throwsStateError,
    );
    expect(
      (await StorageService.loadPendingCloudInventory('account'))!
          .filaments.single.id,
      'old',
    );
  });

  test('Nur bestätigte Sicherung wird gelöscht', () async {
    final old = filament('old');
    await StorageService.savePendingCloudInventory(
      uid: 'account', expectedRevision: 2, filaments: [old], jobs: [],
    );
    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: 'account', expectedRevision: 2, origin: 'regular', filaments: [filament('other')], jobs: [],
      ),
      isFalse,
    );
    expect(await StorageService.loadPendingCloudInventory('account'), isNotNull);
    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: 'account', expectedRevision: 2, origin: 'regular', filaments: [old], jobs: [],
      ),
      isTrue,
    );
    expect(await StorageService.loadPendingCloudInventory('account'), isNull);
  });

  test('Cloud-Sicherung bewahrt Revision und Herkunft', () async {
    await StorageService.savePendingCloudInventory(
      uid: 'account',
      expectedRevision: 7,
      origin: 'guestImport',
      guestSourceFingerprint: 'guest-inventory-v1',
      filaments: [filament('guest')],
      jobs: [job('Import')],
    );
    final pending = await StorageService.loadPendingCloudInventory('account');
    expect(pending, isNotNull);
    expect(pending!.expectedRevision, 7);
    expect(pending.origin, 'guestImport');
    expect(pending.guestSourceFingerprint, 'guest-inventory-v1');
    expect(pending.filaments.single.id, 'guest');
    expect(pending.jobs.single.projectName, 'Import');
  });

  test('Falsche Metadaten dürfen Cloud-Sicherung nicht löschen', () async {
    final original = filament('guest');
    await StorageService.savePendingCloudInventory(
      uid: 'account',
      expectedRevision: 7,
      origin: 'guestImport',
      guestSourceFingerprint: 'source-a',
      filaments: [original],
      jobs: [],
    );
    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: 'account',
        expectedRevision: 7,
        origin: 'guestImport',
        guestSourceFingerprint: 'source-b',
        filaments: [original],
        jobs: [],
      ),
      isFalse,
    );
    expect(await StorageService.loadPendingCloudInventory('account'), isNotNull);
    expect(
      await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: 'account',
        expectedRevision: 7,
        origin: 'guestImport',
        guestSourceFingerprint: 'source-a',
        filaments: [original],
        jobs: [],
      ),
      isTrue,
    );
  });

  test('Alte Cloud-Sicherung ohne Revision bleibt lesbar', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'pending_cloud_inventory_v1_account',
      jsonEncode({
        'uid': 'account',
        'filaments': [filament('legacy').toJson()],
        'jobs': <Object>[],
      }),
    );
    final pending = await StorageService.loadPendingCloudInventory('account');
    expect(pending!.expectedRevision, isNull);
    expect(pending.origin, isNull);
    expect(pending.filaments.single.id, 'legacy');
  });

  test('Defekte Gastdaten werden nicht als leerer Bestand behandelt', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageService.inventoryKey, '{broken');
    await expectLater(StorageService.loadInventory(), throwsFormatException);
  });

  test('Defekte Cloud-Sicherung wird nicht stillschweigend entfernt', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pending_cloud_inventory_v1_account', '{broken');
    await expectLater(
      StorageService.loadPendingCloudInventory('account'),
      throwsFormatException,
    );
    expect(
      prefs.getString('pending_cloud_inventory_v1_account'),
      '{broken',
    );
  });

  test('Neuester Cloud-Bearbeitungsstand ist benutzergebunden', () async {
    await StorageService.saveLatestUnsyncedCloudInventory(
      uid: 'account-a', filaments: [filament('a')], jobs: [job('A')],
    );
    await StorageService.saveLatestUnsyncedCloudInventory(
      uid: 'account-b', filaments: [filament('b')], jobs: [],
    );
    final a = await StorageService.loadLatestUnsyncedCloudInventory('account-a');
    final b = await StorageService.loadLatestUnsyncedCloudInventory('account-b');
    expect(a!.filaments.single.id, 'a');
    expect(a.jobs.single.projectName, 'A');
    expect(b!.filaments.single.id, 'b');
  });

  test('Neuerer lokaler Cloud-Stand überschreibt nicht den Pending-Nachweis', () async {
    await StorageService.savePendingCloudInventory(
      uid: 'account', expectedRevision: 4,
      filaments: [filament('first')], jobs: [],
    );
    await StorageService.saveLatestUnsyncedCloudInventory(
      uid: 'account', filaments: [filament('first')], jobs: [],
    );
    await StorageService.saveLatestUnsyncedCloudInventory(
      uid: 'account', filaments: [filament('second')], jobs: [],
    );
    expect(
      (await StorageService.loadPendingCloudInventory('account'))!
          .filaments.single.id,
      'first',
    );
    expect(
      (await StorageService.loadLatestUnsyncedCloudInventory('account'))!
          .filaments.single.id,
      'second',
    );
  });

  test('Alte Bestätigung löscht neueren Cloud-Bearbeitungsstand nicht', () async {
    await StorageService.saveLatestUnsyncedCloudInventory(
      uid: 'account', filaments: [filament('new')], jobs: [],
    );
    expect(
      await StorageService.clearLatestUnsyncedCloudInventoryIfUnchanged(
        uid: 'account', filaments: [filament('old')], jobs: [],
      ),
      isFalse,
    );
    expect(
      (await StorageService.loadLatestUnsyncedCloudInventory('account'))!
          .filaments.single.id,
      'new',
    );
  });

  test('Exakt bestätigter Cloud-Bearbeitungsstand kann entfernt werden', () async {
    // Dasselbe Objekt bewahrt die generierte Spulen-ID. Zwei neue
    // Filament-Instanzen sind trotz gleicher Filament-ID nicht bytegleich.
    final confirmed = filament('confirmed');
    await StorageService.saveLatestUnsyncedCloudInventory(
      uid: 'account', filaments: [confirmed], jobs: [],
    );
    expect(
      await StorageService.clearLatestUnsyncedCloudInventoryIfUnchanged(
        uid: 'account', filaments: [confirmed], jobs: [],
      ),
      isTrue,
    );
    expect(await StorageService.loadLatestUnsyncedCloudInventory('account'), isNull);
  });

  test('Defekter neuester Cloud-Stand bleibt zur Diagnose erhalten', () async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'latest_unsynced_cloud_inventory_v1_account';
    await prefs.setString(key, '{broken');
    await expectLater(
      StorageService.loadLatestUnsyncedCloudInventory('account'),
      throwsFormatException,
    );
    expect(prefs.getString(key), '{broken');
  });

  test('Cloud-Stand mit falscher UID wird nicht angezeigt', () async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'latest_unsynced_cloud_inventory_v1_account';
    await prefs.setString(key, jsonEncode({
      'uid': 'other-account',
      'filaments': <Object>[],
      'jobs': <Object>[],
    }));
    await expectLater(
      StorageService.loadLatestUnsyncedCloudInventory('account'),
      throwsFormatException,
    );
    expect(prefs.getString(key), isNotNull);
  });

  test('Ungültige Benutzer-ID wird bei Cloud-Sicherungen abgewiesen', () async {
    await expectLater(
      StorageService.saveLatestUnsyncedCloudInventory(
        uid: 'wrong/account', filaments: [], jobs: [],
      ),
      throwsArgumentError,
    );
  });


  group('Lokale Bereinigung nach bestätigter Kontolöschung', () {
    const uid = 'deleted-account';
    const pendingKey = 'pending_cloud_inventory_v1_deleted-account';
    const latestKey = 'latest_unsynced_cloud_inventory_v1_deleted-account';

    Future<void> saveBackups(String account) async {
      await StorageService.savePendingCloudInventory(
        uid: account,
        expectedRevision: 3,
        filaments: [filament('pending-$account')],
        jobs: [job('Pending')],
      );
      await StorageService.saveLatestUnsyncedCloudInventory(
        uid: account,
        filaments: [filament('latest-$account')],
        jobs: [job('Latest')],
      );
    }

    test('Ausstehende Cloud-Sicherung wird entfernt', () async {
      await StorageService.savePendingCloudInventory(
        uid: uid,
        expectedRevision: 3,
        filaments: [filament('pending')],
        jobs: [job('Pending')],
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(pendingKey), isTrue);
      await StorageService.clearDeletedAccountCloudBackups(uid: uid);
      expect(prefs.containsKey(pendingKey), isFalse);
      expect(await StorageService.loadPendingCloudInventory(uid), isNull);
    });

    test('Letzter ungesendeter Cloud-Bestand wird entfernt', () async {
      await StorageService.saveLatestUnsyncedCloudInventory(
        uid: uid,
        filaments: [filament('latest')],
        jobs: [job('Latest')],
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(latestKey), isTrue);
      await StorageService.clearDeletedAccountCloudBackups(uid: uid);
      expect(prefs.containsKey(latestKey), isFalse);
      expect(await StorageService.loadLatestUnsyncedCloudInventory(uid), isNull);
    });

    test('Sicherungen anderer Konten bleiben unverändert', () async {
      await saveBackups(uid);
      const other = 'deleted-account-other';
      await saveBackups(other);
      final prefs = await SharedPreferences.getInstance();
      const otherPending = 'pending_cloud_inventory_v1_$other';
      const otherLatest = 'latest_unsynced_cloud_inventory_v1_$other';
      final beforePending = prefs.getString(otherPending);
      final beforeLatest = prefs.getString(otherLatest);
      expect(beforePending, isNotNull);
      expect(beforeLatest, isNotNull);
      await StorageService.clearDeletedAccountCloudBackups(uid: uid);
      expect(prefs.containsKey(pendingKey), isFalse);
      expect(prefs.containsKey(latestKey), isFalse);
      expect(prefs.getString(otherPending), beforePending);
      expect(prefs.getString(otherLatest), beforeLatest);
    });

    test('Aktuelle und alte Gastdaten bleiben unverändert', () async {
      await StorageService.saveInventory(
        filaments: [filament('guest')],
        jobs: [job('Guest')],
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        StorageService.filamentsKey,
        jsonEncode([filament('legacy').toJson()]),
      );
      await prefs.setString(
        StorageService.jobsKey,
        jsonEncode([job('Legacy').toJson()]),
      );
      final keys = [
        StorageService.inventoryKey,
        StorageService.filamentsKey,
        StorageService.jobsKey,
      ];
      final before = {for (final key in keys) key: prefs.getString(key)};
      await saveBackups(uid);
      await StorageService.clearDeletedAccountCloudBackups(uid: uid);
      for (final key in keys) {
        expect(before[key], isNotNull);
        expect(prefs.getString(key), before[key]);
      }
      final inventory = await StorageService.loadInventory();
      expect(inventory.filaments.single.id, 'guest');
      expect(inventory.jobs.single.projectName, 'Guest');
    });

    test('Bereinigung ohne vorhandene Sicherungen gelingt', () async {
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), isEmpty);
      await StorageService.clearDeletedAccountCloudBackups(uid: uid);
      expect(prefs.getKeys(), isEmpty);
    });

    test('Wiederholte Bereinigung ist idempotent', () async {
      await saveBackups(uid);
      await StorageService.clearDeletedAccountCloudBackups(uid: uid);
      await StorageService.clearDeletedAccountCloudBackups(uid: uid);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(pendingKey), isFalse);
      expect(prefs.containsKey(latestKey), isFalse);
    });

    test('Bereinigung folgt bereits eingereihten Speicheraufträgen', () async {
      final pending = StorageService.savePendingCloudInventory(
        uid: uid,
        expectedRevision: 3,
        filaments: [filament('queued-pending')],
        jobs: [],
      );
      final latest = StorageService.saveLatestUnsyncedCloudInventory(
        uid: uid,
        filaments: [filament('queued-latest')],
        jobs: [],
      );
      final cleanup = StorageService.clearDeletedAccountCloudBackups(uid: uid);
      await Future.wait([pending, latest, cleanup]);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(pendingKey), isFalse);
      expect(prefs.containsKey(latestKey), isFalse);
    });

    test('Ungültige UID verändert keine vorhandenen Sicherungen', () async {
      await saveBackups(uid);
      final prefs = await SharedPreferences.getInstance();
      final beforePending = prefs.getString(pendingKey);
      final beforeLatest = prefs.getString(latestKey);
      for (final invalid in ['', 'wrong/account', List.filled(129, 'a').join()]) {
        await expectLater(
          StorageService.clearDeletedAccountCloudBackups(uid: invalid),
          throwsArgumentError,
        );
      }
      expect(prefs.getString(pendingKey), beforePending);
      expect(prefs.getString(latestKey), beforeLatest);
    });

    test('Sonstige lokale Einstellungen bleiben unverändert', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('test_language_setting', 'de');
      await prefs.setBool('test_dark_mode_setting', true);
      await saveBackups(uid);
      await StorageService.clearDeletedAccountCloudBackups(uid: uid);
      expect(prefs.getString('test_language_setting'), 'de');
      expect(prefs.getBool('test_dark_mode_setting'), isTrue);
      expect(prefs.getKeys(), {
        'test_language_setting',
        'test_dark_mode_setting',
      });
    });
  });
}
