import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/filament.dart';
import '../models/filament_sort_mode.dart';
import '../models/print_job.dart';

import '../services/settings_service.dart';
import '../services/storage_service.dart';
import '../services/filament_catalog_service.dart';
import '../services/filament_density_migration_service.dart';
import '../services/inventory_backup_codec.dart';
import '../services/inventory_backup_cloud_limits.dart';
import 'app_state_dependencies.dart';

enum _AccountDeletionPhase { preparing, ready, confirmed, cleaning }

/// Binds an import confirmation to one AppState, authentication session and
/// inventory. Capture it before opening the file picker, not afterwards.
class InventoryBackupImportTicket {
  InventoryBackupImportTicket._(
    this._owner,
    this._sessionGeneration,
    this._deletionGeneration,
    this._uid,
    this._fingerprint,
  );

  final Object _owner;
  final int _sessionGeneration;
  final int _deletionGeneration;
  final String? _uid;
  final String _fingerprint;
  bool _used = false;
}

class AppState extends ChangeNotifier {
  final AppStateDependencies _dependencies;
  late final Future<void> initialization;

  List<Filament> filaments = [];
  List<PrintJob> jobs = [];

  Locale locale = const Locale('de');
  ThemeMode themeMode = ThemeMode.system;

  double warningPercent = 20;

  FilamentSortMode sortMode = FilamentSortMode.material;

  bool isInitialized = false;

  StreamSubscription<String?>? _authSubscription;

  bool _isSyncing = false;
  bool _isDisposed = false;
  Future<void>? _retirement;

  bool get isRetiring => _retirement != null;
  bool _reloadRequested = false;
  Future<void> _pendingSave = Future<void>.value();
  Completer<void>? _activeSyncCompletion;
  final Object _backupImportOwner = Object();
  int _inventorySessionGeneration = 0;
  bool _backupImportInProgress = false;

  bool get backupImportInProgress => _backupImportInProgress;

  String? _accountDeletionUid;
  _AccountDeletionPhase? _accountDeletionPhase;
  int _accountDeletionGeneration = 0;

  bool get accountDeletionInProgress => _accountDeletionPhase != null;

  /// Permanently blocks this instance before handing off to recovery.
  /// The deletion service must have returned before calling this method.
  /// The owner remains responsible for disposing this instance afterwards.
  Future<void> retireForAccountDeletionRecovery() {
    final existing = _retirement;
    if (existing != null) return existing;
    if (_isDisposed || !isInitialized ||
        _accountDeletionPhase == _AccountDeletionPhase.preparing ||
        _accountDeletionPhase == _AccountDeletionPhase.cleaning) {
      return Future<void>.error(
        StateError('AppState kann nicht stillgelegt werden.'),
      );
    }
    final completion = Completer<void>();
    _retirement = completion.future;
    _accountDeletionGeneration++;
    _reloadRequested = false;
    final pendingSave = _pendingSave;
    final activeSync = _activeSyncCompletion?.future;
    final subscription = _authSubscription;
    _authSubscription = null;
    unawaited(() async {
      try {
        await subscription?.cancel();
        await pendingSave;
        if (activeSync != null) await activeSync;
        _cloudWriteAuthorizedUid = null;
        _cloudInventoryRevision = null;
        _reloadRequested = false;
        completion.complete();
      } catch (error, stack) {
        completion.completeError(error, stack);
      }
    }());
    notifyListeners();
    return completion.future;
  }

  /// Sperrt neue Aufträge synchron, bevor bestehende Aufträge abgewartet
  /// werden. Der Aufrufer darf deleteAccount erst nach erfolgreicher
  /// Rückkehr dieser Methode aufrufen.
  Future<void> prepareAccountDeletion({required String uid}) async {
    if (_isDisposed || isRetiring || !isInitialized || accountDeletionInProgress ||
        uid.isEmpty || _dependencies.currentUid != uid) {
      throw StateError('Kontolöschung kann nicht vorbereitet werden.');
    }
    _accountDeletionUid = uid;
    _accountDeletionPhase = _AccountDeletionPhase.preparing;
    _accountDeletionGeneration++;
    final pendingSave = _pendingSave;
    final activeSync = _activeSyncCompletion?.future;
    notifyListeners();

    // Bereits akzeptierte Aufträge dürfen vor dem Serveraufruf auslaufen.
    // Die Warteschlange garantiert Abschluss, nicht erfolgreichen Upload.
    await pendingSave;
    if (activeSync != null) await activeSync;
    _cloudWriteAuthorizedUid = null;
    _cloudInventoryRevision = null;
    _accountDeletionPhase = _AccountDeletionPhase.ready;
    if (_isDisposed || _dependencies.currentUid != uid) {
      throw StateError('Benutzersitzung während Löschvorbereitung geändert.');
    }
    notifyListeners();
  }

  void _requireDeletionUid(String uid) {
    if (_isDisposed || isRetiring || _accountDeletionUid != uid ||
        !accountDeletionInProgress) {
      throw StateError('Keine passende Kontolöschung vorhanden.');
    }
  }

  /// Nur aufrufen, wenn der Serveraufruf nachweislich nicht gestartet wurde
  /// oder das Backend einen sicheren, nicht gelöschten Zustand bestätigt.
  /// Bei Timeout, Teil-Löschung oder unbekanntem Status NICHT aufrufen.
  Future<void> cancelAccountDeletion({required String uid}) async {
    _requireDeletionUid(uid);
    if (_accountDeletionPhase != _AccountDeletionPhase.ready) {
      throw StateError('Kontolöschung kann nicht freigegeben werden.');
    }
    _accountDeletionUid = null;
    _accountDeletionPhase = null;
    // Schreibberechtigung ausschließlich durch den normalen Ladepfad
    // wiederherstellen; keine alten Berechtigungen oder Revisionen übernehmen.
    await _loadDataForCurrentUser();
    if (!_isDisposed) notifyListeners();
  }

  /// Nur nach eindeutig bestätigter serverseitiger Löschung aufrufen.
  /// Der Löschservice muss die Firebase-Sitzung vorher abmelden.
  /// Bei lokalem Fehler bleibt die Sperre aktiv; erneuter Aufruf ist möglich.
  Future<void> completeAccountDeletion({required String uid}) async {
    _requireDeletionUid(uid);
    if (_accountDeletionPhase != _AccountDeletionPhase.ready &&
        _accountDeletionPhase != _AccountDeletionPhase.confirmed) {
      throw StateError('Kontolöschung ist nicht bereit zur Bereinigung.');
    }
    _accountDeletionPhase = _AccountDeletionPhase.confirmed;
    _cloudWriteAuthorizedUid = null;
    _cloudInventoryRevision = null;
    filaments = [];
    jobs = [];
    if (_dependencies.currentUid != null) {
      notifyListeners();
      throw StateError('Firebase-Sitzung vor lokaler Bereinigung abmelden.');
    }
    _accountDeletionPhase = _AccountDeletionPhase.cleaning;
    notifyListeners();
    try {
      await _dependencies.clearDeletedAccountCloudBackups(uid: uid);
      if (_isDisposed || _dependencies.currentUid != null) {
        throw StateError('Sitzung während lokaler Bereinigung geändert.');
      }
    } catch (_) {
      _accountDeletionPhase = _AccountDeletionPhase.confirmed;
      if (!_isDisposed) notifyListeners();
      rethrow;
    }
    _cloudLoadFailed = false;
    _accountDeletionUid = null;
    _accountDeletionPhase = null;
    // Nur das unabhängige Gastinventar über den normalen Ladepfad laden.
    await _loadDataForCurrentUser();
    if (!_isDisposed) notifyListeners();
  }

  // Nur nach vollständig erfolgreichem Cloud-Laden dürfen Daten
  // für die aktuelle Anmeldung geschrieben werden.
  String? _cloudWriteAuthorizedUid;
  bool _cloudLoadFailed = false;
  int? _cloudInventoryRevision;

  bool get cloudLoadFailed => _cloudLoadFailed;

  void _ensureCloudWriteAllowed() {
    final uid = _dependencies.currentUid;
    if (uid == null ||
        isRetiring ||
        accountDeletionInProgress ||
        _isSyncing ||
        _cloudLoadFailed ||
        _cloudWriteAuthorizedUid != uid) {
      throw StateError(
        'Cloud-Speicherung blockiert: Daten wurden nicht vollständig '
        'für den aktuellen Benutzer geladen.',
      );
    }
  }

  /// Prevents new state mutations while a signed-in inventory is not
  /// authorized for cloud writes. Guest changes remain permitted.
  bool get inventoryEditingBlocked {
    if (_isDisposed || isRetiring || !isInitialized || _isSyncing ||
        accountDeletionInProgress || _backupImportInProgress) {
      return true;
    }
    final uid = _dependencies.currentUid;
    if (uid == null) {
      // Firebase can update currentUser before the auth stream callback
      // starts a reload. Do not treat the still-visible cloud inventory as
      // guest data during that transition (including after a cloud error).
      return _cloudWriteAuthorizedUid != null || _cloudLoadFailed;
    }
    return _cloudLoadFailed || _cloudWriteAuthorizedUid != uid;
  }

  AppState({AppStateDependencies? dependencies})
      : _dependencies = dependencies ?? AppStateDependencies() {
    initialization = init();
  }

  /// ================= INIT =================

  Future<void> init() async {
    await loadSettings();

    await _dependencies.loadCatalog();

    _authSubscription = _dependencies.authStateChanges().listen((user) {
      _inventorySessionGeneration++;
      _reloadRequested = true;
      if (isInitialized) {
        unawaited(_handleAuthStateChanged(user));
      }
    });

    await _loadDataForCurrentUser();

    if (_isDisposed) {
      return;
    }

    isInitialized = true;

    notifyListeners();
  }

  /// ================= AUTH / DATENSYNC =================

  Future<void> _handleAuthStateChanged(String? user) async {
    if (!isInitialized || _isDisposed || isRetiring) {
      return;
    }

    _reloadRequested = true;
    if (accountDeletionInProgress) return;
    await _loadDataForCurrentUser();

    if (_isDisposed) return;
    notifyListeners();
  }

  Future<void> _loadDataForCurrentUser() async {
    if (_isSyncing || _isDisposed || isRetiring || accountDeletionInProgress) {
      _reloadRequested = true;
      return;
    }

    _inventorySessionGeneration++;
    _isSyncing = true;
    final syncCompletion = Completer<void>();
    _activeSyncCompletion = syncCompletion;
    _reloadRequested = false;
    // Bereits gestartete Speicherungen müssen vor dem Laden beendet sein.
    // Ein Benutzerwechsel darf niemals noch sichtbare Fremddaten behalten.
    filaments = [];
    jobs = [];
    if (!_isDisposed) notifyListeners();
    _cloudWriteAuthorizedUid = null;
    _cloudInventoryRevision = null;
    _cloudLoadFailed = false;
    String? loadingUid;
    var syncStep = 'Initialisierung';

    try {
      // Auch bei einem fehlgeschlagenen älteren Speicherauftrag muss der
      // Ladevorgang seinen finally-Block erreichen. Die Warteschlange
      // verarbeitet Fehler separat; ein neuer Ladevorgang darf sie nicht
      // unkontrolliert nach außen propagieren.
      syncStep = 'Ausstehende Speicheraufträge abwarten';
      await _pendingSave;
      if (_isDisposed) return;
      final user = _dependencies.currentUid;
      loadingUid = user;

      /// ======================
      /// GASTMODUS
      /// ======================

      if (user == null) {
        syncStep = 'Gastinventar laden';
        await _loadLocalData();
        return;
      }

      /// ======================
      /// ANGEMELDETER BENUTZER
      /// ======================

      /// Lokale Daten können Gastdaten enthalten, die vor der
      /// Anmeldung erstellt wurden.
      syncStep = 'Lokales Inventar lesen';
      final localInventory = await StorageService.loadInventory();
      final localFilaments = localInventory.filaments;
      final localJobs = localInventory.jobs;

      final hasLocalData = localFilaments.isNotEmpty || localJobs.isNotEmpty;

      /// Cloud-Daten IMMER zuerst laden, bevor lokale Daten
      /// in das Benutzerkonto übernommen werden.
      ///
      /// Dadurch kann ein bestehender Cloud-Bestand nicht mehr
      /// versehentlich durch lokale Gastdaten überschrieben werden.
      // Fehlende Legacy-Spulen-IDs einmalig atomar in Firestore ergänzen.
      // Die Transaktion schreibt ausschließlich das Feld "filaments".
      // Erst danach laden wir den Bestand mit den dauerhaften IDs.
      syncStep = 'Firestore: Spulen-IDs migrieren';
      final migratedSpools = await _dependencies.migrateMissingSpoolIds(
        expectedUid: user,
      );
      if (migratedSpools > 0) {
        debugPrint('[AppState] $migratedSpools Spulen-IDs dauerhaft ergänzt.');
      }
      syncStep = 'Firestore: Inventar erstmals laden';
      var cloudData = await _dependencies.loadData(expectedUid: user);
      _cloudInventoryRevision = cloudData?.revision ?? 0;
      if (_isDisposed || _dependencies.currentUid != user) {
        throw StateError('Benutzerwechsel während des Cloud-Ladevorgangs.');
      }

      // Eine unbestätigte Schreibung darf nur erneut ausgeführt werden,
      // wenn die Cloud noch exakt auf der ursprünglichen Revision steht.
      // Die Firestore-Transaktion prüft diese Revision erneut atomar.
      syncStep = 'Lokale ausstehende Cloud-Sicherung lesen';
      final pending = await StorageService.loadPendingCloudInventory(user);
      syncStep = 'Lokalen letzten ungesendeten Stand lesen';
      final latest =
          await StorageService.loadLatestUnsyncedCloudInventory(user);
      if (latest != null && pending != null &&
          _inventoryFingerprint(latest.filaments, latest.jobs) !=
              _inventoryFingerprint(pending.filaments, pending.jobs)) {
        // Eine automatische Wiederholung des älteren Pending-Snapshots
        // könnte die neueren Änderungen verdrängen. Beide bleiben lokal
        // erhalten, bis eine konfliktfreie Zusammenführung implementiert ist.
        throw StateError(
          'Neuere ungesendete Cloud-Änderungen vorhanden. '
          'Automatische Wiederherstellung gesperrt; beide Sicherungen '
          'bleiben erhalten.',
        );
      }
      if (latest != null && pending == null &&
          _inventoryFingerprint(latest.filaments, latest.jobs) !=
              _inventoryFingerprint(
                cloudData?.filaments ?? <Filament>[],
                cloudData?.jobs ?? <PrintJob>[],
              )) {
        throw StateError(
          'Ungesendete lokale Änderungen vorhanden. '
          'Cloud-Synchronisierung bis zur Konfliktklärung gesperrt.',
        );
      }
      if (pending != null) {
        final pendingFingerprint = _inventoryFingerprint(
          pending.filaments, pending.jobs,
        );
        final initialCloudFingerprint = _inventoryFingerprint(
          cloudData?.filaments ?? <Filament>[],
          cloudData?.jobs ?? <PrintJob>[],
        );
        // Gleiche Nutzdaten allein beweisen keine bestätigte Schreibung:
        // ein anderes Gerät könnte denselben Bestand auf einer anderen
        // Revision gespeichert haben. Bei neuen Sicherungen muss auch
        // die erwartete Nachfolgeversion stimmen.
        // Alte Sicherungen ohne Versionsbindung dürfen selbst bei identischen
        // Nutzdaten nicht als bestätigt gelten: die erfolgreiche Transaktion
        // lässt sich damit nicht beweisen.
        if (pending.expectedRevision == null) {
          throw StateError(
            'Alte Cloud-Sicherung ohne Inventarversion vorhanden. '
            'Automatische Bereinigung und Wiederholung gesperrt.',
          );
        }
        if (pendingFingerprint == initialCloudFingerprint &&
            _cloudInventoryRevision != pending.expectedRevision! + 1) {
          throw StateError(
            'Cloud-Konflikt: gleicher Bestand, aber unerwartete '
            'Inventarversion. Lokale Sicherung bleibt erhalten.',
          );
        }
        if (pendingFingerprint != initialCloudFingerprint) {
          final expectedRevision = pending.expectedRevision;
          if (expectedRevision == null ||
              expectedRevision != _cloudInventoryRevision) {
            throw StateError(
              'Cloud-Konflikt: unbestätigte Änderungen und abweichende '
              'Inventarversion. Beide Bestände bleiben erhalten.',
            );
          }
          if (_isDisposed ||
              _dependencies.currentUid != user) {
            throw StateError('Benutzerwechsel vor Cloud-Wiederherstellung.');
          }
          syncStep = 'Firestore: ausstehende Sicherung wiederherstellen';
          await _dependencies.saveData(
            filaments: pending.filaments,
            jobs: pending.jobs,
            expectedUid: user,
            expectedRevision: expectedRevision,
          );
          syncStep = 'Firestore: Wiederherstellung verifizieren';
          cloudData = await _dependencies.loadData(expectedUid: user);
          _cloudInventoryRevision = cloudData?.revision;
          if (_isDisposed ||
              _dependencies.currentUid != user ||
              _cloudInventoryRevision != expectedRevision + 1 ||
              _inventoryFingerprint(
                cloudData?.filaments ?? <Filament>[],
                cloudData?.jobs ?? <PrintJob>[],
              ) != pendingFingerprint) {
            throw StateError(
              'Cloud-Wiederherstellung nicht eindeutig bestätigt. '
              'Lokale Sicherung bleibt erhalten.',
            );
          }
        }
        // Nach einer bestätigten Gastübertragung darf der ursprüngliche
        // Gastbestand nur dann entfernt werden, wenn er unverändert ist.
        // Bei einem Merge ist der Cloud-Fingerabdruck absichtlich anders.
        // Die Herkunftskennung verhindert, dass wir den gesamten Cloud-
        // Bestand fälschlich mit dem ursprünglichen Gastbestand vergleichen.
        if (pending.origin == 'guestImport') {
          final sourceFingerprint = pending.guestSourceFingerprint;
          if (sourceFingerprint == null) {
            throw StateError(
              'Gastimport-Sicherung ohne Quellkennung: automatische '
              'Bereinigung gesperrt. Beide Bestände bleiben erhalten.',
            );
          }
          final currentGuestFingerprint =
              _inventoryFingerprint(localFilaments, localJobs);
          if (currentGuestFingerprint != sourceFingerprint) {
            throw StateError(
              'Gastbestand seit dem Import verändert. Automatische '
              'Bereinigung gesperrt; beide Bestände bleiben erhalten.',
            );
          }
          if (_isDisposed ||
              _dependencies.currentUid != user) {
            throw StateError('Benutzerwechsel vor Gastdaten-Bereinigung.');
          }
          syncStep = 'Gastdaten nach bestätigter Wiederherstellung bereinigen';
          final guestCleared =
              await StorageService.clearLocalDataIfUnchanged(
            filaments: localFilaments,
            jobs: localJobs,
          );
          if (!guestCleared) {
            throw StateError(
              'Gastbestand wurde während der Bereinigung geändert. '
              'Cloud-Sicherung bleibt erhalten.',
            );
          }
          if (_isDisposed ||
              _dependencies.currentUid != user) {
            throw StateError('Benutzerwechsel nach Gastdaten-Bereinigung.');
          }
        } else if (pending.origin == null &&
            (localFilaments.isNotEmpty || localJobs.isNotEmpty) &&
            _inventoryFingerprint(localFilaments, localJobs) !=
                _inventoryFingerprint(
                  cloudData?.filaments ?? <Filament>[],
                  cloudData?.jobs ?? <PrintJob>[],
                )) {
          throw StateError(
            'Alte Cloud-Sicherung ohne Herkunftskennung: '
            'Gastimport nicht sicher auszuschließen.',
          );
        }
        syncStep = 'Bestätigte Cloud-Sicherung bereinigen';
        final cleared =
            await StorageService.clearPendingCloudInventoryIfUnchanged(
          uid: user,
          expectedRevision: pending.expectedRevision,
          origin: pending.origin,
          guestSourceFingerprint: pending.guestSourceFingerprint,
          filaments: pending.filaments,
          jobs: pending.jobs,
        );
        if (!cleared) {
          throw StateError('Cloud-Sicherung wurde während des Abgleichs geändert.');
        }
      }

      if (latest != null) {
        // Bei gleicher Cloud-/Lokalversion darf nur exakt die bestätigte
        // letzte Sicherung entfernt werden. Abweichende Sicherungen bleiben.
        syncStep = 'Bestätigten lokalen Änderungsstand bereinigen';
        final latestCleared =
            await StorageService.clearLatestUnsyncedCloudInventoryIfUnchanged(
          uid: user,
          filaments: latest.filaments,
          jobs: latest.jobs,
        );
        if (!latestCleared) {
          throw StateError(
            'Neuerer lokaler Bearbeitungsstand während der Wiederherstellung '
            'erkannt. Cloud-Synchronisierung bleibt gesperrt.',
          );
        }
      }

      final hasCloudAppData =
          cloudData != null &&
          (cloudData.filaments.isNotEmpty || cloudData.jobs.isNotEmpty);
      final cloudFingerprint = _inventoryFingerprint(
        cloudData?.filaments ?? <Filament>[],
        cloudData?.jobs ?? <PrintJob>[],
      );
      final localFingerprint = _inventoryFingerprint(localFilaments, localJobs);

      // Nach einem bestätigten Gasttransfer kann die lokale Bereinigung
      // fehlgeschlagen sein. Identische Daten dürfen nicht erneut als
      // unabhängige Gastdaten zusammengeführt und geschrieben werden.
      if (hasLocalData && hasCloudAppData &&
          localFingerprint == cloudFingerprint) {
        syncStep = 'Identischen Gastbestand bereinigen';
        final cleared = await StorageService.clearLocalDataIfUnchanged(
          filaments: localFilaments,
          jobs: localJobs,
        );
        if (!cleared) {
          throw StateError('Gastbestand wurde während der Bereinigung geändert.');
        }
        if (_isDisposed || _dependencies.currentUid != user) {
          throw StateError('Benutzerwechsel nach Gastdaten-Bereinigung.');
        }
        filaments = List<Filament>.of(cloudData.filaments);
        jobs = List<PrintJob>.of(cloudData.jobs);
        _cloudWriteAuthorizedUid = user;
        return;
      }

      /// ======================
      /// FALL 1:
      /// Keine lokalen Gastdaten
      /// ======================

      if (!hasLocalData) {
        if (cloudData != null) {
          filaments = List<Filament>.of(cloudData.filaments);
          jobs = List<PrintJob>.of(cloudData.jobs);
        } else {
          filaments = [];
          jobs = [];
        }

        /// Fehlende Dichten aus dem Katalog ergänzen.
        ///
        /// Nur bei tatsächlichen Änderungen wird der
        /// vollständige Cloud-Bestand erneut gespeichert.
        syncStep = 'Materialdichten im Cloud-Bestand ergänzen';
        final updatedCount = FilamentDensityMigrationService.migrate(filaments);

        // Keine automatische Cloud-Schreiboperation beim ersten Laden.
        // Eine Migration bleibt zunächst nur im Arbeitsspeicher.
        if (updatedCount > 0) {
          debugPrint('[AppState] $updatedCount Dichten lokal ergänzt.');
        }
        _cloudWriteAuthorizedUid = user;
        return;
      }

      /// ======================
      /// FALL 2:
      /// Lokale Gastdaten vorhanden,
      /// aber keine App-Daten in der Cloud
      /// ======================

      if (!hasCloudAppData) {
        filaments = List<Filament>.from(localFilaments);
        jobs = List<PrintJob>.from(localJobs);

        /// Dichten vor der Übernahme ergänzen.
        syncStep = 'Materialdichten im Gastbestand ergänzen';
        FilamentDensityMigrationService.migrate(filaments);

        if (_dependencies.currentUid != user) {
          throw StateError('Benutzerwechsel vor Cloud-Speicherung.');
        }
        // Vor dem ersten Cloud-Schreibvorgang dauerhaft sichern.
        // Bei einem Verbindungsabbruch bleibt der übertragene Snapshot
        // für einen späteren Abgleich mit Firestore erhalten.
        syncStep = 'Gastimport vor Cloud-Schreibung sichern';
        syncStep = 'Zusammenführung lokal sichern';
        await StorageService.savePendingCloudInventory(
          uid: user,
          origin: 'guestImport',
          guestSourceFingerprint: _inventoryFingerprint(localFilaments, localJobs),
          expectedRevision: _cloudInventoryRevision!,
          filaments: filaments,
          jobs: jobs,
        );
        if (_isDisposed || _dependencies.currentUid != user) {
          throw StateError(
            'Benutzerwechsel nach Sicherung des Gasttransfers. '
            'Sicherung bleibt für den nächsten Abgleich erhalten.',
          );
        }
        syncStep = 'Firestore: Gastimport schreiben';
        syncStep = 'Firestore: Zusammenführung schreiben';
        _cloudInventoryRevision = await _dependencies.saveData(
          filaments: filaments,
          jobs: jobs,
          expectedUid: user,
          expectedRevision: _cloudInventoryRevision!,
        );
        // Ein erfolgreicher Netzwerkaufruf beweist nicht, dass die Anmeldung
        // inzwischen noch dieselbe ist. Gastdaten dann nicht bereinigen.
        if (_isDisposed || _dependencies.currentUid != user) {
          throw StateError('Benutzerwechsel nach Cloud-Speicherung.');
        }

        syncStep = 'Gastdaten nach Cloud-Übernahme bereinigen';
        syncStep = 'Gastdaten nach Zusammenführung bereinigen';
        final guestDataCleared = await StorageService.clearLocalDataIfUnchanged(
          filaments: localFilaments, jobs: localJobs,
        );
        if (!guestDataCleared) {
          throw StateError(
            'Gastbestand hat sich während der Übertragung verändert. '
            'Lokale Daten bleiben erhalten; erneuter Abgleich erforderlich.',
          );
        }
        if (_isDisposed || _dependencies.currentUid != user) {
          throw StateError('Benutzerwechsel vor Cloud-Sicherungsbereinigung.');
        }
        syncStep = 'Gastimport-Sicherung nach Übernahme bereinigen';
        syncStep = 'Zusammenführungs-Sicherung bereinigen';
        final pendingCleared =
            await StorageService.clearPendingCloudInventoryIfUnchanged(
          uid: user,
          expectedRevision: _cloudInventoryRevision! - 1,
          origin: 'guestImport',
          guestSourceFingerprint: _inventoryFingerprint(localFilaments, localJobs),
          filaments: filaments,
          jobs: jobs,
        );
        if (!pendingCleared) {
          throw StateError('Cloud-Sicherung wurde während der Übernahme geändert.');
        }

        /// Lokale Daten dürfen erst entfernt werden,
        /// nachdem das Speichern in Firestore erfolgreich war.
        if (_isDisposed || _dependencies.currentUid != user) {
          throw StateError('Benutzerwechsel nach Gastdaten-Bereinigung.');
        }
        _cloudWriteAuthorizedUid = user;

        return;
      }

      /// ======================
      /// FALL 3:
      /// Lokale UND Cloud-Daten vorhanden
      ///
      /// Beide Datenbestände werden zusammengeführt.
      /// Bestehende Cloud-Daten werden niemals einfach
      /// durch lokale Gastdaten ersetzt.
      /// ======================

      syncStep = 'Gast- und Cloud-Filamente zusammenführen';
      final mergedFilaments = _mergeFilaments(
        cloudData.filaments,
        localFilaments,
      );

      syncStep = 'Gast- und Cloud-Druckjobs zusammenführen';
      final mergedJobs = _mergeJobs(cloudData.jobs, localJobs);

      /// Fehlende Dichten im zusammengeführten Bestand
      /// automatisch ergänzen.
      syncStep = 'Materialdichten im zusammengeführten Bestand ergänzen';
      FilamentDensityMigrationService.migrate(mergedFilaments);

      /// Zuerst den vollständigen zusammengeführten Bestand
      /// erfolgreich in Firestore speichern.
      if (_dependencies.currentUid != user) {
        throw StateError('Benutzerwechsel vor Cloud-Speicherung.');
      }
      // Auch beim Zusammenführen wird vor dem Netzwerkaufruf gesichert.
      await StorageService.savePendingCloudInventory(
        uid: user,
        origin: 'guestImport',
        guestSourceFingerprint: _inventoryFingerprint(localFilaments, localJobs),
        expectedRevision: _cloudInventoryRevision!,
        filaments: mergedFilaments,
        jobs: mergedJobs,
      );
      if (_isDisposed || _dependencies.currentUid != user) {
        throw StateError(
          'Benutzerwechsel nach Sicherung der Gast-/Cloud-Zusammenführung. '
          'Sicherung bleibt für den nächsten Abgleich erhalten.',
        );
      }
      _cloudInventoryRevision = await _dependencies.saveData(
        filaments: mergedFilaments,
        jobs: mergedJobs,
        expectedUid: user,
        expectedRevision: _cloudInventoryRevision!,
      );
      if (_isDisposed || _dependencies.currentUid != user) {
        throw StateError('Benutzerwechsel nach Cloud-Speicherung.');
      }

      final guestDataCleared = await StorageService.clearLocalDataIfUnchanged(
        filaments: localFilaments, jobs: localJobs,
      );
      if (!guestDataCleared) {
        throw StateError(
          'Gastbestand hat sich während der Übertragung verändert. '
          'Lokale Daten bleiben erhalten; erneuter Abgleich erforderlich.',
        );
      }
      if (_isDisposed || _dependencies.currentUid != user) {
        throw StateError('Benutzerwechsel vor Cloud-Sicherungsbereinigung.');
      }
      final pendingCleared =
          await StorageService.clearPendingCloudInventoryIfUnchanged(
        uid: user,
        expectedRevision: _cloudInventoryRevision! - 1,
          origin: 'guestImport',
          guestSourceFingerprint: _inventoryFingerprint(localFilaments, localJobs),
        filaments: mergedFilaments,
        jobs: mergedJobs,
      );
      if (!pendingCleared) {
        throw StateError('Cloud-Sicherung wurde während der Übernahme geändert.');
      }

      /// Erst NACH erfolgreichem Cloud-Speichern werden
      /// die lokalen Gastdaten entfernt.
      if (_isDisposed || _dependencies.currentUid != user) {
        throw StateError('Benutzerwechsel nach Gastdaten-Bereinigung.');
      }
      _cloudWriteAuthorizedUid = user;

      filaments = mergedFilaments;
      jobs = mergedJobs;
    } catch (error, stackTrace) {
      _cloudWriteAuthorizedUid = null;
      _cloudInventoryRevision = null;
      _cloudLoadFailed = true;
      // Auch ohne lesbare lokale Sicherung muss die Oberfläche den
      // blockierten Synchronisierungszustand sofort erkennen.
      if (!_isDisposed) notifyListeners();
      debugPrint('[AppState][SYNC-DIAG] Fehlgeschlagener Schritt: $syncStep');
      debugPrint('[AppState][SYNC-DIAG] Fehlertyp: ${error.runtimeType}');
      debugPrint('[AppState] Cloud-Ladevorgang fehlgeschlagen: $error');
      debugPrintStack(stackTrace: stackTrace);

      /// Falls während des Vorgangs keine Anmeldung mehr
      /// vorhanden ist, werden weiterhin die lokalen Daten geladen.
      ///
      /// Wichtig:
      /// Bei einem Cloud-Fehler werden lokale Gastdaten nicht
      /// gelöscht, weil clearLocalData() nur nach einem
      /// erfolgreichen Cloud-Speichervorgang ausgeführt wird.
      if (_dependencies.currentUid == null) {
        await _loadLocalData();
      } else if (!_isDisposed &&
          loadingUid != null &&
          _dependencies.currentUid == loadingUid) {
        // Bei einem Konflikt bleibt der lokal gesicherte Stand lesbar,
        // aber Cloud-Schreibzugriff bleibt ausdrücklich gesperrt.
        // Niemals Sicherungen eines vorherigen Kontos anzeigen.
        try {
          final latest = await StorageService
              .loadLatestUnsyncedCloudInventory(loadingUid);
          final pending = latest == null
              ? await StorageService.loadPendingCloudInventory(loadingUid)
              : null;
          if (!_isDisposed &&
              _dependencies.currentUid == loadingUid) {
            if (latest != null) {
              filaments = List<Filament>.of(latest.filaments);
              jobs = List<PrintJob>.of(latest.jobs);
            } else if (pending != null) {
              filaments = List<Filament>.of(pending.filaments);
              jobs = List<PrintJob>.of(pending.jobs);
            }
            notifyListeners();
          }
        } catch (recoveryError) {
          debugPrint('[AppState] Lokale Konfliktansicht nicht verfügbar: '
              '$recoveryError');
        }
      }
    } finally {
      _isSyncing = false;
      _activeSyncCompletion = null;
      syncCompletion.complete();
      if (!_isDisposed && !isRetiring && !accountDeletionInProgress && _reloadRequested) {
        unawaited(_loadDataForCurrentUser());
      }
    }
  }

  /// Führt Cloud- und lokale Filamente anhand ihrer eindeutigen
  /// Filament-ID zusammen.
  ///
  /// Cloud-Daten bilden die Grundlage.
  /// Ein lokales Filament mit einer bisher unbekannten ID
  /// wird ergänzt.
  List<Filament> _mergeFilaments(
    List<Filament> cloudFilaments,
    List<Filament> localFilaments,
  ) {
    final merged = <Filament>[...cloudFilaments];

    final existingIds = cloudFilaments.map((filament) => filament.id).toSet();

    for (final localFilament in localFilaments) {
      if (!existingIds.contains(localFilament.id)) {
        merged.add(localFilament);
        existingIds.add(localFilament.id);
      }
    }

    return merged;
  }

  /// Führt Cloud- und lokale Druckjobs zusammen.
  ///
  /// PrintJob besitzt aktuell keine eigene ID.
  /// Deshalb wird aus allen gespeicherten Eigenschaften
  /// ein stabiler Vergleichsschlüssel erzeugt.
  ///
  /// Ein vollständig identischer Job wird dadurch nicht
  /// doppelt übernommen. Unterschiedliche Druckjobs bleiben
  /// erhalten.
  List<PrintJob> _mergeJobs(
    List<PrintJob> cloudJobs,
    List<PrintJob> localJobs,
  ) {
    final merged = <PrintJob>[...cloudJobs];

    final existingKeys = cloudJobs.map(_createPrintJobKey).toSet();

    for (final localJob in localJobs) {
      final key = _createPrintJobKey(localJob);

      if (!existingKeys.contains(key)) {
        merged.add(localJob);
        existingKeys.add(key);
      }
    }

    return merged;
  }

  String _createPrintJobKey(PrintJob job) {
    return [
      job.projectName,
      job.filamentBrand,
      job.material,
      job.variant,
      job.color.toARGB32().toString(),
      job.weightUsed.toString(),
      job.printMinutes.toString(),
      job.totalCost.toString(),
      job.date.toIso8601String(),
    ].join('|');
  }

  Future<void> _loadLocalData() async {
    final localInventory = await StorageService.loadInventory();
    filaments = List<Filament>.of(localInventory.filaments);
    jobs = List<PrintJob>.of(localInventory.jobs);

    /// Fehlende Dichten im Gastbestand ergänzen.
    final updatedCount = FilamentDensityMigrationService.migrate(filaments);

    /// Nur geänderte Filamente erneut speichern.
    if (updatedCount > 0) {
      await StorageService.saveFilaments(filaments);
    }
  }

  /// ================= SETTINGS =================

  Future<void> loadSettings() async {
    final settings = await SettingsService.loadSettings();

    themeMode = settings['themeMode'];

    if (themeMode == ThemeMode.light) {
      themeMode = ThemeMode.system;
      await SettingsService.saveThemeMode(ThemeMode.system);
    }

    locale = settings['locale'];

    warningPercent = settings['warningPercent'];

    sortMode = settings['sortMode'];
  }

  // Kanonische JSON-Repräsentation für den Vergleich bereits bestätigter
  // Cloud-Schreibungen. Kein Abgleich anhand bloßer Listenlängen.
  String _inventoryFingerprint(
    List<Filament> inventoryFilaments,
    List<PrintJob> inventoryJobs,
  ) {
    return jsonEncode({
      'filaments': inventoryFilaments.map((f) => f.toJson()).toList(),
      'jobs': inventoryJobs.map((j) => j.toJson()).toList(),
    });
  }

  /// ================= DATENSPEICHERUNG =================

  /// Captures the inventory that the user is about to replace. A ticket is
  /// single-use and becomes invalid after a session or inventory change.
  InventoryBackupImportTicket beginInventoryBackupImport() {
    if (inventoryEditingBlocked || _reloadRequested) {
      throw StateError('Backup-Import momentan gesperrt.');
    }
    return InventoryBackupImportTicket._(
      _backupImportOwner,
      _inventorySessionGeneration,
      _accountDeletionGeneration,
      _dependencies.currentUid,
      _inventoryFingerprint(filaments, jobs),
    );
  }

  bool _backupImportSessionCurrent(InventoryBackupImportTicket ticket) =>
      identical(ticket._owner, _backupImportOwner) &&
      ticket._sessionGeneration == _inventorySessionGeneration &&
      ticket._deletionGeneration == _accountDeletionGeneration &&
      ticket._uid == _dependencies.currentUid &&
      !_isDisposed &&
      !isRetiring &&
      isInitialized &&
      !_isSyncing &&
      !_reloadRequested &&
      !accountDeletionInProgress &&
      (ticket._uid == null ||
          (!_cloudLoadFailed &&
              _cloudWriteAuthorizedUid == ticket._uid &&
              _cloudInventoryRevision != null));

  void _requireBackupImportSession(InventoryBackupImportTicket ticket) {
    if (!_backupImportSessionCurrent(ticket) ||
        ticket._fingerprint != _inventoryFingerprint(filaments, jobs)) {
      throw StateError('Backup-Import: Sitzung oder Bestand wurde verändert.');
    }
  }

  /// Replace inventory and history only after confirmed persistence.
  /// The bytes are independently validated here; a UI preview alone is not
  /// sufficient. Existing recovery handles uncertain cloud write results.
  Future<void> restoreInventoryBackup({
    required Uint8List bytes,
    required InventoryBackupImportTicket ticket,
  }) async {
    if (ticket._used || inventoryEditingBlocked) {
      throw StateError('Backup-Import bereits verwendet oder gesperrt.');
    }
    _requireBackupImportSession(ticket);
    final backup = InventoryBackupCodec.decode(bytes);
    if (ticket._uid != null) InventoryBackupCloudLimits.validate(backup);
    ticket._used = true;
    _backupImportInProgress = true;
    try {
      notifyListeners();
      // Finish previously accepted saves before choosing the base revision.
      // No new regular inventory saves can be accepted while this lock holds.
      await _pendingSave;
      _requireBackupImportSession(ticket);

      await _enqueueInventorySave(
        uid: ticket._uid,
        savedFilaments: backup.filaments,
        savedJobs: backup.jobs,
        importSessionCurrent: () =>
            _backupImportSessionCurrent(ticket) &&
            ticket._fingerprint == _inventoryFingerprint(filaments, jobs),
      );

      // A late completion must not publish the inventory in another session
      // or during account deletion. The persistence result may already exist.
      if (_backupImportSessionCurrent(ticket) &&
          ticket._fingerprint != _inventoryFingerprint(filaments, jobs) &&
          ticket._uid != null) {
        _cloudWriteAuthorizedUid = null;
        _cloudLoadFailed = true;
      }
      _requireBackupImportSession(ticket);
      filaments = List<Filament>.of(backup.filaments);
      jobs = List<PrintJob>.of(backup.jobs);
    } finally {
      _backupImportInProgress = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// Ein Auftrag speichert einen unveränderlichen Snapshot. Firestore-Aufträge
  /// werden in der Reihenfolge ihrer Erstellung ausgeführt. Nach einem Fehler
  /// werden weitere Cloud-Schreibvorgänge bis zum erneuten Laden blockiert.
  Future<void> saveData() {
    if (_backupImportInProgress) {
      return Future<void>.error(StateError('Backup-Import läuft.'));
    }
    if (_isDisposed || isRetiring || accountDeletionInProgress) {
      return Future<void>.error(
        StateError('Speicherung während Kontolöschung blockiert.'),
      );
    }
    final user = _dependencies.currentUid;
    if (user != null) _ensureCloudWriteAllowed();

    // Deep Copy: Filamente und Spulen sind veränderliche Modellobjekte.
    final savedFilaments = filaments
        .map((f) => Filament.fromJson(f.toJson()))
        .toList(growable: false);
    final savedJobs = jobs
        .map((j) => PrintJob.fromJson(j.toJson()))
        .toList(growable: false);
    return _enqueueInventorySave(
      uid: user,
      savedFilaments: savedFilaments,
      savedJobs: savedJobs,
    );
  }

  Future<void> _enqueueInventorySave({
    required String? uid,
    required List<Filament> savedFilaments,
    required List<PrintJob> savedJobs,
    bool Function()? importSessionCurrent,
  }) {
    // Die Ausgangsrevision gehört zum Zeitpunkt der Auftragserstellung.
    // Spätere Anmeldungen dürfen sie nicht durch eine andere ersetzen.
    final queuedRevision = uid == null ? null : _cloudInventoryRevision;

    // Den neuesten Stand bereits beim Einreihen lokal sichern, nicht erst
    // wenn vorherige Netzwerkaufträge die Warteschlange freigeben.
    // Andernfalls kann ein Absturz nach einem blockierten älteren Auftrag
    // die noch nicht gestarteten neueren Änderungen verlieren.
    // Die StorageService-Exklusivwarteschlange bewahrt die Aufrufreihenfolge.
    final immediateCloudBackup = uid == null
        ? null
        : StorageService.saveLatestUnsyncedCloudInventory(
            uid: uid,
            filaments: savedFilaments,
            jobs: savedJobs,
          );

    final result = _pendingSave.then((_) async {
      if (uid != null) {
        try {
          // Erst den ursprünglichen UID-gebundenen Auftrag sichern. Ein
          // zwischenzeitlicher Kontowechsel darf den Snapshot nicht verlieren.
          // Abweichende vorhandene Sicherungen werden nicht überschrieben.
          if (queuedRevision == null) {
            throw StateError('Cloud-Inventarversion beim Auftrag nicht geladen.');
          }
          // Ein zweiter Auftrag derselben Sitzung darf die durch den ersten
          // Auftrag bestätigte Revision verwenden. Eine beim Einreihen
          // gespeicherte Revision wäre nach einem erfolgreichen Vorgänger
          // veraltet und würde einen falschen Versionskonflikt auslösen.
          // Bei einem Benutzerwechsel bleibt dagegen die ursprüngliche
          // Revision für die UID-gebundene Sicherung erhalten.
          final sameAuthorizedSession = !_isDisposed &&
              _dependencies.currentUid == uid &&
              _cloudWriteAuthorizedUid == uid &&
              !_cloudLoadFailed;
          final revision = sameAuthorizedSession
              ? (_cloudInventoryRevision ?? queuedRevision)
              : queuedRevision;
          // Vor dem Netzwerkaufruf persistent sichern. Bei einem Fehler
          // bleibt dieser Snapshot erhalten; weitere Writes werden gesperrt.
          // Die beim Einreihen gestartete Sicherung muss erfolgreich sein,
          // bevor irgendeine Cloud-Schreibung erlaubt wird.
          await immediateCloudBackup!;
          await StorageService.savePendingCloudInventory(
            uid: uid,
            expectedRevision: revision,
            filaments: savedFilaments,
            jobs: savedJobs,
          );
          // Nach der Sicherung wird die Sitzung nochmals geprüft. Ein
          // Benutzerwechsel darf keine Cloud-Schreibung mehr auslösen.
          if (_isDisposed ||
              _dependencies.currentUid != uid ||
              _cloudWriteAuthorizedUid != uid ||
              _cloudLoadFailed ||
              _cloudInventoryRevision != revision ||
              (importSessionCurrent != null && !importSessionCurrent())) {
            throw StateError(
              'Cloud-Schreibvorgang nach lokaler Sicherung abgebrochen: '
              'Benutzersitzung oder Synchronisierungsstatus verändert.',
            );
          }
          final nextRevision = await _dependencies.saveData(
            filaments: savedFilaments,
            jobs: savedJobs,
            expectedUid: uid,
            expectedRevision: revision,
          );
          if (_dependencies.currentUid == uid &&
              (importSessionCurrent == null || importSessionCurrent())) {
            _cloudInventoryRevision = nextRevision;
          }
          // Der Server kann bereits geschrieben haben, obwohl sich die
          // Anmeldung inzwischen geändert hat. In diesem Fall bleibt die
          // lokale Sicherung für einen späteren Abgleich erhalten.
          if (_isDisposed || _dependencies.currentUid != uid ||
              (importSessionCurrent != null && !importSessionCurrent())) {
            throw StateError(
              'Benutzerwechsel nach Cloud-Schreibung: '
              'lokale Sicherung bleibt zur Prüfung erhalten.',
            );
          }
          final pendingCleared =
              await StorageService.clearPendingCloudInventoryIfUnchanged(
            uid: uid,
            expectedRevision: revision,
            origin: 'regular',
            filaments: savedFilaments,
            jobs: savedJobs,
          );
          if (!pendingCleared) {
            throw StateError(
              'Cloud-Sicherung wurde während der Speicherung verändert.',
            );
          }
          // Nur exakt den bestätigten neuesten Stand entfernen. Falls
          // währenddessen ein neuerer Snapshot entstand, bleibt er erhalten.
          final latestCleared =
              await StorageService.clearLatestUnsyncedCloudInventoryIfUnchanged(
            uid: uid,
            filaments: savedFilaments,
            jobs: savedJobs,
          );
          if (!latestCleared) {
            if (importSessionCurrent != null) {
              throw StateError('Lokaler Backup-Snapshot wurde verändert.');
            }
            // Ein neuerer, bereits lokal gesicherter Auftrag kann noch in
            // _pendingSave warten. Der gerade erfolgreich bestätigte Auftrag
            // darf diesen Nachfolger nicht blockieren: dessen eigene
            // Cloud-Transaktion prüft die fortgeschriebene Revision.
            // Bei einem Abbruch bleibt der neuere Snapshot für den nächsten
            // Start erhalten; ein abweichender Cloud-Stand wird beim Laden
            // weiterhin ausdrücklich als Konflikt behandelt.
            debugPrint(
              '[AppState] Neuerer lokaler Snapshot bleibt für den '
              'nachfolgenden Speicherauftrag erhalten.',
            );
          }
        } catch (_) {
          if (_dependencies.currentUid == uid &&
              (importSessionCurrent == null || !_isSyncing)) {
            _cloudWriteAuthorizedUid = null;
            _cloudLoadFailed = true;
          }
          rethrow;
        }
      } else {
        final savedForGuest = await _dependencies.saveGuestInventoryIfCurrent(
          filaments: savedFilaments,
          jobs: savedJobs,
          // Der Snapshot wurde im Gastmodus erstellt. Die Anmeldung
          // wartet auf _pendingSave, bevor sie den Gastbestand importiert.
          // Eine inzwischen begonnene Anmeldung darf diesen Auftrag nicht
          // verwerfen, sonst fehlen die letzten Gaständerungen beim Import.
          isCurrentGuest: () =>
              !_isDisposed &&
              (importSessionCurrent == null || importSessionCurrent()),
        );
        if (!savedForGuest) {
          throw StateError(
            'Gast-Speicherauftrag wegen Benutzerwechsel abgebrochen.',
          );
        }
      }
    });
    _pendingSave = result.then<void>((_) {},
        onError: (Object error, StackTrace stack) {});
    return result;
  }

  /// ================= SETTINGS =================

  void setLocale(Locale newLocale) async {
    if (_isDisposed || isRetiring) return;
    locale = newLocale;
    await SettingsService.saveLocale(newLocale);
    if (!_isDisposed && !isRetiring) notifyListeners();
  }

  void setThemeMode(ThemeMode newTheme) async {
    if (_isDisposed || isRetiring) return;
    themeMode = newTheme;
    await SettingsService.saveThemeMode(newTheme);
    if (!_isDisposed && !isRetiring) notifyListeners();
  }

  void setWarningPercent(double value) async {
    if (_isDisposed || isRetiring) return;
    warningPercent = value;
    await SettingsService.saveWarningPercent(value);
    if (!_isDisposed && !isRetiring) notifyListeners();
  }

  void setSortMode(FilamentSortMode mode) async {
    if (_isDisposed || isRetiring) return;
    sortMode = mode;
    await SettingsService.saveSortMode(mode);
    if (!_isDisposed && !isRetiring) notifyListeners();
  }

  /// ================= WARNLOGIK =================

  double getRemainingPercent(Filament f) {
    if (f.totalWeight == 0) return 0;
    return (f.remainingWeight / f.totalWeight) * 100;
  }

  bool isCritical(Filament f) => getRemainingPercent(f) <= warningPercent;

  int get criticalCount => filaments.where(isCritical).length;

  // Erfasst eine Benutzeraktion nur nach erfolgreichem Abschluss von
  // saveData(). Monitoring-Fehler beeinflussen die Bestandsverwaltung nicht.
  Future<void> _saveFilamentAction(
    String eventName, {
    int spoolsAdded = 0,
    int spoolsDeleted = 0,
  }) async {
    final uidAtStart = _dependencies.currentUid;
    final deletionGeneration = _accountDeletionGeneration;

    try {
      await saveData();
    } catch (error, stackTrace) {
      debugPrint('[AppState] Filament-Speicherung fehlgeschlagen: $error');
      debugPrintStack(stackTrace: stackTrace);
      return;
    }

    // Allow guest events after a successful local save as well.
    // Never attribute an event to a different signed-in session.
    if (_isDisposed || isRetiring || accountDeletionInProgress ||
        deletionGeneration != _accountDeletionGeneration ||
        _dependencies.currentUid != uidAtStart) {
      return;
    }

    try {
      await _dependencies.trackEvent(eventName);
      // Count one spool action per successful save, not one event per spool.
      if (spoolsAdded > 0) {
        if (_isDisposed || isRetiring || accountDeletionInProgress ||
            deletionGeneration != _accountDeletionGeneration ||
            _dependencies.currentUid != uidAtStart) {
          return;
        }
        await _dependencies.trackEvent('spool_added');
      }
      if (spoolsDeleted > 0) {
        if (_isDisposed || isRetiring || accountDeletionInProgress ||
            deletionGeneration != _accountDeletionGeneration ||
            _dependencies.currentUid != uidAtStart) {
          return;
        }
        await _dependencies.trackEvent('spool_deleted');
      }
    } catch (error, stackTrace) {
      debugPrint('[AppState] Monitoring-Ereignis fehlgeschlagen: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  /// ================= FILAMENT =================

  void addFilament(Filament filament) {
    if (inventoryEditingBlocked) return;
    final existingValidNames = filament.colorNames
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty && name.toLowerCase() != 'unknown')
        .toList();

    if (existingValidNames.isNotEmpty) {
      filament.colorNames = existingValidNames.toSet().toList();
    } else {
      final List<String> detectedNames = [];
      for (final color in filament.colors) {
        final hex = color
            .toARGB32()
            .toRadixString(16)
            .substring(2)
            .toUpperCase();
        final name = FilamentCatalogService.findColorNameByHex(hex);
        if (!detectedNames.contains(name)) detectedNames.add(name);
      }
      final validNames = detectedNames
          .where(
            (name) => name.trim().isNotEmpty && name.toLowerCase() != 'unknown',
          )
          .toList();
      filament.colorNames = validNames.isNotEmpty
          ? validNames.toSet().toList()
          : ['Unknown'];
    }

    filaments.add(filament);
    unawaited(
      _saveFilamentAction(
        'filament_added',
        spoolsAdded: filament.spools.length,
      ),
    );
    notifyListeners();
  }

  void removeFilament(Filament filament) {
    if (inventoryEditingBlocked) return;
    final existed = filaments.any((f) => f.id == filament.id);
    if (!existed) return;
    filaments.removeWhere((f) => f.id == filament.id);
    unawaited(_saveFilamentAction('filament_deleted'));
    notifyListeners();
  }

  void updateFilament(Filament updated, {Set<String>? previousSpoolIds}) {
    if (inventoryEditingBlocked) return;
    final index = filaments.indexWhere((f) => f.id == updated.id);
    if (index == -1) return;

    // Eine unveränderliche Momentaufnahme der IDs muss vor dem Bearbeiten
    // erstellt werden, weil Filament-Objekte teilweise direkt mutiert werden.
    final currentSpoolIds = updated.spools.map((s) => s.id).toSet();
    final added = previousSpoolIds == null
        ? 0
        : currentSpoolIds.difference(previousSpoolIds).length;
    final deleted = previousSpoolIds == null
        ? 0
        : previousSpoolIds.difference(currentSpoolIds).length;

    filaments[index] = updated;
    unawaited(
      _saveFilamentAction(
        'filament_updated',
        spoolsAdded: added,
        spoolsDeleted: deleted,
      ),
    );
    notifyListeners();
  }

  Future<void> _trackJobEvent(String eventName) async {
    if (_isDisposed || isRetiring || accountDeletionInProgress) return;
    try {
      await _dependencies.trackEvent(eventName);
    } catch (error, stackTrace) {
      debugPrint('[AppState] Druckjob-Monitoring fehlgeschlagen: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  bool _rejectJobSave() {
    unawaited(_trackJobEvent('print_job_save_failed'));
    return false;
  }

  Future<void> _saveJobAction(String successEvent, {bool isNew = false}) async {
    final uidAtStart = _dependencies.currentUid;
    final deletionGeneration = _accountDeletionGeneration;
    try {
      await saveData();
    } catch (error, stackTrace) {
      debugPrint('[AppState] Druckjob-Speicherung fehlgeschlagen: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (isNew &&
          !accountDeletionInProgress &&
          deletionGeneration == _accountDeletionGeneration &&
          uidAtStart != null &&
          _dependencies.currentUid == uidAtStart &&
          !_isDisposed) {
        await _trackJobEvent('print_job_save_failed');
      }
      return;
    }
    if (_isDisposed || isRetiring || accountDeletionInProgress ||
        deletionGeneration != _accountDeletionGeneration ||
        _dependencies.currentUid != uidAtStart) {
      return;
    }

    await _trackJobEvent(successEvent);
  }

  /// ================= PRINT JOBS =================

  bool addJob(PrintJob job, bool deductStock) {
    if (inventoryEditingBlocked) return false;
    unawaited(_trackJobEvent('print_job_save_attempted'));
    if (!job.weightUsed.isFinite || job.weightUsed <= 0) {
      return _rejectJobSave();
    }
    final filamentIndex = filaments.indexWhere((f) => f.id == job.filamentId);
    if (filamentIndex < 0) {
      return _rejectJobSave();
    }
    final filament = filaments[filamentIndex];
    if (deductStock) {
      if (job.spoolUsage.length != 1) {
        return _rejectJobSave();
      }
      final selectedId = job.spoolUsage.keys.single;
      final matches = filament.spools.where((s) => s.id == selectedId);
      if (matches.length != 1) {
        return _rejectJobSave();
      }
      final spool = matches.single;
      if (!spool.weight.isFinite || spool.weight + 0.000001 < job.weightUsed) {
        return _rejectJobSave();
      }
      spool.weight -= job.weightUsed;
      _recalculateStock(filament);
      job.spoolUsage = {selectedId: job.weightUsed};
      job.stockDeducted = true;
    } else {
      job.spoolUsage = {};
      job.stockDeducted = false;
    }
    jobs.add(job);
    unawaited(_saveJobAction('print_job_saved', isNew: true));
    notifyListeners();
    return true;
  }

  bool canRestoreJob(PrintJob job) {
    if (!jobs.contains(job) || !job.stockDeducted || job.spoolUsage.isEmpty) {
      return false;
    }
    final filamentIndex = filaments.indexWhere((f) => f.id == job.filamentId);
    if (filamentIndex < 0) {
      return false;
    }
    final filament = filaments[filamentIndex];
    return job.spoolUsage.keys.every(
      (id) => filament.spools.any((spool) => spool.id == id),
    );
  }

  bool removeJob(PrintJob job, bool restoreStock) {
    if (inventoryEditingBlocked) return false;
    if (!jobs.contains(job)) {
      return false;
    }
    if (restoreStock) {
      if (!canRestoreJob(job)) {
        return false;
      }
      final filament = filaments.firstWhere((f) => f.id == job.filamentId);
      _credit(filament, job.spoolUsage);
    }
    jobs.remove(job);
    unawaited(_saveJobAction('print_job_deleted'));
    notifyListeners();
    return true;
  }

  bool _canDebit(Filament filament, double amount) {
    if (!amount.isFinite || amount < 0) {
      return false;
    }
    final available = filament.spools.fold<double>(
      0,
      (sum, spool) => sum + spool.weight,
    );
    return available + 0.000001 >= amount;
  }

  Map<String, double> _debit(Filament filament, double amount) {
    var remaining = amount;
    final usage = <String, double>{};
    for (final spool in filament.spools) {
      if (remaining <= 0.000001) break;
      final taken = spool.weight < remaining ? spool.weight : remaining;
      if (taken <= 0) continue;
      spool.weight -= taken;
      remaining -= taken;
      usage[spool.id] = taken;
    }
    _recalculateStock(filament);
    return usage;
  }

  void _credit(Filament filament, Map<String, double> usage) {
    for (final entry in usage.entries) {
      final spool = filament.spools.firstWhere((s) => s.id == entry.key);
      spool.weight += entry.value;
    }
    _recalculateStock(filament);
  }

  void _recalculateStock(Filament filament) {
    filament.remainingWeight = filament.spools.fold<double>(
      0,
      (sum, spool) => sum + spool.weight,
    );
  }

  bool updateJob(PrintJob oldJob, PrintJob updatedJob) {
    if (inventoryEditingBlocked) return false;
    final index = jobs.indexOf(oldJob);
    if (index == -1) {
      return false;
    }
    if (!updatedJob.weightUsed.isFinite || updatedJob.weightUsed < 0) {
      return false;
    }
    if (!oldJob.stockDeducted) {
      updatedJob.stockDeducted = false;
      updatedJob.spoolUsage = {};
      jobs[index] = updatedJob;
      unawaited(_saveJobAction('print_job_updated'));
      notifyListeners();
      return true;
    }
    if (!canRestoreJob(oldJob)) {
      return false;
    }
    final filament = filaments.firstWhere((f) => f.id == oldJob.filamentId);
    final difference = updatedJob.weightUsed - oldJob.weightUsed;
    final usage = Map<String, double>.from(oldJob.spoolUsage);
    // Jobs with one spool must never silently debit another spool.
    if (usage.length == 1) {
      final oldId = usage.keys.single;
      final targetId = updatedJob.spoolUsage.length == 1
          ? updatedJob.spoolUsage.keys.single
          : oldId;
      final oldMatches = filament.spools.where((s) => s.id == oldId);
      final targetMatches = filament.spools.where((s) => s.id == targetId);
      if (oldMatches.length != 1 || targetMatches.length != 1) {
        return false;
      }
      final oldSpool = oldMatches.single;
      final targetSpool = targetMatches.single;
      final available =
          targetSpool.weight + (targetId == oldId ? oldJob.weightUsed : 0);
      if (available + 0.000001 < updatedJob.weightUsed) {
        return false;
      }
      oldSpool.weight += oldJob.weightUsed;
      targetSpool.weight -= updatedJob.weightUsed;
      _recalculateStock(filament);
      updatedJob.stockDeducted = true;
      updatedJob.spoolUsage = updatedJob.weightUsed > 0
          ? {targetId: updatedJob.weightUsed}
          : <String, double>{};
      jobs[index] = updatedJob;
      unawaited(_saveJobAction('print_job_updated'));
      notifyListeners();
      return true;
    }
    if (difference > 0.000001) {
      if (!_canDebit(filament, difference)) {
        return false;
      }
      final additional = _debit(filament, difference);
      for (final entry in additional.entries) {
        usage.update(
          entry.key,
          (old) => old + entry.value,
          ifAbsent: () => entry.value,
        );
      }
    } else if (difference < -0.000001) {
      var toRestore = -difference;
      final credit = <String, double>{};
      for (final id in usage.keys.toList().reversed) {
        if (toRestore <= 0.000001) break;
        final existing = usage[id]!;
        final amount = existing < toRestore ? existing : toRestore;
        credit[id] = amount;
        final newAmount = existing - amount;
        if (newAmount <= 0.000001) {
          usage.remove(id);
        } else {
          usage[id] = newAmount;
        }
        toRestore -= amount;
      }
      _credit(filament, credit);
    }
    updatedJob.stockDeducted = true;
    updatedJob.spoolUsage = usage;
    jobs[index] = updatedJob;
    unawaited(_saveJobAction('print_job_updated'));
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _authSubscription?.cancel();
    super.dispose();
  }
}
