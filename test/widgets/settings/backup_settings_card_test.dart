import 'dart:async';
import 'dart:typed_data';

import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/models/filament.dart';
import 'package:filament_manager_v2/models/print_job.dart';
import 'package:filament_manager_v2/models/spool.dart';
import 'package:filament_manager_v2/services/inventory_backup_codec.dart';
import 'package:filament_manager_v2/services/inventory_backup_file_service.dart';
import 'package:filament_manager_v2/services/storage_service.dart';
import 'package:filament_manager_v2/state/app_state.dart';
import 'package:filament_manager_v2/state/app_state_dependencies.dart';
import 'package:filament_manager_v2/widgets/settings/backup_settings_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _importKey = ValueKey('backup-import');
const _exportKey = ValueKey('backup-export');
const _replaceKey = ValueKey('backup-confirm-replace');

Filament _filament(String id) => Filament(
  id: id,
  brand: 'Test',
  material: 'PLA',
  variant: 'Basic',
  diameter: 1.75,
  density: 1.24,
  totalWeight: 1000,
  remainingWeight: 750,
  price: 12,
  nozzleTemp: 200,
  bedTemp: 60,
  color: Colors.black,
  colorNames: ['Black'],
  spools: [Spool(id: '$id-spool', weight: 750)],
);

class _Dependencies extends AppStateDependencies {
  final auth = StreamController<String?>.broadcast(sync: true);
  int writes = 0;
  bool failSave = false;
  Completer<void>? gate;

  @override
  String? get currentUid => null;

  @override
  Stream<String?> authStateChanges() => auth.stream;

  @override
  Future<void> loadCatalog() async {}

  @override
  Future<bool> saveGuestInventoryIfCurrent({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    required bool Function() isCurrentGuest,
  }) async {
    writes++;
    await gate?.future;
    if (failSave) throw StateError('Simulated write failure');
    return isCurrentGuest();
  }
}

class _Files extends InventoryBackupFileService {
  _Files();

  Uint8List? incoming;
  Object? pickError;
  Object? saveError;
  Completer<Uint8List?>? pickGate;
  Completer<InventoryBackupExportResult>? saveGate;
  InventoryBackupExportResult exportResult = InventoryBackupExportResult.saved;
  Uint8List? savedBytes;
  int pickCalls = 0;
  int saveCalls = 0;

  @override
  Future<Uint8List?> pickBackup() async {
    pickCalls++;
    final error = pickError;
    if (error != null) throw error;
    if (pickGate != null) return pickGate!.future;
    return incoming;
  }

  @override
  Future<InventoryBackupExportResult> saveBackup({
    required Uint8List bytes,
    required String dialogTitle,
  }) async {
    saveCalls++;
    savedBytes = bytes;
    final error = saveError;
    if (error != null) throw error;
    if (saveGate != null) return saveGate!.future;
    return exportResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppState state;
  late _Dependencies dependencies;
  late _Files files;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.saveInventory(filaments: [_filament('old')], jobs: []);
    dependencies = _Dependencies();
    files = _Files();
    state = AppState(dependencies: dependencies);
    await state.initialization;
    files.incoming = InventoryBackupCodec.encode(
      filaments: [_filament('new'), _filament('second')],
      jobs: [],
    );
  });

  tearDown(() async {
    state.dispose();
    await dependencies.auth.close();
  });

  Future<void> showCard(WidgetTester tester, {String language = 'de'}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ListView(
            children: [
              BackupSettingsCard(
                appState: state,
                fileService: files,
                initiallyExpanded: true,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openImport(WidgetTester tester) async {
    await tester.tap(find.byKey(_importKey));
    await tester.pump();
    // The operation has an indeterminate progress bar until confirmation.
    // Pump only the dialog transition, not pumpAndSettle at this point.
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> finishDialog(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  bool enabled(WidgetTester tester, Key key) =>
      tester.widget<ElevatedButton>(find.byKey(key)).onPressed != null;

  // The actual AppState was initialized in the real async setUp zone. Its
  // save queue can schedule continuations there, while widget callbacks and
  // animations use the widget tester's fake clock. Give both zones a turn.
  // Never wait for an indeterminate progress animation with pumpAndSettle
  // before the persistence operation has reached the expected checkpoint.
  Future<void> pumpUntil(
    WidgetTester tester,
    bool Function() condition, {
    required String description,
  }) async {
    for (var attempt = 0; attempt < 60; attempt++) {
      if (condition()) return;
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(condition(), isTrue, reason: description);
  }

  Future<void> waitForImportCompletion(WidgetTester tester) async {
    await pumpUntil(
      tester,
      () => !state.backupImportInProgress && enabled(tester, _importKey),
      description: 'The restore must finish and release the import button.',
    );
    await tester.pumpAndSettle();
  }

  testWidgets('German confirmation shows old and incoming counts; cancel is safe',
      (tester) async {
    await showCard(tester);
    await openImport(tester);
    expect(find.text('Bestand vollständig ersetzen?'), findsOneWidget);
    expect(find.text('Aktuell: 1 Filamente, 0 Druckaufträge.'), findsOneWidget);
    expect(find.text('Sicherung: 2 Filamente, 0 Druckaufträge.'), findsOneWidget);
    expect(dependencies.writes, 0);
    expect(state.filaments.single.id, 'old');
    await finishDialog(tester, find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(dependencies.writes, 0);
    expect(state.filaments.single.id, 'old');
    expect(enabled(tester, _importKey), isTrue);
    expect(find.text('Backup erfolgreich wiederhergestellt.'), findsNothing);
  });

  testWidgets('English confirmation also explicitly warns about replacement',
      (tester) async {
    await showCard(tester, language: 'en');
    await openImport(tester);
    expect(find.text('Replace your entire inventory?'), findsOneWidget);
    expect(find.text('Current: 1 filaments, 0 print jobs.'), findsOneWidget);
    expect(find.text('Backup: 2 filaments, 0 print jobs.'), findsOneWidget);
    await finishDialog(tester, find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(dependencies.writes, 0);
  });

  testWidgets('confirmed import reports success only after persistence',
      (tester) async {
    await showCard(tester);
    final gate = Completer<void>();
    dependencies.gate = gate;
    try {
      await openImport(tester);
      await finishDialog(tester, find.byKey(_replaceKey));
      await pumpUntil(
        tester,
        () => dependencies.writes == 1,
        description: 'The confirmed restore must reach the persistence adapter.',
      );
      expect(dependencies.writes, 1);
      expect(state.backupImportInProgress, isTrue);
      expect(state.filaments.single.id, 'old');
      expect(enabled(tester, _importKey), isFalse);
      expect(enabled(tester, _exportKey), isFalse);
      expect(find.text('Backup erfolgreich wiederhergestellt.'), findsNothing);
    } finally {
      if (!gate.isCompleted) gate.complete();
    }
    await waitForImportCompletion(tester);
    expect(dependencies.writes, 1);
    expect(state.filaments.map((f) => f.id), ['new', 'second']);
    expect(find.text('Backup erfolgreich wiederhergestellt.'), findsOneWidget);
    expect(enabled(tester, _importKey), isTrue);
  });

  testWidgets('empty backup must also be explicitly confirmed', (tester) async {
    files.incoming = InventoryBackupCodec.encode(filaments: [], jobs: []);
    await showCard(tester);
    await openImport(tester);
    expect(find.text('Sicherung: 0 Filamente, 0 Druckaufträge.'), findsOneWidget);
    expect(state.filaments.single.id, 'old');
    await finishDialog(tester, find.byKey(_replaceKey));
    await waitForImportCompletion(tester);
    expect(state.filaments, isEmpty);
    expect(dependencies.writes, 1);
  });

  testWidgets('cancelled picker makes no change and displays no success',
      (tester) async {
    files.incoming = null;
    await showCard(tester);
    await openImport(tester);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(dependencies.writes, 0);
    expect(state.filaments.single.id, 'old');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('invalid backup is rejected before the confirmation',
      (tester) async {
    files.incoming = Uint8List.fromList([123]);
    await showCard(tester);
    await openImport(tester);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(dependencies.writes, 0);
    expect(state.filaments.single.id, 'old');
    expect(find.text('Ungültige oder beschädigte Sicherungsdatei. Dein Bestand wurde nicht geändert.'),
        findsOneWidget);
  });

  testWidgets('oversized file gets its own localized error', (tester) async {
    files.pickError = const InventoryBackupFileSizeException();
    await showCard(tester);
    await openImport(tester);
    await tester.pumpAndSettle();
    expect(find.text('Die Sicherungsdatei ist zu groß. Es sind höchstens 10 MiB pro Datei erlaubt.'),
        findsOneWidget);
    expect(dependencies.writes, 0);
  });

  testWidgets('failed file read does not mutate inventory', (tester) async {
    files.pickError = StateError('Read failure');
    await showCard(tester);
    await openImport(tester);
    await tester.pumpAndSettle();
    expect(find.text('Die Sicherungsdatei konnte nicht gelesen werden.'), findsOneWidget);
    expect(dependencies.writes, 0);
    expect(state.filaments.single.id, 'old');
  });

  testWidgets('failed save never shows successful restoration', (tester) async {
    dependencies.failSave = true;
    await showCard(tester);
    await openImport(tester);
    await finishDialog(tester, find.byKey(_replaceKey));
    await waitForImportCompletion(tester);
    expect(dependencies.writes, 1);
    expect(state.filaments.single.id, 'old');
    expect(find.textContaining('Die Wiederherstellung konnte nicht bestätigt werden.'), findsOneWidget);
    expect(find.text('Backup erfolgreich wiederhergestellt.'), findsNothing);
  });

  testWidgets('inventory changed while picker open rejects stale confirmation',
      (tester) async {
    final gate = Completer<Uint8List?>();
    files.pickGate = gate;
    await showCard(tester);
    await openImport(tester);
    expect(enabled(tester, _importKey), isFalse);
    expect(enabled(tester, _exportKey), isFalse);
    state.filaments.add(_filament('added-later'));
    gate.complete(files.incoming);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await finishDialog(tester, find.byKey(_replaceKey));
    await tester.pumpAndSettle();
    expect(state.filaments.map((f) => f.id), ['old', 'added-later']);
    expect(dependencies.writes, 0);
    expect(find.textContaining('Die Wiederherstellung konnte nicht bestätigt werden.'), findsOneWidget);
  });

  testWidgets('closing settings while picker is open prevents a late import',
      (tester) async {
    final gate = Completer<Uint8List?>();
    files.pickGate = gate;
    await showCard(tester);
    await openImport(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    gate.complete(files.incoming);
    await tester.pumpAndSettle();
    expect(state.filaments.single.id, 'old');
    expect(dependencies.writes, 0);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('export waits for confirmation from the file service',
      (tester) async {
    final gate = Completer<InventoryBackupExportResult>();
    files.saveGate = gate;
    await showCard(tester);
    await tester.tap(find.byKey(_exportKey));
    await tester.pump();
    expect(files.saveCalls, 1);
    expect(InventoryBackupCodec.decode(files.savedBytes!).filaments.single.id, 'old');
    expect(find.text('Backup gespeichert.'), findsNothing);
    expect(enabled(tester, _exportKey), isFalse);
    gate.complete(InventoryBackupExportResult.saved);
    await tester.pumpAndSettle();
    expect(find.text('Backup gespeichert.'), findsOneWidget);
    expect(dependencies.writes, 0);
  });

  testWidgets('cancelled export does not show success', (tester) async {
    files.exportResult = InventoryBackupExportResult.cancelled;
    await showCard(tester);
    await tester.tap(find.byKey(_exportKey));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(enabled(tester, _exportKey), isTrue);
  });

  testWidgets('web handoff does not claim that a file was saved', (tester) async {
    files.exportResult = InventoryBackupExportResult.browserDownload;
    await showCard(tester, language: 'en');
    await tester.tap(find.byKey(_exportKey));
    await tester.pumpAndSettle();
    expect(find.text('Backup saved.'), findsNothing);
    expect(find.textContaining('The download was handed over to the browser.'), findsOneWidget);
  });

  testWidgets('failed export shows a localized error', (tester) async {
    files.saveError = StateError('Write failed');
    await showCard(tester);
    await tester.tap(find.byKey(_exportKey));
    await tester.pumpAndSettle();
    expect(find.textContaining('Das Backup konnte nicht exportiert werden.'), findsOneWidget);
    expect(find.text('Backup gespeichert.'), findsNothing);
    expect(dependencies.writes, 0);
  });

  testWidgets('retired AppState disables both backup operations', (tester) async {
    // The retirement awaits the subscription and save queue initialized in
    // setUp. Await it in real time, with a bound, rather than awaiting a
    // real-zone future directly under the widget tester's fake clock.
    await tester.runAsync(() async {
      await state.retireForAccountDeletionRecovery().timeout(
        const Duration(seconds: 5),
      );
    });
    expect(state.isRetiring, isTrue);
    expect(state.inventoryEditingBlocked, isTrue);
    await showCard(tester);
    expect(enabled(tester, _importKey), isFalse);
    expect(enabled(tester, _exportKey), isFalse);
    expect(files.pickCalls, 0);
    expect(files.saveCalls, 0);
  });
}
