import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/filament.dart';
import '../models/print_job.dart';
import '../services/filament_catalog_service.dart';
import '../services/firestore_service.dart';
import '../services/monitoring_v2_service.dart';
import '../services/storage_service.dart';

/// Production adapters for AppState. Tests can override external operations
/// without initializing Firebase or changing the inventory algorithms.
class AppStateDependencies {
  late final MonitoringV2Service _monitoring = MonitoringV2Service();

  String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  Stream<String?> authStateChanges() =>
      FirebaseAuth.instance.authStateChanges().map((user) => user?.uid);

  Future<void> loadCatalog() => FilamentCatalogService.loadCatalog();

  Future<int> migrateMissingSpoolIds({required String expectedUid}) =>
      FirestoreService.migrateMissingSpoolIds(expectedUid: expectedUid);

  Future<FirestoreData?> loadData({required String expectedUid}) =>
      FirestoreService.loadData(expectedUid: expectedUid);

  Future<int> saveData({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required String expectedUid,
    required int expectedRevision,
  }) => FirestoreService.saveData(
    filaments: filaments,
    jobs: jobs,
    expectedUid: expectedUid,
    expectedRevision: expectedRevision,
  );

  Future<bool> saveGuestInventoryIfCurrent({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required bool Function() isCurrentGuest,
  }) => StorageService.saveGuestInventoryIfCurrent(
    filaments: filaments,
    jobs: jobs,
    isCurrentGuest: isCurrentGuest,
  );

  Future<bool> trackEvent(String eventName) => _monitoring.trackEvent(eventName);

  Future<void> clearDeletedAccountCloudBackups({required String uid}) =>
      StorageService.clearDeletedAccountCloudBackups(uid: uid);
}
