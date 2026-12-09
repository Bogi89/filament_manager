# FilaLog – Teil 2: Technischer Stand und Fortsetzung
Stand: 09.12.2026 | 509 fortgeschriebene Prüfungen (502 automatisiert/technisch + 7 historisch praktisch) | Abschlussregression 476/476 | Sicherungszähler vor Dokumentationsübernahme 1/4 | Schritt 6.7.7

## Abschlussstand 09.12.2026
- 6.5 abgeschlossen: zwei sequenzielle Web-Integrationstests, gleicher Browserkontext und Origin, neuer Tab/frischer App-Runtime. Persistenter Profilmarker, leerer Gastbestand, erneute Registrierung derselben E-Mail, neue UID, Trial-Erhalt, Emulator-Verifizierung, leerer Bestand und keine alten UID-Backups geprüft. Beide Läufe erfolgreich, Exit 0. Kein vollständiger Browserprozess-Neustart, keine echte E-Mail-Zustellung.
- Änderungen in 6.5: tools/filalog_emulator/run_integration_test.js, integration_test/account_deletion_test.dart, integration_test/account_restart_registration_test.dart. Explizites Chromium-Profil und Wiederverwendung des alten Tabs verursachten Testinfrastrukturfehler; neuer Tab und Prozessbereinigung erfolgreich. Keine produktive App-Datei in 6.5 geändert. Nachlauf: keine Chrome/Chromium/ChromeDriver-Prozesse, /dev/shm 64 MB frei.
- 6.6 abgeschlossen im vereinbarten Prüfumfang: sechs Recovery-Emulatortests und 92 Flutter-Tests erneut bestanden; keine Dateiänderungen. Expired/Unverified über bestehende automatisierte Abdeckung, keine zusätzliche praktische Google-Reauth, tatsächliche HTTP-Unterbrechung oder zeitgesteuerte Scheduler-Ausführung nachgewiesen.
- 6.7.1–6.7.6 abgeschlossen: Flutter 293, Backend 152, Firestore-Regeln 24, Lösch-/Recovery-Emulator 7 (1+6), zusammen 476/476. Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos. Web Release 57,8 s erfolgreich, WASM dry run erfolgreich. Kein echter WASM- oder Android-Build.
- 509 ist fortgeschriebener Prüfstand, kein einzelner Testlauf. Wiederholungen nicht erneut addiert. Letzte bestätigte Sicherung 508; neue Sicherung und Git-Abgleich noch offen. Monitoring V2 im Entwicklungsstand disabled; Live-Konfiguration nicht verifiziert. Kein Deployment.
- Nächste Schritte: 6.7.7 Dokumentationsübernahme, 6.7.8 TAR.GZ-Sicherung, 6.8 Git-Status/Commit/Push/Remote-Abgleich, 7 Google Play Billing, 8 Paddle, 9 Monitoring V2, 10 Rechtstexte, 11 Restfunktionen, 12 Releaseprüfungen, 13 Veröffentlichung. Nur Reihenfolge der Zahlungsarbeitspakete getauscht.

## Letzte bestätigte Sicherung und Git (historischer Stand 08.12.)
~/FilaLog_FirebaseStudio_Kontoloeschung_Schritt_6_4_Abgeschlossen_508Tests_OK_2026-12-08.tar.gz, 88 MB, 08.12. 09:14, GZIP/TAR OK; identische Kopie ~/filament_manager/ mit cmp 09:16 bestätigt. Kein Restore. 3,5 GB frei vor Kopie. Sicherungszähler 0/4. Letzter bestätigter Git-Stand 7e5c1cb08efbd78dcaad7d21ca92f392485ea107 vom 02.12.; nicht als aktueller Remote-Stand ausgeben. Sicherungen 282/428/471/483/505/507/508; 505 war 1,6 GB wegen verschachtelter Archive, neuere 88 MB. .emu 5,2 GB unangetastet, tools/filament_density ca. 531 MB erhalten. Am 07.12. nur generierte myapp/build und .dart_tool, Projektbuild, vier alte Teststages/logs und acht byteidentische unversionierte Archivkopien entfernt. Kein fremder Quellcode gelöscht.
Sicherungsbefehl (Dateiname beim nächsten Meilenstein anpassen):
```bash
cd ~/filament_manager && BACKUP="$HOME/FilaLog_FirebaseStudio_Kontoloeschung_Schritt_6_4_Abgeschlossen_508Tests_OK_2026-12-08.tar.gz" && tar --exclude='./.git' --exclude='./.dart_tool' --exclude='./build' --exclude='node_modules' --exclude='./.firebase' --exclude='*.log' --exclude='./*.tar.gz' --exclude='./*.zip' -czf "$BACKUP" . && gzip -t "$BACKUP" && tar -tzf "$BACKUP" >/dev/null && ls -lh "$BACKUP" && df -h "$HOME"
```
Nicht erneut auf denselben Dateinamen schreiben; Kopie zum Download mit cp -n und cmp. Archive/Builds bewusst ausgeschlossen, kein vollständiger Maschinenrestore.

## Fortschritt seit 4.5
- 4.6: Controller 23, Widgets 20, Page 14 Tests bestanden. 4.7: veralteten Counter-Test durch begrenzten AppState/Provider-Startup-Smoke ersetzt; keine echte MyApp-Integration behaupten. 183 Flutter, 140 Backend, 24 Rules, 7 Lösch-Emulator, 7 historische Browser =361. Web Release OK.
- 5: gemeinsame AccountDeletionEntry, AccountSettingsCard, SettingsPage, TrialExpiredPage, VerifyEmailPage. Gast Login/Registrierung; registriert Logout/Löschung. Drei Löschzugänge, auch unverified/expired. Modulare Dependencies/Controller, Sitzungsgeneration und A→B→A-Schutz, Streamfehler, gegenseitige Aktionssperren, stale callbacks, sichere Navigation, Fehlerhinweis DE/EN. Abo-Hinweis separat kündigen, keine automatische Kündigung. Entry 19 Tests, Settings 24, Trial Controller 23 + Widgets12, Verify Controller18 + Widgets12, Hinweis2. Gesamtlauf 293 Flutter+140 Backend+24 Rules+7 Emulator=464, +7 historisch=471. 03.12. Web Release 56.4s. Backup 471 OK.
- 6.1: lib/config/app_environment.dart (production default, emulator web-only), lib/services/firebase_initialization_service.dart und main.dart, Demo-FirebaseOptions, Auth/Firestore/Functions Emulator. Produktionsoptionen und firebase.json unverändert. functions/user_trial.js aus index.js ausgelagert, 10 Tests; zwei integration_contract.spec.js angepasst, +2 Tests; Backend 152/152. tools/filalog_emulator/backend_entry.js und prepare_backend.js isolieren Backend, fake RSA credential, Node20, lokale Guards, nur Trial/Delete/Status/Resume. Drei unauthentifizierte Callable-Checks. build_web.js separater Build ohne Paddle SDK; Guards in paddle_subscription_service_web.dart, paypal_subscription_service.dart, monitoring_v2_service.dart. 7 statische Checks. browser_smoke.js Chromium/CDP, first frame OK, fünf Firebase SDK 11.9.1 Module statisch geladen, Roboto/GSI blockiert. Keine vollständige Netzisolation nachgewiesen.
- 6.2: deletion_smoke.js 9/9 (Testkonto, Trial, Firestore, Reauth, Delete, completed Status, falscher Key, Firestore weg, Auth weg/Login abgewiesen). 505 Prüfungen.
- 6.3: browser_ui_probe.js 28 Semantikelemente, Loginseite erreicht; CDP-Eingabe unzuverlässig, kein App-Fehler belegt. Flutter integration_test SDK dev dependency, test_driver/integration_test.dart, integration_test/account_deletion_test.dart, run_integration_test.js. Release statt Debug, tester.runAsync real100ms, pump, Controller-Eingabe, Settings BottomNavigationBar Index5, lazy ListView scrollUntilVisible. 08.12. d.35 erfolgreich, 62.5s Build, Exit0, 507 Prüfungen. Keine physische Tastatureingabe getestet.
- 6.4: vorhandene 7 Backend-Emulatortests (1 verknüpfte Daten +6 Recovery), 9 Storage- und 13 AppState-Tests abgeglichen, nicht neu gezählt. Test erweitert um Filament mit zwei Spulen 1000/500g, Druckjob 250g aus erster Spule, Firestore serverseitig 750/500g und Job/stockDeducted geprüft. Pending/latest UID-Backups erzeugt und nach Löschung null, AppState leer. Analyzer 4 bekannte Infos. 08.12. Integrationstest Build60.6s, All tests passed, Exit0, Firestore/Auth/Login OK. Nur Testdatei geändert. 508 fortgeschrieben (zusätzliche erfolgreiche Ausführung desselben erweiterten Tests, nicht zwei unabhängige Testfälle).

## Historischer Teststand 508 und Befehle (vor 6.5)
293 Flutter +152 Backend +24 Rules +7 Lösch-Emulator +23 technische Checks +2 UI-Integrationsausführungen =501; +7 historische praktische =508. Keine frische Gesamtregression nach Schritt6; bei 6.7 durchführen. Analyzer storage_service.dart 232:7,433:7,434:7,435:7 use_null_aware_elements, keine Fehler/Warnungen. Web WASM dry run ist kein echter WASM-Build.
```bash
cd ~/filament_manager && flutter analyze --no-fatal-infos
```
```bash
cd ~/filament_manager && node --check tools/filalog_emulator/run_integration_test.js && firebase emulators:exec --project demo-filalog-deletion --config .dart_tool/filalog-deletion-0GkXsH/firebase.json --only auth,firestore,functions "node tools/filalog_emulator/run_integration_test.js"
```
Flutter 3.44.1/Dart3.12.1, Node20.19.1, CLI15.1.0, JDK17, .idx stable-24.11. Production functions engines24, Emulator20. Auth9099 Firestore8080 Functions5001 Hub4400 Logging4500, Web8090 Driver4444, loopback. Demo stage .dart_tool/filalog-deletion-0GkXsH, Web smoke .dart_tool/filalog-web-yhzZIq/web. Diese generierten Verzeichnisse sind nicht im Backup, bei Restore prepare_backend.js erneut nutzen. ChromeDriver 138.0.7204.183 unter .dart_tool/filalog-chromedriver/chromedriver-linux64/chromedriver, Chromium138.0.7204.49. LD_LIBRARY_PATH im Runner enthalten. Keine Updates. ADC-Warnung trotz fake Admin credential, IPv6 Eventarc/Tasks nicht verfügbar, IPv4 OK; AppCheck MISSING erwartet im Demo; Resume-Scheduler ignoriert ohne PubSub. Keine produktiven Dienste absichtlich angesprochen, keine absolute Isolation behaupten. Runner TLS-Proxy erlaubt www.gstatic.com:443 hostweit, keine Pfadbegrenzung. Logs können künstliche Credentials enthalten; nicht veröffentlichen. Letztes Log filalog-integration-logs-pJeyiF/chromedriver.log. Runner bereinigt Stage/Driver/Proxy, Logs bleiben; Größe im Blick behalten.

## Offene Zahlungsprüfungen nach Git
Google Play zuerst: parallele Initialisierung, UID-Wechsel, SHA-256 obfuscatedAccountId, Restore, Abschluss erst nach serverseitiger Verifizierung, verspätete Events. Paddle danach: Checkout-Referenz und UID-Wechsel, PROCESSING-Webhook 200 bei Parallelzustellung, Freischaltung vor Kaufaufzeichnung, verspätete Events, Kündigung/Refund. Keine bestätigten Produktionsfehler allein aus diesen Risiken ableiten. Keine neue Großbaustelle.

## Historischer technischer Nachweis bis 02.12. (nicht aktueller Arbeitsauftrag)
## 1. Verifizierter Git-Checkpoint
Repository https://github.com/Bogi89/filament_manager, ~/filament_manager, beta-cache-fix. HEAD und tatsächlich abgefragter Remote-Branch identisch: 7e5c1cb08efbd78dcaad7d21ca92f392485ea107. Vorher 6337608ec686bce467882a0ad45b988d51cfe32f (30.11.). Commit: Save FilaLog development checkpoint: account deletion recovery, security, UI and localization through step 4.5. 39 Dateien, 11 geändert, 28 neu, +3086/-53. Staging whitespace check erfolgreich, keine offenen versionierten Änderungen. Kein Force-Push. Lokal keine .github/workflows; externe Deployment-Integrationen nicht geprüft. Kein manuelles Deployment. Unversionierte Archive, Kataloge, temporäre Dateien und alte Backups bewusst erhalten.

## 2. Sicherungen
Letzte vom Nutzer als gespeichert bestätigte Datei: FilaLog_FirebaseStudio_Kontoloeschung_Schritt_4_5_Abgeschlossen_235Tests_OK_2026-12-02.tar.gz. Existenz auch durch Git-Ausgabe belegt, nicht als Upload unabhängig auf CRC/Restore geprüft. Vorheriges hochgeladenes Archiv FilaLog_FirebaseStudio_Kontoloeschung_Schritt_4_1_Abgeschlossen_224Tests_OK_2026-12-02.tar.gz: 85.502.515 Bytes, 835 TAR-Einträge, ZIP/GZIP geprüft, kein vollständiger Restore. Schritt-3.5-Archiv 85.500.230 Bytes, 833 Einträge, geprüft. Vier Änderungen seit 4.1: 4.2, 4.3, 4.4, 4.5; Sicherung erstellt laut Nutzer, vor formalem Reset des Zählers Integrität der 4.5-Sicherung bestätigen. Git-Sicherung unabhängig erfolgreich. Speicher zuletzt 3,2 GB frei. .emu (5,2 GB) und myapp (anderes Projekt, 2,1 GB) nicht anfassen. Gradle-Caches wurden bereinigt, regenerieren sich beim Android-Build. Keine SDK-Upgrades.

## 3. Architektur und bisherige Sicherheitsarbeit
Flutter modular: lib/auth/pages, services, controllers, widgets; lib/state, lib/services, lib/l10n; test/auth, test/services, test/state. Firebase Functions europe-west1; Node engines 24, lokale Node-Version 20.19.1, CLI 15.1.0, Java17. Keine Updates durchgeführt. Gast-Sync am 23.11. durch firestore_service.dart korrigiert, 37/37 Service-Tests und praktischer Neustart-/Login-Test bestanden. Nicht ohne konkreten neuen Fehler erneut bearbeiten. Firestore /users/{uid}/appData/main nur Owner ohne Lösch-Lock, create/update auf filaments/jobs begrenzt, client delete false. accountDeletionLocks und guestAnalytics clientseitig gesperrt. StorageService clearDeletedAccountCloudBackups(uid) entfernt UID-bezogene pending/latest unsynced Backups. AppState blockiert neue Änderungen während Löschung und wartet laufende Saves ab.

Backend account_deletion.js und account_deletion_lock.js: aktuelle Auth max. 5 Minuten, confirm true, Status-Key, transaktionaler Lock, 15 Minuten Lease gegenüber 540s Function-Timeout, rekursive Löschung, Batches 200, Status completed/failed, Auth zuletzt, Auth user-not-found toleriert. Dauerhafter completed-Tombstone. Statusabfrage mit geheimem Schlüssel ohne Auth, Ergebnis completed/pending/unknown. SHA-256 des Status-Keys serverseitig, kanonischer 43-Zeichen Base64url-Key. Scheduler täglich 03:00 Europe/Berlin, 25 Wiederaufnahmen, rotierende Cursor, nextRetryAt, Backoff 1h bis 7d. Manuelle Wiederaufnahme kann Backoff bewusst umgehen. Lease-Owner bei Statusupdate geprüft; tatsächliche Datenlöschung nicht an jedem Einzelschritt owner-geprüft, Timeout/Lease reduzieren Risiko. Kein bestätigter neuer Fehler daraus. Backend-Details und Aufbewahrung in Teil 3.

## 4. Abgeschlossene Kontolösch-Schritte
- 1: StorageService UID-spezifische Backup-Bereinigung. 2: AppState Sperre/DI, 10 Tests, 56 kombinierte Flutter-Tests am 27.11. 3.1/3.2: Regeln/Emulator, 68 Flutter +38 Backend +25 Emulator am 30.11.
- 3.3: AccountDeletionService, Dependencies, GoogleAuthService, LoginPage und Tests. Reauth Passwort/Google Web Popup/Android GoogleSignIn, UID prüfen, Token erneuern. Journal vor Submit, Statusprüfung, bestätigte Löschung, Signout, lokaler Reset, cleaned und Journal löschen. 10 neue Tests, 78 kombiniert.
- 3.4: RecoveryService, Dependencies, RecoveryPage, StartupGate, main.dart, Tests. Recovery vor AppState-Erstellung; 88 kombiniert. Unklarer Status darf nicht als definitive Löschung oder Fehler gelten.
- 3.5: JournalLock native und Web Locks API, SharedPreferencesAsync; Fail closed ohne Web Locks. Native Future-Tail nach letzter Operation zurücksetzen (verhinderte Test-Zonen-Hänger). Journal enthält UID, Status-Key, Zeit, Phase, Version; kein Passwort. Phasen prepared/submitted/confirmed/cleaned. Wiederaufnahme nur ursprüngliche UID und Key, bei Bedarf erneute Auth. UI für pending/unknown, 10 Recovery-Widget-Tests. StartupGate-Integration 8 Tests, 112 Flutter kombiniert. Praktische Cross-Tab-Tests 7/7: gemeinsamer Journalstand, zweiter Prepare blockiert, falscher Key blockiert, konkurrierende Locks warten, Tab-Schließen gibt Lock frei, Neustart erhält Journal, fehlende Web Locks blockieren Änderungen. Isolierter Test tools/account_deletion_browser/main.dart mit separatem Prefs-Präfix, kein Firebase, Testjournal am Ende zurückgesetzt. 3.5.16: sechs zusätzliche echte Emulator-Recovery-Tests (Teillöschung, Auth fehlt, aktive Lease, alter Owner, verlorene Antwort, Backoff); ESLint korrigiert. 3.5.17 Regression 112 Flutter, 61 Backend, 24 Rules, 7 Lösch-Emulator, 7 Browser historisch =211.
- 4.1: AppState retireForAccountDeletionRecovery() sperrt endgültig, beendet Auth-Subscription, wartet _pendingSave und _activeSyncCompletion, Generation erhöht. TransitionService idle/retiring/ready/failed, gemeinsame Future, fail closed. StartupGate stellt AccountDeletionRecoveryHandoff per Provider bereit, entfernt normale UI vor Disposal, wartet endOfFrame, nutzt bestehende Recovery und erzeugt erst bei Freigabe neuen AppState. Tests für Wiederholung und Entfernung während Retirement. 125 Flutter, Web-Build erfolgreich, 224 fortgeschrieben.
- 4.2: AccountDeletionController (ChangeNotifier) und 11 Tests. Phasen idle/submitting/handingOff/completed/recovery/blocked. Fehler authentication/cancelled/sessionChanged/unavailable/recoveryRequired. Bestätigung und verfügbare Auth-Methode, UID- und Journalprüfung, synchroner Schutz gegen Doppel-Submit. Nur bekannte Auth-Fehler bei leerem Journal und gleicher UID zurück zu idle; sonst sicherer Handoff. Passwort nicht als Controller-Feld gespeichert. Completed bedeutet Service-Ergebnis; Handoff allein ist keine Löschbestätigung. Analyzer-Korrektur abgeschlossen.
- 4.3: fünf modulare Widgets (Information, Premium-Hinweis, Auth, Bestätigung, Fortschritt). Passwort verdeckt, keine Vorschläge/Autokorrektur/personalisiertes Lernen, Löschen bei Methodenwechsel, Semantik und Theme.
- 4.4: delete_account_page.dart kombiniert Widgets/Controller, Auth-Auswahl, Passwort vor Anfrage leeren, PopScope, Fortschritt/Fehler, max. Breite 640. Settings noch nicht verbunden.
- 4.5: 29 neue accountDeletion-Lokalisierungsschlüssel je DE/EN, generierte Dateien aktualisiert. Hinweise zu unwiderruflicher Löschung, Inventar/Spulen/Druckaufträgen, verbleibenden Kauf-/Zahlungsdaten, aggregierten Statistiken, Lösch-Nachweisen und nicht zuordenbaren alten Gastdaten. Abo separat kündigen. Recovery-Seite bereits bilingual. 136 Flutter-Tests und Web-Release-Build erfolgreich. Keine neuen Page-Widget-Tests in 4.5.

## 5. Dateimanifest des neuen Commits
- `functions/account_deletion_recovery.emulator.spec.js`
- `lib/auth/controllers/account_deletion_controller.dart`
- `lib/auth/pages/account_deletion_recovery_page.dart`
- `lib/auth/pages/delete_account_page.dart`
- `lib/auth/pages/login_page.dart`
- `lib/auth/services/account_deletion_transition_service.dart`
- `lib/auth/services/google_auth_service.dart`
- `lib/auth/widgets/account_deletion/deletion_authentication_section.dart`
- `lib/auth/widgets/account_deletion/deletion_confirmation_section.dart`
- `lib/auth/widgets/account_deletion/deletion_information_card.dart`
- `lib/auth/widgets/account_deletion/deletion_progress_section.dart`
- `lib/auth/widgets/account_deletion/deletion_subscription_notice.dart`
- `lib/auth/widgets/account_deletion_startup_dependencies.dart`
- `lib/auth/widgets/account_deletion_startup_gate.dart`
- `lib/l10n/app_de.arb`
- `lib/l10n/app_en.arb`
- `lib/l10n/app_localizations.dart`
- `lib/l10n/app_localizations_de.dart`
- `lib/l10n/app_localizations_en.dart`
- `lib/main.dart`
- `lib/services/account_deletion_dependencies.dart`
- `lib/services/account_deletion_lock/journal_lock.dart`
- `lib/services/account_deletion_lock/journal_lock_native.dart`
- `lib/services/account_deletion_lock/journal_lock_web.dart`
- `lib/services/account_deletion_reauthentication.dart`
- `lib/services/account_deletion_recovery_dependencies.dart`
- `lib/services/account_deletion_recovery_service.dart`
- `lib/services/account_deletion_service.dart`
- `lib/services/account_deletion_status_service.dart`
- `lib/state/app_state.dart`
- `test/auth/account_deletion_controller_test.dart`
- `test/auth/account_deletion_recovery_page_test.dart`
- `test/auth/account_deletion_startup_gate_test.dart`
- `test/auth/account_deletion_transition_service_test.dart`
- `test/services/account_deletion_recovery_test.dart`
- `test/services/account_deletion_service_test.dart`
- `test/services/account_deletion_status_service_test.dart`
- `test/state/app_state_test.dart`
- `tools/account_deletion_browser/main.dart`

## 6. Testnachweis (keine neue Testausführung in dieser Übergabe)
| Bereich | Anzahl | Stand |
|---|---:|---|
| Flutter services/state/auth | 136 | nach 4.5 erneut ausgeführt, bestanden |
| Top-level Backend non-emulator | 61 | 3.5.17 bestanden, fortgeschrieben |
| Firestore Rules | 24 | 3.5.17 bestanden, fortgeschrieben |
| Account deletion Emulator | 7 | 3.5.17 bestanden, fortgeschrieben |
| Praktische Browser-Journaltests | 7 | 3.5.15 bestanden, fortgeschrieben |
| Summe | 235 | 228 automatisierte + 7 praktische, nicht alle gleichzeitig erneut ausgeführt |
Analyzer: 0 Fehler/0 Warnungen, vier bekannte Infos use_null_aware_elements in storage_service.dart (232,433,434,435). Web-Release-Build nach 4.5 59,2s, WASM dry run erfolgreich (kein echter WASM-Build). Android-Build, vollständige E2E und verschachtelte Monitoring-V2-Suites nicht durch diese Summe abgedeckt.

Reproduzierbare Befehle (einzeln, Ergebnis abwarten):
```bash
cd ~/filament_manager && flutter analyze --no-fatal-infos
cd ~/filament_manager && flutter test test/services test/state test/auth
cd ~/filament_manager && flutter build web --release
cd ~/filament_manager && node --test functions/account_deletion_contract.spec.js functions/account_deletion.integration.spec.js functions/account_deletion_lock.spec.js functions/account_deletion.resume.spec.js functions/account_deletion_webhook_race.spec.js functions/aggregate.spec.js functions/integration_contract.spec.js functions/paddle_webhook_processor.spec.js functions/security_contract.spec.js
cd ~/filament_manager && firebase emulators:exec --config firebase.emulator.json --project demo-filalog-deletion --only auth,firestore "node --test functions/firestore_rules.spec.js"
cd ~/filament_manager && firebase emulators:exec --config firebase.emulator.json --project demo-filalog-deletion --only auth,firestore "node --test --test-concurrency=1 functions/account_deletion.emulator.spec.js functions/account_deletion_recovery.emulator.spec.js"
```
Emulator demo project, Auth 9099, Firestore 8080, UI disabled. Erwartete permission-denied Logs in negativen Rules-Tests sind kein Testfehler. Keine produktiven Testkonten für destruktive Emulator-Tests verwenden.

## 8. Danach: Zahlungs- und Monitoring-Prüfungen
Paddle: historische Tests bis Schritt120 55/55 (17 Übersicht,17 Tracking,10 Serverevents,11 Beträge). recordPaddlePurchase Pflicht id/subscriptionId, positiver Betrag, Live-only Monitoring. Offene Prüfpunkte: activatePaddleYearlyPremium vor Kaufaufzeichnung; PROCESSING-Webhook bei paralleler Zustellung mit 200; transaction.completed ohne UID; Checkout-Referenz vor Abschluss verbraucht. Keine dieser historischen Beobachtungen als bereits korrigiert ausgeben. Aktuellen Code zuerst prüfen, idempotente Wiederholung und Lock-Rennen testen. Google Play: Verifikation, Zuordnung, Abo-Lifecycle, Rückerstattung, Löschung und Wiederherstellung prüfen. Monitoring V2 disabled, keine Aktivierung ohne Freigabe; Admin-Zahlen und Kosten prüfen, verschachtelte Tests ausführen. Anschließend Rechtstexte und Release.

## Quellenanhang
Die zwei zuletzt übermittelten Terminal-Quelltextausgaben sind separat im ZIP enthalten. Sie sind Referenz, keine zu installierenden Dateien.
