import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/filament.dart';
import '../models/print_job.dart';
import 'premium_entitlement.dart';
import 'timed_access_watch.dart';

class FirestoreService {
  FirestoreService._();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _appDataCollection = 'appData';
  static const String _mainDocument = 'main';

  static User? get currentUser => _auth.currentUser;

  static DocumentReference<Map<String, dynamic>>? get _dataReference {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_appDataCollection)
        .doc(_mainDocument);
  }

  static bool get isSignedIn => _auth.currentUser != null;

  static Future<UserAccessStatus?> loadUserAccessStatus() async {
    final reference = _dataReference;
    if (reference == null) return null;
    final snapshot = await reference.get();
    if (!snapshot.exists) return null;
    final data = snapshot.data();
    if (data == null) return null;
    return _parseAccessStatus(data);
  }

  static UserAccessStatus _parseAccessStatus(Map<String, dynamic> data) {
    final trialStartValue = data['trialStart'];
    return UserAccessStatus(
      trialStart: trialStartValue is String
          ? DateTime.tryParse(trialStartValue)
          : null,
      trialUsed: data['trialUsed'] == true,
      premiumActive: PremiumEntitlement.isActive(data, DateTime.now()),
      manualPremium: data['manualPremium'] == true,
    );
  }

  static Stream<UserAccessStatus?> watchUserAccessStatus() {
    final reference = _dataReference;
    if (reference == null) return Stream<UserAccessStatus?>.value(null);
    return watchTimedValue(
      source: reference.snapshots(),
      evaluate: (snapshot) {
        final data = snapshot.data();
        return snapshot.exists && data != null ? _parseAccessStatus(data) : null;
      },
      equals: (UserAccessStatus? a, UserAccessStatus? b) =>
          (a == null) == (b == null) &&
          a?.trialStart == b?.trialStart &&
          a?.trialUsed == b?.trialUsed &&
          a?.premiumActive == b?.premiumActive &&
          a?.manualPremium == b?.manualPremium,
    );
  }

  static Future<void> saveTrialStart(DateTime trialStart) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final functions = FirebaseFunctions.instanceFor(region: 'europe-west1');
    final callable = functions.httpsCallable('initializeUserTrial');
    await callable.call({'trialStart': trialStart.toIso8601String()});
  }

  static List<Filament> _parseFilaments(dynamic raw) {
    if (raw is! List) {
      throw const FormatException(
        'Firestore: Das Feld "filaments" ist keine Liste.',
      );
    }
    final result = <Filament>[];
    for (var index = 0; index < raw.length; index++) {
      final item = raw[index];
      try {
        if (item is! Map) {
          throw const FormatException('Filament-Eintrag ist kein JSON-Objekt.');
        }
        result.add(Filament.fromJson(Map<String, dynamic>.from(item)));
      } catch (error, stackTrace) {
        debugPrint(
          '[FirestoreService] FEHLER beim Filament ${index + 1}/${raw.length}: $error',
        );
        debugPrintStack(stackTrace: stackTrace);
        Error.throwWithStackTrace(
          FormatException(
            'Filament ${index + 1}/${raw.length} konnte nicht geladen werden: $error',
          ),
          stackTrace,
        );
      }
    }
    debugPrint(
      '[FirestoreService] Filamente erfolgreich geladen: ${result.length}/${raw.length}',
    );
    return result;
  }

  static List<PrintJob> _parseJobs(dynamic raw) {
    if (raw is! List) {
      throw const FormatException(
        'Firestore: Das Feld "jobs" ist keine Liste.',
      );
    }
    final result = <PrintJob>[];
    for (var index = 0; index < raw.length; index++) {
      final item = raw[index];
      try {
        if (item is! Map) {
          throw const FormatException('Druckauftrag ist kein JSON-Objekt.');
        }
        result.add(PrintJob.fromJson(Map<String, dynamic>.from(item)));
      } catch (error, stackTrace) {
        debugPrint(
          '[FirestoreService] FEHLER beim Druckauftrag ${index + 1}/${raw.length}: $error',
        );
        debugPrintStack(stackTrace: stackTrace);
        Error.throwWithStackTrace(
          FormatException(
            'Druckauftrag ${index + 1}/${raw.length} konnte nicht geladen werden: $error',
          ),
          stackTrace,
        );
      }
    }
    debugPrint(
      '[FirestoreService] Druckaufträge erfolgreich geladen: ${result.length}/${raw.length}',
    );
    return result;
  }

  static Future<List<Filament>?> loadFilaments() async {
    final reference = _dataReference;
    if (reference == null) return null;
    final snapshot = await reference.get();
    if (!snapshot.exists) return null;
    final data = snapshot.data();
    if (data == null || data['filaments'] == null) return null;
    return _parseFilaments(data['filaments']);
  }

  static Future<List<PrintJob>?> loadJobs() async {
    final reference = _dataReference;
    if (reference == null) return null;
    final snapshot = await reference.get();
    if (!snapshot.exists) return null;
    final data = snapshot.data();
    if (data == null || data['jobs'] == null) return null;
    return _parseJobs(data['jobs']);
  }

  static DocumentReference<Map<String, dynamic>> _referenceForUid(
    String expectedUid,
  ) {
    if (expectedUid.isEmpty || _auth.currentUser?.uid != expectedUid) {
      throw StateError('Firestore: Benutzerkonto hat sich geändert.');
    }
    return _firestore
        .collection('users')
        .doc(expectedUid)
        .collection(_appDataCollection)
        .doc(_mainDocument);
  }

  /// Optimistische Versionskontrolle für den gesamten Inventarbestand.
  /// Bestehende Dokumente ohne Versionsfeld beginnen bei Revision 0.
  /// Eine konkurrierende Änderung führt zu einem Fehler statt zu Datenverlust.
  static Future<int> saveData({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required String expectedUid,
    required int expectedRevision,
  }) async {
    if (expectedRevision < 0) {
      throw ArgumentError.value(expectedRevision, 'expectedRevision');
    }
    final reference = _referenceForUid(expectedUid);
    final filamentData = filaments.map((item) => item.toJson()).toList();
    final jobData = jobs.map((item) => item.toJson()).toList();
    final nextRevision = await _firestore.runTransaction<int>((transaction) async {
      _referenceForUid(expectedUid);
      final snapshot = await transaction.get(reference);
      final data = snapshot.data();
      final rawRevision = data?['inventoryRevision'];
      if (rawRevision != null && (rawRevision is! int || rawRevision < 0)) {
        throw const FormatException('Ungültige Inventarversion in Firestore.');
      }
      final currentRevision = (rawRevision as int?) ?? 0;
      if (currentRevision != expectedRevision) {
        throw InventoryRevisionConflict(expectedRevision, currentRevision);
      }
      if (snapshot.exists) {
        if (data == null) {
          throw const FormatException('Unvollständiger Cloud-Inventarbestand.');
        }
        final hasFilaments = data.containsKey('filaments');
        final hasJobs = data.containsKey('jobs');
        if (hasFilaments != hasJobs ||
            (hasFilaments &&
                (data['filaments'] is! List || data['jobs'] is! List))) {
          throw const FormatException('Unvollständiger Cloud-Inventarbestand.');
        }
      }
      _referenceForUid(expectedUid);
      transaction.set(reference, {
        'filaments': filamentData,
        'jobs': jobData,
        'inventoryRevision': currentRevision + 1,
      }, SetOptions(merge: true));
      return currentRevision + 1;
    });
    _referenceForUid(expectedUid);
    return nextRevision;
  }

  /// Ergänzt fehlende Spulen-IDs atomar und idempotent.
  /// Andere Dokumentfelder (insbesondere jobs und Premiumdaten) werden
  /// nicht geschrieben. Bei ungültigen Bestandsdaten wird abgebrochen.
  static Future<int> migrateMissingSpoolIds({
    required String expectedUid,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != expectedUid) {
      throw StateError(
        'Spulen-ID-Migration: Benutzer nicht angemeldet oder gewechselt.',
      );
    }
    final reference = _firestore
        .collection('users')
        .doc(expectedUid)
        .collection(_appDataCollection)
        .doc(_mainDocument);

    return _firestore.runTransaction<int>((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) return 0;
      final data = snapshot.data();
      if (data == null) {
        throw const FormatException(
          'Spulen-ID-Migration: unvollständiges App-Dokument.',
        );
      }
      final hasFilaments = data.containsKey('filaments');
      final hasJobs = data.containsKey('jobs');
      if (!hasFilaments && !hasJobs) return 0;
      if (!hasFilaments || !hasJobs ||
          data['filaments'] is! List || data['jobs'] is! List) {
        throw const FormatException(
          'Spulen-ID-Migration: unvollständiges App-Dokument.',
        );
      }
      final rawFilaments = data['filaments'] as List;
      final updatedFilaments = <Map<String, dynamic>>[];
      final usedIds = <String>{};
      var addedIds = 0;

      // Zuerst alle vorhandenen IDs erfassen und doppelte IDs erkennen.
      for (final rawFilament in rawFilaments) {
        if (rawFilament is! Map) {
          throw const FormatException(
            'Spulen-ID-Migration: ungültiges Filament.',
          );
        }
        final filament = Map<String, dynamic>.from(rawFilament);
        final spools = filament['spools'];
        if (filament['id'] == null || spools is! List) {
          throw const FormatException(
            'Spulen-ID-Migration: Filament-ID oder Spulenliste fehlt.',
          );
        }
        for (final rawSpool in spools) {
          if (rawSpool is! Map) {
            throw const FormatException(
              'Spulen-ID-Migration: ungültige Spule.',
            );
          }
          final id = rawSpool['id']?.toString().trim() ?? '';
          if (id.isNotEmpty && !usedIds.add(id)) {
            throw StateError(
              'Spulen-ID-Migration: doppelte vorhandene Spulen-ID.',
            );
          }
        }
      }

      for (
        var filamentIndex = 0;
        filamentIndex < rawFilaments.length;
        filamentIndex++
      ) {
        final filament = Map<String, dynamic>.from(
          rawFilaments[filamentIndex] as Map,
        );
        final rawSpools = filament['spools'] as List;
        final updatedSpools = <Map<String, dynamic>>[];
        for (var spoolIndex = 0; spoolIndex < rawSpools.length; spoolIndex++) {
          final spool = Map<String, dynamic>.from(rawSpools[spoolIndex] as Map);
          final existingId = spool['id']?.toString().trim() ?? '';
          if (existingId.isEmpty) {
            // Deterministische ID, keine Zufallszahl und keine Kollision
            // mit einer bereits gespeicherten Spulen-ID.
            final base = 'legacy-${filament['id']}-$spoolIndex';
            var candidate = base;
            var suffix = 1;
            while (usedIds.contains(candidate)) {
              candidate = '$base-${suffix++}';
            }
            usedIds.add(candidate);
            spool['id'] = candidate;
            addedIds++;
          }
          updatedSpools.add(spool);
        }
        filament['spools'] = updatedSpools;
        updatedFilaments.add(filament);
      }
      if (addedIds > 0) {
        final rawRevision = data['inventoryRevision'];
        if (rawRevision != null && (rawRevision is! int || rawRevision < 0)) {
          throw const FormatException('Ungültige Inventarversion.');
        }
        transaction.update(reference, {
          'filaments': updatedFilaments,
          'inventoryRevision': ((rawRevision as int?) ?? 0) + 1,
        });
      }
      return addedIds;
    });
  }

  static Future<FirestoreData?> loadData({
    required String expectedUid,
  }) async {
    final reference = _referenceForUid(expectedUid);
    final snapshot = await reference.get();
    _referenceForUid(expectedUid);
    if (!snapshot.exists) return null;
    final data = snapshot.data();
    if (data == null) {
      throw const FormatException(
        'Firestore-Dokument existiert, enthält aber keine lesbaren Daten.',
      );
    }
    final hasFilaments = data.containsKey('filaments');
    final hasJobs = data.containsKey('jobs');
    if (!hasFilaments && !hasJobs) return null;
    if (!hasFilaments || !hasJobs) {
      throw const FormatException(
        'Firestore-Dokument enthält nicht beide erforderlichen Datenfelder.',
      );
    }
    final rawFilaments = data['filaments'];
    final rawJobs = data['jobs'];
    final filaments = _parseFilaments(rawFilaments);
    final jobs = _parseJobs(rawJobs);
    _referenceForUid(expectedUid);
    debugPrint(
      '[FirestoreService] Laden abgeschlossen: ${filaments.length} Filamente, ${jobs.length} Druckaufträge.',
    );
    final rawRevision = data['inventoryRevision'];
    if (rawRevision != null && (rawRevision is! int || rawRevision < 0)) {
      throw const FormatException('Ungültige Inventarversion in Firestore.');
    }
    return FirestoreData(
      filaments: filaments,
      jobs: jobs,
      revision: (rawRevision as int?) ?? 0,
    );
  }

  static Future<bool> hasCloudData() async {
    final reference = _dataReference;
    if (reference == null) return false;
    final snapshot = await reference.get();
    return snapshot.exists;
  }
}

class FirestoreData {
  final List<Filament> filaments;
  final List<PrintJob> jobs;
  final int revision;

  const FirestoreData({
    required this.filaments,
    required this.jobs,
    required this.revision,
  });
}

class InventoryRevisionConflict implements Exception {
  final int expected;
  final int actual;

  const InventoryRevisionConflict(this.expected, this.actual);

  @override
  String toString() => 'Inventarkonflikt: erwartete Version $expected, '
      'aktuelle Cloud-Version $actual. Kein Bestand überschrieben.';
}

class UserAccessStatus {
  final DateTime? trialStart;
  final bool trialUsed;
  final bool premiumActive;
  final bool manualPremium;

  const UserAccessStatus({
    required this.trialStart,
    required this.trialUsed,
    required this.premiumActive,
    required this.manualPremium,
  });
}
