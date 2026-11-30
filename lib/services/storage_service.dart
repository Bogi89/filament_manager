import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/filament.dart';
import '../models/print_job.dart';

/// Gastbestand wird als gemeinsamer Datensatz gespeichert.
/// Alte Schlüssel bleiben ausschließlich als rückwärtskompatible
/// Lesequelle erhalten.
class StorageService {
  static const String filamentsKey = 'filaments_data';
  static const String jobsKey = 'jobs_data';
  static const String inventoryKey = 'guest_inventory_v2';

  static const String _pendingCloudPrefix = 'pending_cloud_inventory_v1_';

  static const String _latestCloudPrefix =
      'latest_unsynced_cloud_inventory_v1_';

  static Future<void> _pending = Future<void>.value();

  static Future<T> _exclusive<T>(Future<T> Function() operation) {
    final result = _pending.then((_) => operation());

    _pending = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace stackTrace) {},
    );

    return result;
  }

  static void _validateUid(String uid) {
    if (uid.isEmpty || uid.length > 128 || uid.contains('/')) {
      throw ArgumentError.value(uid, 'uid', 'Ungültige Benutzer-ID');
    }
  }

  static Future<({List<Filament> filaments, List<PrintJob> jobs})>
  loadInventory() => _exclusive(_loadInventoryUnlocked);

  static Future<({List<Filament> filaments, List<PrintJob> jobs})>
  _loadInventoryUnlocked() async {
    final prefs = await SharedPreferences.getInstance();

    final combined = prefs.getString(inventoryKey);

    if (combined != null) {
      final data = Map<String, dynamic>.from(jsonDecode(combined) as Map);

      return (
        filaments: (data['filaments'] as List)
            .map((e) => Filament.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        jobs: (data['jobs'] as List)
            .map((e) => PrintJob.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
    }

    final oldFilaments = prefs.getString(filamentsKey);
    final oldJobs = prefs.getString(jobsKey);

    return (
      filaments: oldFilaments == null
          ? <Filament>[]
          : (jsonDecode(oldFilaments) as List)
                .map(
                  (e) => Filament.fromJson(Map<String, dynamic>.from(e as Map)),
                )
                .toList(),
      jobs: oldJobs == null
          ? <PrintJob>[]
          : (jsonDecode(oldJobs) as List)
                .map(
                  (e) => PrintJob.fromJson(Map<String, dynamic>.from(e as Map)),
                )
                .toList(),
    );
  }

  static Future<void> _writeUnlocked(
    List<Filament> filaments,
    List<PrintJob> jobs,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final payload = jsonEncode({
      'filaments': filaments.map((e) => e.toJson()).toList(),
      'jobs': jobs.map((e) => e.toJson()).toList(),
    });

    if (!await prefs.setString(inventoryKey, payload)) {
      throw StateError('Lokaler Bestand konnte nicht gespeichert werden.');
    }
  }

  static Future<void> saveInventory({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
  }) => _exclusive(() => _writeUnlocked(filaments, jobs));

  /// Speichert einen Gast-Snapshot nur, solange die ursprüngliche
  /// Gast-Sitzung weiterhin aktiv ist.
  ///
  /// Die Prüfung erfolgt innerhalb der lokalen Speicherwarteschlange
  /// unmittelbar vor dem Schreibzugriff.
  static Future<bool> saveGuestInventoryIfCurrent({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required bool Function() isCurrentGuest,
  }) => _exclusive(() async {
    final prefs = await SharedPreferences.getInstance();

    if (!isCurrentGuest()) {
      return false;
    }

    final payload = jsonEncode({
      'filaments': filaments.map((e) => e.toJson()).toList(),
      'jobs': jobs.map((e) => e.toJson()).toList(),
    });

    if (!await prefs.setString(inventoryKey, payload)) {
      throw StateError('Lokaler Gastbestand konnte nicht gespeichert werden.');
    }

    return true;
  });

  static Future<List<Filament>> loadFilaments() async =>
      (await loadInventory()).filaments;

  static Future<List<PrintJob>> loadJobs() async =>
      (await loadInventory()).jobs;

  static Future<void> saveFilaments(List<Filament> filaments) =>
      _exclusive(() async {
        final current = await _loadInventoryUnlocked();

        await _writeUnlocked(filaments, current.jobs);
      });

  static Future<void> saveJobs(List<PrintJob> jobs) => _exclusive(() async {
    final current = await _loadInventoryUnlocked();

    await _writeUnlocked(current.filaments, jobs);
  });

  /// Entfernt nur den tatsächlich in die Cloud übertragenen
  /// Gastbestand.
  ///
  /// Falls inzwischen neue Gastdaten geschrieben wurden,
  /// bleibt alles erhalten.
  static Future<bool> clearLocalDataIfUnchanged({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
  }) => _exclusive(() async {
    final current = await _loadInventoryUnlocked();

    final expected = jsonEncode({
      'filaments': filaments.map((e) => e.toJson()).toList(),
      'jobs': jobs.map((e) => e.toJson()).toList(),
    });

    final actual = jsonEncode({
      'filaments': current.filaments.map((e) => e.toJson()).toList(),
      'jobs': current.jobs.map((e) => e.toJson()).toList(),
    });

    if (expected != actual) {
      return false;
    }

    await _clearUnlocked();

    return true;
  });

  static Future<void> _clearUnlocked() async {
    final prefs = await SharedPreferences.getInstance();

    final results = await Future.wait([
      prefs.remove(inventoryKey),
      prefs.remove(filamentsKey),
      prefs.remove(jobsKey),
    ]);

    if (results.any((success) => !success)) {
      throw StateError('Gastdaten konnten nicht vollständig entfernt werden.');
    }
  }

  /// Dauerhafte, UID-getrennte Sicherung.
  ///
  /// Eine bestehende, abweichende Sicherung darf niemals
  /// stillschweigend überschrieben werden.
  static Future<void> savePendingCloudInventory({
    required String uid,
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required int expectedRevision,
    String origin = 'regular',
    String? guestSourceFingerprint,
  }) => _exclusive(() async {
    if (expectedRevision < 0) {
      throw ArgumentError.value(expectedRevision);
    }

    if (origin != 'regular' && origin != 'guestImport') {
      throw ArgumentError.value(origin, 'origin');
    }

    if (guestSourceFingerprint != null &&
        (origin != 'guestImport' || guestSourceFingerprint.isEmpty)) {
      throw ArgumentError.value(
        guestSourceFingerprint,
        'guestSourceFingerprint',
      );
    }

    _validateUid(uid);

    final prefs = await SharedPreferences.getInstance();
    final key = '$_pendingCloudPrefix$uid';

    final payload = jsonEncode({
      'uid': uid,
      'expectedRevision': expectedRevision,
      'origin': origin,
      if (guestSourceFingerprint != null)
        'guestSourceFingerprint': guestSourceFingerprint,
      'filaments': filaments.map((e) => e.toJson()).toList(),
      'jobs': jobs.map((e) => e.toJson()).toList(),
    });

    final existing = prefs.getString(key);

    if (existing != null && existing != payload) {
      throw StateError('Abweichende unbestätigte Cloud-Sicherung vorhanden.');
    }

    if (!await prefs.setString(key, payload)) {
      throw StateError(
        'Cloud-Sicherung konnte nicht lokal gespeichert werden.',
      );
    }
  });

  static Future<
    ({
      List<Filament> filaments,
      List<PrintJob> jobs,
      int? expectedRevision,
      String? origin,
      String? guestSourceFingerprint,
    })?
  >
  loadPendingCloudInventory(String uid) => _exclusive(() async {
    _validateUid(uid);

    final prefs = await SharedPreferences.getInstance();

    final payload = prefs.getString('$_pendingCloudPrefix$uid');

    if (payload == null) {
      return null;
    }

    final data = Map<String, dynamic>.from(jsonDecode(payload) as Map);

    if (data['uid'] != uid) {
      throw const FormatException('Cloud-Sicherung gehört zu anderem Konto.');
    }

    final revision = data['expectedRevision'];

    if (revision != null && (revision is! int || revision < 0)) {
      throw const FormatException('Ungültige Cloud-Inventarversion.');
    }

    final origin = data['origin'];

    if (origin != null && origin != 'regular' && origin != 'guestImport') {
      throw const FormatException('Ungültiger Cloud-Sicherungsursprung.');
    }

    final guestSourceFingerprint = data['guestSourceFingerprint'];

    if (guestSourceFingerprint != null &&
        (origin != 'guestImport' ||
            guestSourceFingerprint is! String ||
            guestSourceFingerprint.isEmpty)) {
      throw const FormatException('Ungültige Gastimport-Quellkennung.');
    }

    return (
      guestSourceFingerprint: guestSourceFingerprint as String?,
      origin: origin as String?,
      expectedRevision: revision as int?,
      filaments: (data['filaments'] as List)
          .map((e) => Filament.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      jobs: (data['jobs'] as List)
          .map((e) => PrintJob.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  });

  /// Separater, UID-gebundener letzter lokaler Bearbeitungsstand.
  ///
  /// Dieser Datensatz ersetzt NIEMALS den unbestätigten
  /// Cloud-Schreibnachweis.
  ///
  /// Er darf nicht automatisch auf eine geänderte Cloud-Version
  /// angewendet werden.
  static Future<void> saveLatestUnsyncedCloudInventory({
    required String uid,
    required List<Filament> filaments,
    required List<PrintJob> jobs,
  }) => _exclusive(() async {
    _validateUid(uid);

    final prefs = await SharedPreferences.getInstance();

    final payload = jsonEncode({
      'uid': uid,
      'filaments': filaments.map((e) => e.toJson()).toList(),
      'jobs': jobs.map((e) => e.toJson()).toList(),
    });

    if (!await prefs.setString('$_latestCloudPrefix$uid', payload)) {
      throw StateError(
        'Letzter Cloud-Bearbeitungsstand konnte '
        'nicht gesichert werden.',
      );
    }
  });

  static Future<({List<Filament> filaments, List<PrintJob> jobs})?>
  loadLatestUnsyncedCloudInventory(String uid) => _exclusive(() async {
    _validateUid(uid);

    final prefs = await SharedPreferences.getInstance();

    final payload = prefs.getString('$_latestCloudPrefix$uid');

    if (payload == null) {
      return null;
    }

    final data = Map<String, dynamic>.from(jsonDecode(payload) as Map);

    if (data['uid'] != uid) {
      throw const FormatException('Bearbeitungsstand gehört zu anderem Konto.');
    }

    return (
      filaments: (data['filaments'] as List)
          .map((e) => Filament.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      jobs: (data['jobs'] as List)
          .map((e) => PrintJob.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  });

  /// Löscht nur den exakt bestätigten Stand.
  ///
  /// Ein neuerer Stand bleibt erhalten.
  static Future<bool> clearLatestUnsyncedCloudInventoryIfUnchanged({
    required String uid,
    required List<Filament> filaments,
    required List<PrintJob> jobs,
  }) => _exclusive(() async {
    _validateUid(uid);

    final prefs = await SharedPreferences.getInstance();
    final key = '$_latestCloudPrefix$uid';

    final existing = prefs.getString(key);

    if (existing == null) {
      return true;
    }

    final expected = jsonEncode({
      'uid': uid,
      'filaments': filaments.map((e) => e.toJson()).toList(),
      'jobs': jobs.map((e) => e.toJson()).toList(),
    });

    if (existing != expected) {
      return false;
    }

    if (!await prefs.remove(key)) {
      throw StateError(
        'Bestätigter Bearbeitungsstand konnte '
        'nicht entfernt werden.',
      );
    }

    return true;
  });

  /// Entfernt nur genau die Sicherung, deren Cloud-Schreibvorgang
  /// bestätigt wurde.
  ///
  /// Eine neuere oder abweichende Sicherung bleibt erhalten.
  static Future<bool> clearPendingCloudInventoryIfUnchanged({
    required String uid,
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required int? expectedRevision,
    String? origin,
    String? guestSourceFingerprint,
  }) => _exclusive(() async {
    _validateUid(uid);

    final prefs = await SharedPreferences.getInstance();
    final key = '$_pendingCloudPrefix$uid';

    final existing = prefs.getString(key);

    if (existing == null) {
      return true;
    }

    final expected = jsonEncode({
      'uid': uid,
      if (expectedRevision != null) 'expectedRevision': expectedRevision,
      if (origin != null) 'origin': origin,
      if (guestSourceFingerprint != null)
        'guestSourceFingerprint': guestSourceFingerprint,
      'filaments': filaments.map((e) => e.toJson()).toList(),
      'jobs': jobs.map((e) => e.toJson()).toList(),
    });

    if (existing != expected) {
      return false;
    }

    if (!await prefs.remove(key)) {
      throw StateError(
        'Bestätigte Cloud-Sicherung konnte '
        'nicht entfernt werden.',
      );
    }

    return true;
  });

  /// Entfernt ausschließlich lokale Cloud-Sicherungen
  /// eines endgültig gelöschten Firebase-Kontos.
  ///
  /// Voraussetzungen:
  /// - Die serverseitige Kontolöschung wurde bestätigt.
  /// - Weitere Speicheraufträge für diese UID sind gesperrt.
  /// - Bereits gestartete AppState-Speicheraufträge sind beendet.
  ///
  /// Die Operation läuft in derselben exklusiven Warteschlange
  /// wie alle anderen lokalen Speicheroperationen.
  ///
  /// Nicht betroffen:
  /// - Gastinventar
  /// - Sicherungen anderer Firebase-Benutzer
  /// - Sprache, Design und sonstige Einstellungen
  ///
  /// Bei einem Fehler wird eine Ausnahme ausgelöst.
  /// Die Methode darf nicht vor bestätigter Löschung
  /// des zugehörigen Kontos aufgerufen werden.
  static Future<void> clearDeletedAccountCloudBackups({required String uid}) =>
      _exclusive(() async {
        _validateUid(uid);

        final prefs = await SharedPreferences.getInstance();

        final pendingKey = '$_pendingCloudPrefix$uid';
        final latestKey = '$_latestCloudPrefix$uid';

        final pendingRemoved = await prefs.remove(pendingKey);
        final latestRemoved = await prefs.remove(latestKey);

        if (!pendingRemoved || !latestRemoved) {
          throw StateError(
            'Lokale Cloud-Sicherungen des gelöschten '
            'Kontos konnten nicht vollständig entfernt werden.',
          );
        }
      });

  /// Entfernt ausschließlich das lokale Gastinventar.
  static Future<void> clearLocalData() => _exclusive(_clearUnlocked);
}
