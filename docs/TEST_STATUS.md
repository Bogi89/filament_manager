# FilaLog – Prüfstatus
Stand: 22.12.2026 | 1135 fortgeschriebene Prüfungen (1011 automatisiert/technisch + 124 praktisch) | Schritte 11.8 bis 11.9.1 bestätigt | Sicherungszähler 4/4 | Dokumentationsübernahme, Git-/Speicherprüfung und Gesamtsicherung vor 11.10 offen

## Historischer Abschlussstand Schritt 6 (09.12.2026)
- 6.5 abgeschlossen: zwei sequenzielle Web-Integrationstests, gleicher Browserkontext und Origin, neuer Tab/frischer App-Runtime. Persistenter Profilmarker, leerer Gastbestand, erneute Registrierung derselben E-Mail, neue UID, Trial-Erhalt, Emulator-Verifizierung, leerer Bestand und keine alten UID-Backups geprüft. Beide Läufe erfolgreich, Exit 0. Kein vollständiger Browserprozess-Neustart, keine echte E-Mail-Zustellung.
- Änderungen in 6.5: tools/filalog_emulator/run_integration_test.js, integration_test/account_deletion_test.dart, integration_test/account_restart_registration_test.dart. Explizites Chromium-Profil und Wiederverwendung des alten Tabs verursachten Testinfrastrukturfehler; neuer Tab und Prozessbereinigung erfolgreich. Keine produktive App-Datei in 6.5 geändert. Nachlauf: keine Chrome/Chromium/ChromeDriver-Prozesse, /dev/shm 64 MB frei.
- 6.6 abgeschlossen im vereinbarten Prüfumfang: sechs Recovery-Emulatortests und 92 Flutter-Tests erneut bestanden; keine Dateiänderungen. Expired/Unverified über bestehende automatisierte Abdeckung, keine zusätzliche praktische Google-Reauth, tatsächliche HTTP-Unterbrechung oder zeitgesteuerte Scheduler-Ausführung nachgewiesen.
- 6.7.1–6.7.6 abgeschlossen: Flutter 293, Backend 152, Firestore-Regeln 24, Lösch-/Recovery-Emulator 7 (1+6), zusammen 476/476. Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos. Web Release 57,8 s erfolgreich, WASM dry run erfolgreich. Kein echter WASM- oder Android-Build.
- 509 ist fortgeschriebener Prüfstand, kein einzelner Testlauf. Wiederholungen nicht erneut addiert. Letzte bestätigte Sicherung 508; neue Sicherung und Git-Abgleich noch offen. Monitoring V2 im Entwicklungsstand disabled; Live-Konfiguration nicht verifiziert. Kein Deployment.
- Nächste Schritte: 6.7.7 Dokumentationsübernahme, 6.7.8 TAR.GZ-Sicherung, 6.8 Git-Status/Commit/Push/Remote-Abgleich, 7 Google Play Billing, 8 Paddle, 9 Monitoring V2, 10 Rechtstexte, 11 Restfunktionen, 12 Releaseprüfungen, 13 Veröffentlichung. Nur Reihenfolge der Zahlungsarbeitspakete getauscht.

## Historische Abschlussregression Schritt 6 im Detail
| Prüfung | Ergebnis | Dauer |
|---|---|---|
| Flutter | 293/293 | 19 s |
| Backend | 152/152 | 584 ms |
| Firestore-Regeln | 24/24 | 5,14 s |
| Löschung/Recovery | 7/7 | 3,81 s |
| Summe | 476/476 | separate Läufe |
| Analyzer | 0 Fehler, 0 Warnungen, 4 Infos | 4,4 s |
| Web Release | build/web erstellt | 57,8 s |

Backend-Erstlauf enthielt irrtümlich firestore_rules.spec.js außerhalb des Emulators; Sicherheitsstopp, danach korrigierter Lauf ohne Fehler. Firestore PERMISSION_DENIED bei Negativtests erwartet. Emulatoren sauber beendet. Analyzer: lib/services/storage_service.dart 232:7, 433:7, 434:7, 435:7, use_null_aware_elements. Keine Änderung erforderlich für diesen Meilenstein.

## Historische Zählweise Schritt 6
293 Flutter + 152 Backend + 24 Regeln + 7 Lösch-Emulator + 23 technische Checks + 3 fortgeschriebene UI-Integrationsausführungen = 502; plus 7 historische praktische Prüfungen = 509. Die UI-Ausführungen sind nicht sämtlich unabhängige Testfälle. Die 476 Regressionstests und 98 Wiederholungen aus 6.6 erhöhen den fortgeschriebenen Stand nicht.

## Historisch noch offen (Schritt 6)
Android-Release und praktische Google-Reauth, tatsächlicher WASM-Build, echte HTTP-Unterbrechung, vollständiger Browserprozess-Neustart, zeitgesteuerte Scheduler-Ausführung, echte Provider-Zahlungen und Kündigungen, Live-Konfiguration, rechtliche Freigabe. Kein Produktionsdeployment. Keine automatische Freigabe durch diesen Prüfstatus.

## Aktueller Prüfstand Schritt 7
- 7.2: 8 neue Backendtests, danach 9; vollständige Backendregression 160/160 und 161/161. Ein anfänglicher Lauf enthielt Emulator-only-Dateien außerhalb der Demo-Umgebung; Sicherheitsabbruch, korrigierter Lauf erfolgreich.
- 7.3–7.7: vier Session-Guard-Tests; Flutter gesamt 297/297. Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos (storage_service.dart 232/433/434/435).
- 7.8–7.9: 14/14 Modultests, Backendregression 166/166; 527 fortgeschriebene Prüfungen. Sicherung 82 MiB, GZIP/TAR und byteidentische Projektkopie bestätigt.
- 7.10: zwei zusätzliche RTDN-Löschtests, Modul 16/16, 529 fortgeschrieben. Bestehende zwei Abo-Hinweis-Widgettests erneut erfolgreich, nicht erneut gezählt.
- 7.11: erster AAB-Build wegen vollem Home-Dateisystem fehlgeschlagen. Flutter clean und Auslagerung von acht alten Sicherungen auf PC; 4,3 GiB frei vor erneutem Build, 1,2 GiB danach. .emu unverändert. NDK 28.2, Build-Tools 35, Platform 34 und CMake 3.22.1 automatisch installiert. Zweiter AAB-Build 258,2 s erfolgreich, 95,9 MB (92 MiB), Datei vorhanden. Kotlin-Plugin-/NDK-/Deprecated-API-Hinweise nicht blockierend. Keine manuelle Migration oder Paketupgrades. AAB nicht hochgeladen; Signatur, 16-KB-Kompatibilität und Geräteverhalten nicht separat verifiziert.
- Zählung: 509 + 16 neue Backendtests + 4 neue Fluttertests + 1 erfolgreicher Android-Build = 530 (522 automatisiert/technisch, 8 praktisch nach bisheriger Konvention). Keine Addition wiederholter Regressionen. Letzte vollständige Backendregression 166, erwarteter nächster Lauf 168; noch nicht als bestanden zählen.
- Modultests verwenden simulierte Firestore-/Google-API-Abhängigkeiten; keine echten Play-Käufe, RTDN-Zustellungen, Transaktionskonflikte oder vollständige Android-Service-Integration nachgewiesen. Details und offene Fälle siehe GOOGLE_PLAY_BILLING.md.
- Schritt 7.13: Abschlussregression und Sicherung offen. Monitoring V2 disabled laut Entwicklungsstand, keine Live-Prüfung, kein Deployment. Letzter bestätigter Git-Checkpoint 152b6dd9a9203c201ee8cf6e58c037db6f6d6b79 (Schritt 6.8).


## Fortschreibung 14.12.2026 – Abschluss Schritt 7 und Schritt 8 bis 8.13
Schritt 7.13 nach dem historischen Abschnitt oben: Backend 168/168, Flutter 297/297, Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos, Web Release 57,4 s, WASM dry run (kein tatsächlicher WASM-Build). Sicherung 530 vom 09.12. GZIP/TAR/cmp bestätigt. Praktische Play-Käufe verbindlich in Schritt 12.

| Schritt | Nachweis laut übermittelten Terminalausgaben bzw. Browserprüfung | Zuwachs | Kumulativ |
|---|---|---:|---:|
| 7 Abschluss | Fortgeschriebener Ausgangswert | 0 | 530 |
| 8.2 | Processor 12/12 | 3 | 533 |
| 8.6.4a | Processor und Signatur 20/20 | 8 | 541 |
| 8.6.4b | Processor und Signatur 23/23 | 3 | 544 |
| 8.6.4c | PremiumEntitlement 7/7 | 7 | 551 |
| 8.3.8 | Checkout-State 8/8 | 8 | 559 |
| 8.7 | Processor 17/17 | 1 | 560 |
| 8.8 | Processor 18/18 | 1 | 561 |
| 8.8 | TimedAccessWatch 2/2 nach Korrektur der Testzeitsteuerung | 2 | 563 |
| 8.9 | Processor und Refund-Übersicht 26/26 | 8 | 571 |
| 8.11.8 | HTTP/Chromium-DOM, englisches lang-Attribut und Links | 1 | 572 |
| 8.11.9 | Öffentliche Paddle-Portal-Anmeldeseite im Browser | 1 | 573 |

8.3 Flutter auth/services 283/283; 8.11 Flutter auth/services 300/300; Wiederholungen nicht zusätzlich gezählt. Letzter Analyzer 14.12.: 0 Fehler/0 Warnungen, 4 bekannte Infos storage_service.dart 232/433/434/435. fake_async 1.3.3 als direkte Dev-Abhängigkeit übernommen; vorher zwei hängende Timer-Testläufe, korrigierter Lauf 2/2. Chromium HarfBuzz-/Fontfehler aus Testumgebung; DOM-Prüfung ist kein visueller Layoutnachweis. HTTP 200 und beide Sprachparameter liefern HTML; englisches lang-Attribut bestätigt, tatsächliche Sichtbarkeit/Sprachwechsel per Klick nicht separat nachgewiesen. Portal zeigt E-Mail-Anmeldung, kein tatsächlicher Login oder Kündigungsvorgang. Sandbox-Bestandsprüfung keine zusätzliche Testzählung.

573 = 563 automatisierte/technische und 10 praktische fortgeschriebene Prüfungen nach bisheriger Konvention, keine 573 unabhängigen Testfälle oder ein gemeinsamer Lauf. Letzte Sicherung 571 vom 11.12. (82 MB, GZIP/TAR/cmp bestätigt). Sicherungszähler vor Dokumentationsübernahme 1/4. Gesamtregression 8.15 noch offen. Keine neue Testausführung durch Erstellung dieser Dokumentation. Keine produktive Änderung, kein Git-Push, Monitoring V2 disabled laut Arbeitsstand. Aktueller Quellcode nicht Bestandteil des Dokumentationsarchivs; Nachweise aus bisherigen Nutzer-Terminalausgaben und Projektverlauf, keine erneute Quellcodeprüfung.

## Fortschreibung 14.12.2026 – Schritt 9.4.9
Ausgang 580; Google-Play-Monitoring-Paket: 57/57 gezielte Tests laut Nutzerterminal, davon vier neu. Gesamt 584 (574 automatisiert/technisch, 10 praktisch), Sicherungszähler 1/4 vor Übernahme dieser Dokumentation. Keine erneute Zählung der Regression. Monitoring disabled. Datenschutzprüfung 9.5: Quellcodeabgleich, keine Live-Konfiguration oder TTL-Ausführung nachgewiesen. Keine neuen Tests durch Dokumentationsänderung.

## Fortschreibung 15.12.2026 – Schritt 9.5 und 9.6 (historischer Stand)
- 9.5: Nutzerterminal bestätigt git diff --check und 59/59 gezielte Backendtests. Keine neuen Testfälle. Fortgeschriebener Prüfstand 584 (574 automatisiert/technisch, 10 praktisch), Sicherungszähler 2/4 vor diesem Paket, 3/4 erst nach erfolgreicher Übernahme und Prüfung.
- Firestore Standard, (default), eur3 (Europa Multi-Region), Google-verwaltete Verschlüsselung, Echtzeit aktiv. Löschschutz, PITR und geplante Datenbanksicherungen deaktiviert. Quellarchive ersetzen keine produktive Datensicherung; Schutzbedarf vor Release bewerten, keine Konfigurationsänderung vorgenommen.
- TTL-Richtlinie dedup / expiresAt / Offset 0 Sekunden laut Console vorhanden, Status „Wird bereitgestellt“. Ablauf nach 48 Stunden im Code; tatsächliche Löschung asynchron, nicht exakt nach 48 Stunden garantiert. Aktiven Status vor Rollout bestätigen; TTL gilt sammlungsgruppenweit. Keine tatsächliche Löschung nachgewiesen.
- Monitoring V2 bleibt im Entwicklungsstand disabled. Live-Regeln, App Check, IAM und TTL-Funktion vor Freigabe prüfen. Keine Aktivierung, kein Deployment, keine Git-Änderung.

9.6: Kostenbestandsaufnahme und Modell dokumentiert, keine neuen Tests. Nächster Schritt 9.7 vollständige Regression; Ergebnisse noch nicht vorliegend.

## Fortschreibung 15.12.2026 – Schritt 9.7 bis 9.7.6.5.6.8
Dieser Abschnitt hat Vorrang vor älteren Statusangaben. Nachweise beruhen auf den im Projektverlauf bestätigten Terminalausgaben und bisherigen Quellcodeanalysen; das aktuelle Archiv enthält nur Dokumentation. Keine erneute Quellcode- oder Live-Prüfung durch dieses Paket.
| Schritt | Bestätigter Nachweis | Neue Prüfungen | Kumulativ |
|---|---|---:|---:|
| 9.6 / 9.7.1–5 | Dokumentation, Regression 548/548 | 0 | 584 |
| 9.7.6.5.1 | Zeitstatistik 33/33 | 3 | 587 |
| 9.7.6.5.2 | Bestand 36/36 | 3 | 590 |
| 9.7.6.5.3 | Premium 39/39 | 3 | 593 |
| 9.7.6.5.4 | Kaufstatistik 42/42 | 3 | 596 |
| 9.7.6.5.5 | AppState/Spulen 37/37 nach Listen-Korrektur | 2 | 598 |
| 9.7.6.5.5.7 | Rechner-Widgettests 5/5 nach Korrektur | 5 | 603 |
| 9.7.6.5.5.8 | Flutter 326/326 | 0 | 603 |
| 9.7.6.5.6.3 | AppState/Services 120/120 | 0 | 603 |
| 9.7.6.5.6.4 | Lokale Bereinigung 4/4, Regression 124/124 | 4 | 607 |
| 9.7.6.5.6.5 | Backend 210/210 nach Vertragsregex-Korrektur | 0 | 607 |
| 9.7.6.5.6.6 | Admin-Duplikat entfernt, Integration 12/12 | 0 | 607 |
| 9.7.6.5.6.7 | Abschlussregression 571/571 | 0 | 607 |

Abschlussregression: Flutter 330/330 (57 s), Backend 210/210 (2,32 s), Firestore-Regeln 24/24 (4,99 s), Kontolöschung/Recovery 7/7 (3,92 s). Analyzer 0 Fehler, 0 Warnungen, vier bekannte Infos storage_service.dart 232/433/434/435. Beide Emulatorläufe demo-filalog-deletion mit firebase.emulator.json, auth/firestore, Exit 0, sauber beendet. Erwartete PERMISSION_DENIED bei Negativtests. 571 Ausführungen einschließlich doppelter Backend-Vertragstests; keine Addition zum fortgeschriebenen Stand 607 (597 technisch/10 praktisch).
Korrekturen: unveränderliche Listen aus Datenquellen in AppState kopiert; Rechner-Widgettests nach Material- und Finder-Korrektur bestanden, versehentlich falsch abgelegter Test in test/widgets verschoben; beide Backend-Vertragstests an neue Startreihenfolge angepasst (zunächst 208/210, danach 210/210). Globaler Diff-Check zuvor durch bestehende Leerzeichen web/premium/index.html Zeilen 187/265 blockiert; gezielte Diff-Checks bestanden, globale Bereinigung offen. Visuelle Material-/Dashboard-Prüfung und echte Provider-/Releaseprüfungen offen. Keine CLI-Aktualisierung trotz Update-Hinweis.

| Sicherung (15.12.2026, jeweils 82 MB, GZIP/TAR bestätigt) | SHA256 |
|---|---|
| FilaLog_FirebaseStudio_Monitoring_Schritt_9_7_6_5_1_587Tests_OK_2026-12-15.tar.gz | 33b3999e21fc6463249dcbd1a124c2007b137b47572888536b238fe8af09d73b |
| FilaLog_FirebaseStudio_Monitoring_Schritt_9_7_6_5_5_598Tests_OK_2026-12-15.tar.gz | d631d9635c149626bb35e4f2562ef5f03bd7747f0b48ed5e17b666a8768c5c61 |
| FilaLog_FirebaseStudio_Monitoring_Schritt_9_7_6_5_6_5_607Tests_OK_2026-12-15.tar.gz | cf2a3891931a107022bce18e0bb60c9c19e16d12d65a0ddc18e6ffe21949efa9 |

Letzte Sicherung 11:44; Projektordner, keine zusätzliche Kopie, keine produktive DB-Sicherung. Zähler 1/4 nach Admin-Dateilöschung, 2/4 erst nach bestätigter Dokumentationsübernahme. Keine neuen Tests durch dieses Paket. Speicher 1,6 GB frei (90 % belegt). Monitoring V2 disabled, Live-Zustand nicht verifiziert, kein Deployment.

## Fortschreibung 16.12.2026 – Schritt 9.8
Dieser Abschnitt hat Vorrang vor früheren Status- und Planangaben. Grundlage sind die bestätigten Terminalausgaben, Screenshots und dokumentierten Implementierungsschritte. Das aktuelle Archiv enthält ausschließlich Dokumentation; keine erneute Quellcode-, Live- oder Rechtsprüfung. Abschluss von 9.8 erst nach bestätigter Übernahme und Diff-Prüfung.

| Schritt | Nachweis | Neue Prüfungen | Kumulativ |
|---|---|---:|---:|
| 9.7.6.6.2.1 | Datenmodelle, 6/6 | 6 | 613 |
| 9.7.6.6.2.2 | Gemeinsame Widgets, 11/11 | 5 | 618 |
| 9.7.6.6.3 | Nutzerübersicht, 14/14 | 3 | 621 |
| 9.7.6.6.4 | Nutzungsentwicklung, 17/17 | 3 | 624 |
| 9.7.6.6.5 | Plattformen, 21/21 | 4 | 628 |
| 9.7.6.6.6 | Funktionen, 25/25 | 4 | 632 |
| 9.7.6.6.7 | Bestand, 29/29 | 4 | 636 |
| 9.7.6.6.8 | Premium, 33/33 | 4 | 640 |
| 9.7.6.6.9 | Finanzen, 38/38 | 5 | 645 |
| 9.7.6.6.10 | Integration, 41/41 | 3 | 648 |
| 9.7.6.7.2 | Deutsche Oberfläche, 43/43 | 2 | 650 |
| 9.7.6.7.3 | Deutsche Formate, 47/47 | 4 | 654 |
| 9.7.6.8.3.2 | Ereigniszähler, 50/50 | 3 | 657 |
| 9.7.6.8.3.3 | Datumsfilter, Backend 212/212 | 2 | 659 |
| 9.7.6.8.3.4 | Backend-/Flutter-Vertrag, Backend 1/1 gezielt, Admin 52/52 | 3 | 662 |
| 9.7.6.8.5.4 | Aufklappbare Bereiche, Admin 55/55 | 3 | 665 |
| 9.7.6.8.5 | Sieben praktische Prüfbereiche | 7 | 672 |

### Regressionen und praktische Nachweise
- Flutter-Gesamtregression 377/377 vor späteren Vertrags- und UI-Ergänzungen; Backend zunächst 210/210, nach Datumsfilter 212/212, nach Vertrag 213/213. Abschließende Sicherheitsregression 244/244 (213 Backend + 24 Regeln + 7 Löschung/Recovery), einschließlich wiederholter Vertragstests. Emulatorprojekt demo-filalog-deletion, Exit 0, sauber beendet; erwartete PERMISSION_DENIED. Kein neuer vollständiger Flutter-Gesamtlauf nach letzter UI-Änderung; zuletzt Admin 55/55 und Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos (storage_service.dart 232/433/434/435).
- Korrekturen bei Dart-Modellsyntax und Dashboard-Integration vor erfolgreichen Tests; deutsche Beschriftungen App-Wiederaufnahmen heute/gesamt generiert und Gesamtbeschriftung visuell bestätigt. Gezielt git diff --check erfolgreich.
- Sieben praktische Prüfbereiche: Desktop hell (Screenshots), Desktop dunkel (Nutzerbestätigung vor Aufklappänderung), aufklappbare Hauptbereiche, mobile Simulation 390 px, Bedienung/Zeitraumwechsel (sechs Nutzerbestätigungen), Leer-/Fehler-/Deaktivierungszustände (fehlende Kennzahlen in sichtbaren ersten zwei Bereichen geprüft), sprachlicher Feinschliff. Keine echte Android-Prüfung; Standard-Vorschau-Themes statt endgültiger App-Farben. Keine Addition wiederholter Tests. Gesamt 655 technisch + 17 praktisch = 672; kein einzelner Testlauf.

### Weitere bestätigte Sicherungen
| Archiv (je 82 MB, GZIP/TAR bestätigt) | SHA256 |
|---|---|
| FilaLog_FirebaseStudio_Monitoring_Schritt_9_7_6_6_2_2_618Tests_OK_2026-12-15.tar.gz | 25d5830eea2bf233cebe5976a1434721a349e4260dd1aae3f86b4bbdb7b8e8b3 |
| FilaLog_FirebaseStudio_Monitoring_Schritt_9_7_6_6_6_632Tests_OK_2026-12-15.tar.gz | e7f536b45ada044f230873135a7a99e69d3d8c5aa2173d55904f7d93cd43d6ff |
| FilaLog_FirebaseStudio_Monitoring_Schritt_9_7_6_6_10_648Tests_OK_2026-12-16.tar.gz | dd172bf711fbea62f2963bd997e786740a8432c898e44664295a697bb3ca9ea6 |
| FilaLog_FirebaseStudio_Monitoring_Schritt_9_7_6_8_3_3_659Tests_OK_2026-12-16.tar.gz | 4608eaa23e5beb71d08e91535d48b141bb5b3c941bd7156083c96f1b4757cff6 |
| FilaLog_FirebaseStudio_Monitoring_Schritt_9_7_6_8_5_672Tests_OK_2026-12-16.tar.gz | 81fc510286b14b53bf2eeba757caa28df906889f0b3deab8d2dd157c6a53cd07 |

Letzte Sicherung im Projektordner, Zeitstempel 16.12.2026 10:09 laut ls. Zähler 0/4, nach Dokumentationsübernahme 1/4. Keine neuen Tests durch Dokumentationspaket.

### Freigabevorbehalte
Monitoring V2 bleibt im Entwicklungsquellcode disabled. Keine Aktivierung, kein Deployment, keine Git-, SDK- oder CLI-Änderung. Vor Freigabe produktive Functions, Regeln, IAM/App Check, TTL-Status (dedup/expiresAt, 48 Stunden im Code, asynchrone Löschung), Budgetprojekt und tatsächliche Kosten prüfen. Echte Play-/Paddle-Käufe, Erstattungen und Statistikzuordnung, reguläre App-Integration einschließlich Theme und echtes Android-Gerät in Schritt 12 prüfen. Rechtsgrundlagen, Informationspflichten, Aufbewahrung, Altbestände und Dienstleister in Schritt 10 klären. Keine produktiven Altbestände gelöscht. Quellarchive sind keine Datenbanksicherungen. Globaler Diff-Check wegen historischer Leerzeichen in web/premium/index.html noch zu bereinigen; gezielte Prüfungen bestanden. Speicher zuletzt 1,1 GB frei, 93 % belegt; vor Builds prüfen, keine Sicherungen ohne Zustimmung löschen.

## Historische Fortschreibung 17.12.2026 – Abschluss Monitoring und bisherige Rechtstexte

Dieser Abschnitt und die aktuelle Stand-Zeile haben Vorrang vor früheren historischen Planungen, Prüfzahlen und offenen Statusangaben. Grundlage: am 16.12. bestätigte Übernahme der Monitoring-Abschlussdokumentation, Nutzer-Terminalausgaben und praktische Bestätigungen vom 16.–17.12. Keine vollständige neue Quellcode-, Live- oder Rechtsprüfung durch diese Dokumentation. Falls die drei Dokumente seit 16.12. manuell geändert wurden, vor Übernahme mit aktuellen Originalen zusammenführen.

Schritt 9.8 ist nach Übernahme/Diff-Prüfung abgeschlossen. Monitoring V2 bleibt im Entwicklungsquellcode disabled. Technische Arbeiten zu Kontolöschung, Play, Paddle und Monitoring nicht ohne konkreten neuen Fehler erneut aufrollen. Reale Provider-/Releaseprüfungen in Schritt 12. Keine neue Git-Sicherung, Live-Aktivierung, Provideränderung, SDK-/CLI- oder Deployment-Änderung bestätigt.

Schritt 10.1 Bestandsaufnahme abgeschlossen. 10.2 Impressum DE/EN technisch überarbeitet; Umsatzsteuer-ID/Wirtschafts-ID nach Originalunterlagen und einschlägige Kontaktpflichten noch klären. Der Nutzer möchte private Telefonnummer nicht veröffentlichen, soweit rechtlich zulässig. Keine Rechtsfreigabe. 10.3 Urheberrecht DE/EN überarbeitet. 10.4 Bildnachweise, Quellen/Lizenzen und Google-Anmeldung im geprüften Umfang abgeschlossen. Nächster fachlicher Schritt **10.5 Haftungshinweise**. Danach noch Verbraucherinformationen, Premium-/Abo-Bedingungen, Erstattung, Widerruf, Kündigungsanforderungen, AGB/Nutzungsbedingungen, Datenschutzerklärung, App/Web/Provider-Abgleich und rechtliche Abschlussprüfung; Detailnummerierung und Reihenfolge nach 10.5 abstimmen. Schritte 11 (Restfunktionen), 12 (Releaseprüfungen), 13 (Veröffentlichung) offen. Keine automatische rechtliche Freigabe durch technische Umsetzung.

Letzter tatsächlicher Flutter-Gesamtlauf 396/396 (01:27), Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos in storage_service.dart 232/433/434/435, Speicher /home 932 MB frei/94 % belegt. Letzter bestätigter Git-Checkpoint 152b6dd9a9203c201ee8cf6e58c037db6f6d6b79. Letzte bestätigte Quell-Sicherung 684 am 17.12., 82 MB, GZIP/TAR bestätigt, SHA256 8005059057ea04e6b0190fc20a724853a91dbd7922a3868c19551648c53fd195. Die zusätzliche Sicherung mit 700 Prüfungen ist zum Zeitpunkt der Erstellung noch ausstehend; nach bestätigter Übernahme dieses Dokumentationspakets Zähler 3/4, nach bestätigter neuer Gesamtsicherung 0/4. Quellarchive keine produktiven DB-Sicherungen.

### Aktuelle Fortschreibung der Prüfzahl
| Meilenstein | Technisch/automatisiert | Praktisch | Gesamt |
|---|---:|---:|---:|
| 9.8 Monitoring-Abschluss | 655 | 17 | 672 |
| 10.4 Sicherung Bildnachweise | 658 | 26 | 684 |
| 10.4.5 Quellgrafiken; 3/3 vorhandene Tests wiederholt | 658 | 26 | 684 |
| 10.4.6 acht neue Google-Tests (gezielt 11/11 inkl. 3 Wiederholungen) | 666 | 26 | 692 |
| visuelle Prüfung Flaggen, Google-Button, Kontoauswahl, Google Sans, DE/EN/Dark-Bildnachweise | 666 | 33 | 699 |
| Popup-Abbruch per X und Rückkehr zur Anmeldung bestätigt | 666 | 34 | 700 |

700 = fortgeschriebener Prüfstand nach bisheriger Konvention, nicht ein Testlauf. Die 396/396 Flutter-Regression addiert keine Wiederholungen. Letzte vollständige Backend-/Regel-/Löschregression bleibt 213/213 + 24/24 + 7/7 aus Schritt 9; keine erneute vollständige Backendregression durch Google-UI-Paket.
10.4.3: Bildnachweise zunächst 2 bestanden/1 Fehler (bool statt double? in PageStorage), getrennte Schlüssel in spoolman_license_notice.dart; danach 3/3 bestanden. 10.4.5: drei Asset-Hashes im Terminal verifiziert, 3/3 erneut grün. 10.4.6: vier Service-Tests (Erfolg/Parallelstart, fehlender Account, Cancel, Monitoring-Fehler) und vier Button-/Assettests (DE/Callback, EN/Dark, deaktiviert, lokales Bundle), plus bestehende 3; 11/11. Gezielt git diff --check erfolgreich. Praktische Web-Kontoauswahl und Rückkehr nach Abbruch, keine vollständige echte Google-Registrierung, kein nachgewiesener erfolgreicher Login oder Android-E2E. Registrierungspopup nicht separat eindeutig bildlich nachgewiesen. Vollständige Auth-Provider-Prüfung in 12. Keine neue Testausführung durch diese Dokumentation.

## Historische Fortschreibung 18.12.2026 – Rechtstexte 10.5 bis 10.8

Historischer Stand vor 10.9; für den aktuellen Zähler und Fortsetzungsauftrag gelten die Stand-Zeile und neueste Fortschreibung am Dokumentende. Grundlage: bestätigte 700er-Projektsicherung, übernommene vollständige Dateipakete, Nutzerterminal vom 17.–18.12.2026 und praktische Nutzerbestätigungen/Screenshots. Keine erneute Live-, Rechts- oder Gesamtregressionsprüfung durch dieses reine Dokumentationspaket. Falls seit der 700er-Sicherung eine dieser Dokumentationsdateien manuell geändert wurde, vor Übernahme mit der aktuellen vollständigen Originaldatei abgleichen.

**Bestätigter Ausgangspunkt:** Die drei Dokumente zum Abschluss 10.4 wurden am 17.12. übernommen und geprüft; die zuvor als ausstehend bezeichnete Zusatzsicherung wurde erfolgreich erstellt. Archiv: `FilaLog_FirebaseStudio_Recht_Schritt_10_4_Abgeschlossen_700Pruefungen_OK_2026-12-17.tar.gz`, 81 MB, GZIP- und TAR-Integrität bestätigt, SHA256 `b5f4ea0cafe5dd85f62f01570c813db8e6e3b4692aee897549d0e973b8f8b751`. Sicherungszähler danach 0/4. Die seinerzeit fällige 761er-Sicherung wurde inzwischen erfolgreich erstellt und bestätigt (Details in der aktuellen Fortschreibung). Sicherungszähler danach 0/4. Dokumentation und Korrekturen innerhalb 10.8 zählen nicht als weitere eigenständige Änderungspakete.

- 10.5 Haftungshinweise: DE/EN, sechs Karten mit elf Einträgen in der App; Mess-/Katalog-/Kalkulationsgrenzen, 3D-Druck-Sicherheit, Verfügbarkeit/Backups und externe Inhalte, gesetzliche Ansprüche ausdrücklich erhalten. Keine vertragliche Haftungsbeschränkung hinzugefügt. 4/4 neue Flutter-Tests, fünf praktische Prüfungen; 709 gesamt.
- 10.6 Verbraucherinformationen: DE/EN, sieben Karten mit 18 Einträgen; Anbieter/Verkäufer, Leistungsumfang und Testphase, technische Voraussetzungen, Tarife, Bestellung/Vertrag, Kündigung und Verbraucherrechte. Modulares ConsumerInformationLink-Widget unter dem Preisbereich der WelcomePage, vor Optionen in TrialExpiredPage und in PremiumSettingsCard, ohne Kauf oder Auth-Vorgang. Rechtliches-Eintrag blieb erhalten. 19/19 gezielte Flutter-Tests (7 neu, 12 wiederholt), acht praktische Prüfungen; 724 gesamt.
- 10.7 Premium & Abonnement: DE/EN in Flutter und öffentlicher HTML-Seite /premium; sechs Karten mit 18 Einträgen. Testphase, Preise, Kauf/Zuordnung, Wiederherstellung, Laufzeit, Kündigung, Rechte und Support. Bestehender Kündigungslink bleibt. 4/4 neue Flutter- und 5/5 neue Node-Web-Vertragstests; acht praktische Prüfungen (sechs App, zwei separate Webfassungen); 741 gesamt. Keine Preis- oder Kaufprozessänderung.
- 10.8 Rückerstattungsrichtlinie: DE/EN in Flutter und /refund; sieben Karten mit 15 Einträgen. Gesetzliche Ansprüche, freiwillige Erstattungsanfragen, Widerruf, Kündigung/anteilige Erstattung, Nichtbereitstellung/Mängel, Auswirkungen auf Premium und Support. Kein neuer freiwilliger bedingungsloser Geld-zurück-Anspruch; bereits wirksam vereinbarte günstigere Bedingungen und gesetzliche Ansprüche bleiben erhalten. 4/4 neue Flutter- und 5/5 neue Node-Web-Tests, beide statischen Webfassungen praktisch bestätigt (752 gesamt vor Navigationstests).
- 10.8.1 Navigationskorrektur: SettingsPage erhielt zwischen Premium & Abonnement und Widerrufsbelehrung den modularen RefundPolicyLink. Vorhandene /refund-Route und Rechtstexte unverändert. Deutscher Navigationstest scheiterte zunächst an WidgetTester.pageBack (englischer Tooltip), englischer Test bestand. Nur Testdatei korrigiert, tatsächlichen Material-BackButton innerhalb AppBar unabhängig von Sprache angetippt, Rückkehr zur Karte geprüft. 2/2 am 18.12. erfolgreich, danach 754 gesamt. Screenshot und Nutzerbestätigung: Menüeintrag, DE, EN, hell, dunkel, Scrollen, Lesbarkeit, Hin-/Rücknavigation insgesamt sieben praktische Prüfbereiche, Navigation als ein Bereich gezählt. Schlussstand 761 (697 technisch + 64 praktisch). Keine realen Refunds, Kündigungen oder Käufe ausgelöst.

Letzter Analyzer 18.12.: 0 Fehler/0 Warnungen/4 bekannte Infos (storage_service.dart 232/433/434/435); gezielte Diff-Checks erfolgreich, zuletzt 866 MB auf /home frei (94 % belegt). Letzte tatsächlich ausgeführte Flutter-Gesamtregression unverändert 396/396 aus 10.4; seitdem 21 zusätzliche Flutter-Fälle und zehn neue Node-Web-Vertragstests gezielt bestanden, kein neuer vollständiger Gesamtlauf. Letzte bestätigte Backend-/Regel-/Löschregression weiterhin 213/213 + 24/24 + 7/7. Keine Addition wiederholter Ausführungen. Monitoring V2 bleibt disabled im Entwicklungsstand; keine neue Git-Änderung, Live-Konfigurationsprüfung, SDK-/CLI-/Paketaktualisierung, Aktivierung oder Deployment.

### Freigabevorbehalte und noch offene Rechtsfragen

Die Rechtstexte sind technisch umgesetzt und praktisch geprüft, aber keine abschließende anwaltliche Rechtsfreigabe. Bereits dokumentierte offene Punkte bleiben erhalten: Anbieter-/Impressumsdaten einschließlich ggf. erforderlicher Telefonnummer und Steuer-/Wirtschafts-ID verifizieren; der Nutzer möchte seine private Telefonnummer nicht veröffentlichen, soweit rechtlich zulässig. Keine Ausnahme oder nicht vorhandene Nummer behaupten. FilaLog-Anbieterrolle insbesondere bei unentgeltlichen Verträgen gegen personenbezogene Daten gesondert beurteilen. Reale Checkout-Informationen, Gesamtpreise, Bestellschaltfläche, Vertragsbedingungen, Bestätigung auf dauerhaftem Datenträger, Verkäuferkontakte und gesetzliche Rechte für beide Anbieter prüfen. Haftungsbeschränkung nur nach Prüfung bei AGB; keine pauschalen Rechtsausschlüsse. Öffentliche Erreichbarkeit, Vorvertraglichkeit, Rechtsseitenlinks und barrierearme Darstellung im Gesamtabgleich prüfen.

Die im Arbeitsschritt 10.7 dokumentierte Frage der deutschen Jahresabonnements bleibt offen: Abrechnungsperiode und rechtliche Vertragsbindung unterscheiden. § 309 Nr. 9 BGB und anwendbares Recht auf konkrete Vertragsstruktur prüfen. Google Play beschreibt für berechtigte Nutzer in Deutschland bei Käufen ab 01.03.2022, Abrechnungsintervall > 1 Monat und nach Ablauf der Erstlaufzeit eine sofortige Kündigung mit anteiliger Erstattung; tatsächlicher Ablauf in FilaLog erst in 12. Paddle laut Käuferbedingungen regulär zum Periodenende; kundeninitiierte frühere Beendigung und ggf. anteilige Erstattung deutscher Jahresabos nach Erstlaufzeit nicht bestätigt. Vor Release schriftlich bei Paddle klären (Portal oder verbindlicher Supportweg, Erstattung und Webhook-Status), keine echte Anfrage oder technische Änderung vorgenommen.

10.9: Widerrufsbelehrung und seit 2026 relevante elektronische Widerrufsfunktion gesondert prüfen; konkreten Dienst einschließlich Cloud-Speicherung, Vertrags-/Verkäuferrollen, Fristbeginn, Voraussetzungen des Leistungsbeginns, Wertersatz, tatsächliche Checkout-Belehrung und Bestätigung betrachten. Paddle Refund Policy vom 31.03.2026, Abschnitt 3.1.1, beschreibt einen Online-Widerruf im Kundenportal für berechtigte EU-Transaktionen. Konkrete Verfügbarkeit und Verantwortlichkeit für FilaLog, Zugänglichkeit ohne aktives FilaLog-Konto, Vertragsbestätigung und erforderliche Nutzerführung sind offen. Keine vollständige Funktion allein aus Anbietertext ableiten. Widerruf nicht mit Kündigung oder freiwilligem Refund gleichsetzen. Keine automatisierte echte Transaktion auslösen. Datenschutz als letzter umfangreicher Rechtstext (10.12).


### Fortschreibung der Prüfzählung (keine Wiederholungen addieren)

| Meilenstein | Technisch/automatisiert | Praktisch | Gesamt | Sicherungszähler |
|---|---:|---:|---:|---|
| 10.4, bestätigte Sicherung | 666 | 34 | 700 | 0/4 |
| 10.5 Haftung | 670 | 39 | 709 | 1/4 |
| 10.6 Verbraucherinformationen | 677 | 47 | 724 | 2/4 |
| 10.7 Premium, 9 neue technische Tests | 686 | 47 | 733 | 3/4 |
| 10.7 App + separate Webseite DE/EN | 686 | 55 | 741 | 3/4 |
| 10.8 Refund, 9 neue technische Tests | 695 | 55 | 750 | 3/4 |
| 10.8 separate Webseite DE/EN | 695 | 57 | 752 | 3/4 |
| 10.8.1 Navigation, korrigierter Lauf 2/2 | 697 | 57 | 754 | 3/4 |
| 10.8.1 App-Sichtprüfung einschließlich Navigation | 697 | 64 | 761 | 4/4 |

**Bilanz:** +31 neue technische (21 Flutter + 10 Node) und +30 praktische Prüfungen seit 700. Keine neuen Prüfungsfälle durch die reine Dokumentationsübernahme oder Archivprüfung. Alle folgenden gezielten Tests im Nutzerterminal erfolgreich bestätigt:

| Testdatei bzw. gezielter Lauf | Ergebnis | Neue Prüfungen |
|---|---:|---:|
| test/legal/liability_page_test.dart | 4/4 | 4 |
| test/legal/consumer_information_page_test.dart und test/auth/trial_expired_page_test.dart | 19/19 | 7 |
| test/legal/premium_page_test.dart | 4/4 | 4 |
| test/legal/premium_web_contract.test.cjs | 5/5 | 5 |
| test/legal/refund_policy_page_test.dart | 4/4 | 4 |
| test/legal/refund_web_contract.test.cjs | 5/5 | 5 |
| test/legal/refund_settings_navigation_test.dart (korrigiert) | 2/2 | 2 |

Die einmalig fehlgeschlagene deutsche Rücknavigation und bereits erfolgreiche englische Teilprüfung zählen nicht zusätzlich. Web-Vertragstests prüfen identischen ARB-/HTML-Inhalt einschließlich Rechtsseitenlinks in DE/EN, Sprachparameter/Speicher/Sprachwechsel und blockierten Speicher. Relative Navigation im produktiven Hosting, realer Kaufdialog, Rückerstattung, Kündigung und Widerruf sind damit nicht end-to-end geprüft. Praxis in Entwicklungsvorschau und lokalen HTML-Dateien, kein tatsächlicher Android-Geräte-/Store-Test. Für die spätere vollständige Flutter-Regression rechnerisch 417 Fälle aus 396 + 21 neuen Fällen, sofern keine weiteren Änderungen; nicht als tatsächliches Testergebnis behandeln. Nächste vollständige Rechtsregression nach 10.13 in 10.14.

Historisch fällige 761er-Sicherung inzwischen nach Dokumentationsübernahme mit GZIP-/TAR-Prüfung und SHA256 bestätigt; keine Kopie eines neuen Archivs zusätzlich unter /home und Projektverzeichnis erforderlich. Vorhandene Sicherungen ohne ausdrückliche Zustimmung nicht löschen.

## Historische Fortschreibung 18.12.2026 – Widerruf 10.9.1 bis 10.9.3.2 (Stand 844)

Dieser Abschnitt dokumentiert den historischen Zwischenstand 844. Die aktuelle Stand-Zeile und die spätere Fortschreibung 10.9.3.3 bis 10.9.3.6 haben Vorrang. Grundlage sind die bis 844 tatsächlich übernommenen vollständigen Dateipakete, die Nutzer-Terminalausgaben vom 18.12.2026 und die praktischen Nutzerbestätigungen/Screenshots. Die vier Pakete 10.9.1, 10.9.2, 10.9.3.1 und 10.9.3.2 wurden übernommen und im vereinbarten Umfang geprüft. Keine neue Gesamtregression, Produktivabfrage oder Rechtsfreigabe durch diese Dokumentation.

**Bestätigter Ausgangspunkt:** Die drei Dokumentationsdateien bei 761 Prüfungen wurden am 18.12. übernommen und erfolgreich geprüft. Die anschließend erstellte Projektsicherung `FilaLog_FirebaseStudio_Recht_Schritt_10_8_Abgeschlossen_761Pruefungen_OK_2026-12-18.tar.gz` (81 MB, GZIP/TAR OK, SHA256 `286a29335b38176dc2f2227ca20e7e9c466357c3b59334125813de38c0d265fc`) ist bestätigt; Sicherungszähler danach 0/4. Die anschließende Sicherung bei 844 Prüfungen ist inzwischen bestätigt: `FilaLog_FirebaseStudio_Recht_Schritt_10_9_3_2_844Pruefungen_OK_2026-12-18.tar.gz`, 81 MB, GZIP/TAR OK, SHA256 `39037d506245a72253cc4e098c62a7b7f6ef6383c657b10a3868e9b8079726ae`; historischer Sicherungszähler danach 0/4. Dokumentation und Archivprüfung nicht zusätzlich als Änderung oder neue Prüfungsfälle zählen.

- **10.9.1 – Widerrufsbelehrung:** DE/EN in Flutter und statischer Seite /withdrawal/; sieben Textabschnitte mit 16 Textblöcken je Sprache, einschließlich Musterformular, Frist, Leistungsbeginn, Verkäuferrollen, Folgen und Support. Modularer WithdrawalProviderLink, fehlertoleranter Link-Aufruf, Paddle-Portal, offizielle Google-Play-Hilfe und mailto zu support@filalog.de. 5/5 Flutter + 5/5 Node-Webtests neu bestanden; zehn praktische Prüfungen im bestätigten Umfang (DE/EN, hell/dunkel, Lesbarkeit/Scrollen, öffentliche HTML-Fassungen und Anbieter-/E-Mail-Wege). Stand 781; zusätzlich durch Nutzer-Screenshot und URL bestätigtes Erreichen des eigenständigen Google-Widerrufsformulars über die offizielle Hilfe als eine weitere praktische Prüfung, danach 782 (707 technisch + 75 praktisch), Sicherungszähler 1/4. Keine Erklärung abgesendet.
- **10.9.2 – Öffentlicher Widerrufszugang:** Modulares WithdrawalAccessLink und WithdrawalAccessPanel, Anbieterwahl vor dem Belehrungstext, jetzt acht Karten in Flutter einschließlich Zugangsbereich. Einstieg neben App-Öffnen auf statischer Landingpage, auf WelcomePage ohne FilaLog-Anmeldung, TrialExpiredPage auch bei abgelaufenem Test, am Anfang der SettingsPage, in PremiumSettingsCard und PremiumPage. Deutsche und englische Zugänge; Light/Dark. Direkter Google-Formularlink ohne sitzungsspezifische Parameter plus offizielle Google-Hilfe; Paddle-Kundenportal und E-Mail-Alternative erhalten. 33/33 Flutter (7 neu, 26 wiederholt), 8/8 Node (3 neu, 5 wiederholt); neun weitere praktische Prüfungen im bestätigten Umfang (Welcome, Settings, Premium-Seite, Premium-Karte, Anbieterwahl, beide Sprachen, beide Themes, tatsächliches direktes Google-Formular, Navigation). Stand 801 (717 technisch + 84 praktisch), Zähler 2/4. Die öffentliche statische Landingpage/TrialExpired-Struktur ist automatisiert geprüft; produktives Hosting und nicht praktisch erreichte Trial-/Android-Zustände bleiben offen. Flutter-Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos in storage_service.dart 232/433/434/435.
- **10.9.3.1 – Eigener Backendkern:** Neue Dateien functions/withdrawal/request.js, intake.js, messages.js, withdrawal.spec.js. Validierung minimierter Nutzereingaben, UUID-v4 zur Idempotenz, explizite Bestätigung, DE/EN, Normalisierung und SHA256-Fingerprint, serverseitiger UTC-Eingang, vorbereitete reine Textnachrichten an Verbraucher und Support. Keine automatische E-Mail, kein Firebase-Endpunkt, keine produktive Speicherung; 21/21 neue Backendtests mit internem Testrepository. Stand 822 (738 technisch + 84 praktisch), Zähler 3/4.
- **10.9.3.2 – Sichere Speicherung und Missbrauchsschutz:** Vier neue Dateien functions/withdrawal/firestore_repository.js, rate_limits.js, firestore_repository.spec.js und withdrawal_firestore.emulator.spec.js. Transaktionale Speicherung einer Erklärung und zweier HMAC-basierter Limit-Dokumente, ursprüngliche Erklärung unveränderlich bei Wiederholung/konfligierender UUID, Limits für neue Anfragen und keine Roh-IP im Dokument. 38/38 Backendtests (17 neu + 21 wiederholt) und 5/5 neue lokale Firestore-Emulatorprüfungen erfolgreich (Demo-Projekt demo-filalog-deletion, Exit 0, sauber beendet). Erwartete PERMISSION_DENIED-Meldungen bei ausdrücklich geprüfter Abweisung unbefugter Gast- und Kontozugriffe, keine neuen Fehler. Stand **844** (760 technisch + 84 praktisch), Zähler **4/4**.

Letzte Diff-Checks erfolgreich, zuletzt 761 MB auf /home frei (95 % belegt). Kein neuer vollständiger Flutter-, Backend-, Regel- oder Löschregressionslauf; letzter vollständiger Flutter-Lauf 396/396 aus 10.4 und frühere vollständige Backend-/Regel-/Löschregressionen bleiben historische Nachweise. Kein Flutter-/Dart-/Node-/SDK-/CLI-/Paketupgrade, keine neuen Abhängigkeiten installiert, keine Firebase-Konfiguration oder Regeln geändert, kein neuer bestätigter Git-Commit/Push, kein Deployment, keine tatsächliche E-Mail gesendet. Monitoring V2 bleibt disabled.

**Verbindliche Kostenentscheidung vom 18.12.2026:** Robin nutzt STRATO für das bestehende einzige Postfach support@filalog.de; ein zweites Postfach würde zusätzlich kosten. Nur dieses bestehende Postfach verwenden, kein weiteres E-Mail-Paket, kein zusätzlicher bezahlter Maildienst, keine dauerhaft laufenden Funktionen. Ziel 0 EUR zusätzliche monatliche Kosten, keine Garantie für Verbrauchskosten bei Überschreitung der bestehenden Firebase-Freikontingente oder Versandlimits. Keine kostenpflichtige Komponente, Secret-Erstellung, produktive Mail-/Cloud-Einrichtung, Paketinstallation, Konfigurationsänderung, Aktivierung oder Deployment ohne vorherigen Abgleich und Freigabe. E-Mail-Passwort nie im Chat, Client, Quellcode, Git, Archiv oder Logs speichern. STRATO-Versand und dessen konkrete Limits sind noch nicht praktisch geprüft.

**Wichtig:** 10.9 ist noch nicht abgeschlossen. Ein Link/Portalzugang ist keine abgesendete Erklärung und keine Eingangsbestätigung. Bei Paddle wurde die FilaLog-Portal-Anmeldeseite erreicht, bei Google das offizielle Formular für digitale Dienste; keine berechtigte reale Transaktion, kein tatsächlicher Widerruf, keine dauerhafte Eingangsbestätigung, Kündigung oder Erstattung geprüft. Diese Anbieterprüfungen in Schritt 12 mit zulässigen Testtransaktionen vorsehen. Keine pauschale rechtliche Freigabe. FilaLogs eigene elektronische Funktion für unmittelbar mit FilaLog geschlossene Verträge (auch mögliche unentgeltliche Verträge) wird vorsorglich vorbereitet; konkrete Pflicht/Vertragsgegenstand/§ 312 Abs. 1a BGB und Ausnahmen, insbesondere ausschließliche Erfüllungs-/Rechtspflichtzwecke, noch abschließend prüfen. E-Mail/Brief bleiben alternative Erklärungswege; keine automatische Kündigung, Kontolöschung, Premium-Änderung oder Rückzahlung durch die neuen Module.

### Fortschreibung der Prüfzählung (keine Wiederholungen addieren)

| Meilenstein | Technisch/automatisiert | Praktisch | Gesamt | Sicherungszähler |
|---|---:|---:|---:|---|
| 10.8 bestätigte 761er-Sicherung | 697 | 64 | 761 | 0/4 |
| 10.9.1 – 5 Flutter + 5 Node neu | 707 | 64 | 771 | in Prüfung |
| 10.9.1 – zehn praktische Prüfungen bestätigt | 707 | 74 | 781 | 1/4 |
| Offizielles Google-Formular aus Hilfe erreicht | 707 | 75 | 782 | 1/4 |
| 10.9.2 – 7 Flutter + 3 Node neu | 717 | 75 | 792 | in Prüfung |
| 10.9.2 – neun praktische Prüfungen bestätigt | 717 | 84 | 801 | 2/4 |
| 10.9.3.1 – 21 Backendtests neu | 738 | 84 | 822 | 3/4 |
| 10.9.3.2 – 17 Backendtests + 5 Emulatorprüfungen neu | 760 | 84 | 844 | 4/4 |

**Bilanz:** seit 761 genau 63 neue automatisierte/technische (12 Flutter, 8 Node-Web, 38 Backend-Unit und 5 neue Firestore-Emulator) und 20 praktische Prüfungen. Summe +83. Keine wiederholten Tests, fehlgeschlagenen Zwischenläufe, reine Dokumentationsprüfungen oder Archivprüfungen erneut addiert. 844 ist kein einzelner Testlauf.

| Tatsächlicher gezielter Nutzerlauf | Ergebnis | Neu |
|---|---:|---:|
| 10.9.1 flutter test test/legal/withdrawal_page_test.dart | 5/5 | 5 |
| 10.9.1 node --test test/legal/withdrawal_web_contract.test.cjs | 5/5 | 5 |
| 10.9.2 Flutter (withdrawal_access_link_test, withdrawal_page_test, trial_expired_page_test, premium_page_test, refund_settings_navigation_test) | 33/33 | 7 |
| 10.9.2 Node (withdrawal_web_contract.test.cjs, withdrawal_access_web_contract.test.cjs) | 8/8 | 3 |
| 10.9.3.1 functions/withdrawal/withdrawal.spec.js | 21/21 | 21 |
| 10.9.3.2 functions/withdrawal/withdrawal.spec.js und firestore_repository.spec.js | 38/38 | 17 |
| 10.9.3.2 functions/withdrawal/withdrawal_firestore.emulator.spec.js (lokal) | 5/5 | 5 |

Die fünf neuen Emulatorfälle:
1. Atomare Speicherung einer Erklärung und zweier pseudonymer Limit-Datensätze; korrekter Zeitstempel und ausstehende Bestätigung.
2. Gleichzeitige idempotente Wiederholung erhält genau einen Datensatz und je einen Zählereintrag; Kollisionsschutz.
3. Empfängerlimit gilt über verschiedene Quelladressen; keine teilweise Speicherung bei Ablehnung.
4. Gäste und authentifizierte Clients können Erklärungen nicht lesen/auflisten/anlegen/ändern/löschen.
5. Gäste und authentifizierte Clients können Limit-Dokumente nicht lesen/auflisten/anlegen/ändern/löschen.

Emulatornachweis 18.12: firebase emulators:exec --project demo-filalog-deletion --config firebase.emulator.json --only auth,firestore; fünf bestanden, Code 0, Emulatoren sauber heruntergefahren. PERMISSION_DENIED: No matching allow statements ist erwarteter Erfolg der Negativtests. Beide neuen Sammlungen sind ohne direkte Clientfreigabe im lokalen Emulator geprüft; produktive Regeln/IAM noch nicht überprüft. Unit-Tests benutzen atomaren Fake, Emulator prüft tatsächliche SDK-Transaktionen lokal. Keine echten SMTP- oder Cloud-Anfragen, kein produktiver Widerruf und keine echte Eingangsbestätigung.

Praktische Bestätigung umfasst sichtbare Texte/DE/EN/hell/dunkel, Scrollen und Navigationswege, Paddle-Loginseite, offizielle Google-Hilfe und das konkrete Widerrufsformular (vorher über Hilfelink, danach direkt aus neuem Anbieterbereich ohne sitzungsspezifischen Parameter), sowie geöffneten E-Mail-Entwurf. Keine echte Erklärung abgesendet. Statische Landingpage und TrialExpired-Zugang werden durch Vertragstests bzw. Widgettests abgesichert; nicht als gesonderte praktische Produktivprüfung mitgezählt.
Letzte vollständige Flutter-Gesamtregression 396/396 in 10.4; später 21 zusätzliche Fälle in 10.5–10.8 und 12 zusätzliche in 10.9.1–10.9.2, rechnerisch 429 Flutter-Prüfungen bei unverändertem übrigen Bestand, aber kein neuer vollständiger Gesamtlauf. Letzte vollständige Backend-/Regel-/Löschregression weiterhin 213/213 + 24/24 + 7/7 aus 9; neue 38 Unit- und fünf Firestore-Emulatorfälle wurden gezielt ausgeführt. Analyzer zuletzt 0 Fehler/0 Warnungen/4 bekannte Infos; technischer Stand ohne neue Flutter-Änderungen in 10.9.3.1/.2.

### Damals noch ausstehende Prüfungen bei 844 (nicht gezählt; neueren Stand beachten)

STRATO-SMTP-Adapter, persistente/korrekte Versandzustände und begrenzte Retry-/Fehlerszenarien; sichere öffentliche HTTP-/Hosting-Grenze, Rate-Limits bei echten Requests und verbleibende Kosten-/Missbrauchsrisiken; Bereinigung abgelaufener Zähler; DE/EN Eingabe-/Bestätigungsformular ohne FilaLog-Login und Links aus App/Web; Nachweis serverseitigen Empfangs und tatsächlicher unverzüglicher Eingangsbestätigung mit Inhalt, Datum und Uhrzeit. Vor echten Test-E-Mails/Anbietertransaktionen Nutzerfreigabe. Abschließende Rechts-/Release-Regression, Web-/Android-Gerätetests, reale Paddle-/Play-Verträge einschließlich möglichem Widerruf und Bestätigungen in Schritt 12. Keine vollständige Rechtskonformität oder Nullkosten garantieren.

## Aktuelle Fortschreibung 18.12.2026 – Widerruf 10.9.3.3 bis 10.9.3.6

**Dieser Abschnitt und die Stand-Zeile am Dokumentanfang haben Vorrang vor allen historischen Status-, Zähler-, Sicherungs- und Planangaben.** Frühere Abschnitte bleiben als nachvollziehbare Historie erhalten; dort noch als offen beschriebene Arbeiten gelten nur im nachfolgend ausdrücklich bestätigten Umfang als erledigt. Grundlage: vollständige übernommene Dateipakete und Nutzer-Terminalausgaben vom 18.12.2026, keine neue produktive Abfrage, keine rechtliche Freigabe und kein neuer Gesamtregressionslauf durch die Dokumentationsübernahme.

**Letzte tatsächlich bestätigte Gesamtsicherung:** Nach dem Stand 844 wurden alle drei Dokumente übernommen, die Stand-Zeilen und der gezielte Diff-Check erfolgreich geprüft. Anschließend bestätigter Archivname `FilaLog_FirebaseStudio_Recht_Schritt_10_9_3_2_844Pruefungen_OK_2026-12-18.tar.gz`, 81 MB, GZIP OK, TAR OK, SHA256 `39037d506245a72253cc4e098c62a7b7f6ef6383c657b10a3868e9b8079726ae`, danach 680 MB frei (96 % belegt), Sicherungszähler 0/4. Die frühere 761er-Sicherung bleibt ebenfalls bestätigt. Keine zusätzliche Archivkopie unter /home erforderlich.

**Neu fällige Sicherung:** Nach Übernahme und Prüfung dieses Dokumentationspakets `FilaLog_FirebaseStudio_Recht_Schritt_10_9_3_6_951Pruefungen_OK_2026-12-18.tar.gz` erstellen, Größe, GZIP-/TAR-Integrität, SHA256 und freien Speicher prüfen. Existenz/Integrität dieses 951er-Archivs noch nicht bestätigt; Sicherungszähler bis zur erfolgreichen Sicherung 4/4. Die Dokumentation und die Archivprüfung erzeugen keine zusätzlichen fortgeschriebenen Prüfungsfälle. Keine vorhandene Sicherung oder fremdes Projekt ohne ausdrückliche Zustimmung löschen. Aktuell 675 MB frei auf /home, 96 % belegt; keine unnötigen Builds, Installationen oder doppelten Archive.

### Bestätigte vier Arbeitspakete seit 844

- **10.9.3.3 – STRATO-Versand und Eingangsbestätigung:** Robin genehmigte ausdrücklich die einzige zusätzliche Backend-Abhängigkeit Nodemailer. Installation exakt `nodemailer@10.6.7` in functions, `package.json` und `package-lock.json`; Prüfskript bestätigt, dass nur diese Abhängigkeit hinzugefügt und übrige Paketversionen unverändert blieben. Sieben neue Dateien in functions/withdrawal: `delivery_state.js`, `delivery_repository.js`, `dispatcher.js`, `strato_transport.js`, `delivery.spec.js`, `nodemailer_contract.spec.js`, `delivery_firestore.emulator.spec.js`. Getrennte persistente Kunden-/Support-Zustände, transaktionale Claims, stabile Message-ID, höchstens drei Versuche je Nachricht, 30 Sekunden Wartezeit bei eindeutig temporärem Fehler, fünf Minuten Claim-Lease, keine automatische Wiederholung bei mehrdeutigem Versand. Fester SMTP-Host/Absender, TLS, deaktivierte Rohlogs, genau ein Envelope-Empfänger je Nachricht. 62/62 Backend (24 neu, darunter zwei Nodemailer-Paket-/Offline-MIME-Prüfungen; 38 wiederholt) und 5/5 neue lokale Firestore-Emulatorfälle bestanden. +29 → **873** (789 technisch + 84 praktisch), Zähler 1/4. Tatsächlicher SMTP-Versand nicht getestet, keine Credentials/Secrets eingerichtet. Nodemailer-Paket/Lockfile geprüft, MIME-Serialisierung nur offline.
- **10.9.3.4 – Sicherer HTTP-Eingang:** Fünf neue Dateien `admission.js`, `http_handler.js`, `endpoint.js`, `http_handler.spec.js`, `http_endpoint.emulator.spec.js`. Isolierter Controller für POST `/api/withdrawal`, ungekomprimiertes UTF-8-JSON, max. 16 KiB, strikte Feldliste, erlaubte Browser-Origins, keine Cross-Origin-Freigabe, Prüfung des Raw-Body, keine PII in Antworten, lokale Prozessbegrenzung (30er Burst/30 pro Minute, 4 gleichzeitig). Erst persistierter Empfang, dann Versandstatus getrennt; exakt gleiche UUID und Inhalt erhalten ursprünglichen Zeitstempel, Konflikt 409, Ablehnung oder unklarer Empfang keine falsche Bestätigung. Ursprüngliches `endpoint.js` benötigt eine ausdrücklich vertrauenswürdige Quelladresse; kein Vertrauen in beliebige Header. 86/86 Backend (24 neu) und 5/5 neue lokale Firestore-Emulatorfälle. +29 → **902** (818 technisch + 84 praktisch), Zähler 2/4. Controller mit Test-Request/Response, kein echter Firebase-HTTP-Socket/Hosting-Rewrite/Export.
- **10.9.3.5 – Wiederherstellung und Bereinigung:** Vier neue Dateien `maintenance.js`, `maintenance_repository.js`, `maintenance.spec.js`, `maintenance_firestore.emulator.spec.js`. Interner, begrenzter Wiederherstellungsdienst, findet ausstehende Nachrichten, fällige eindeutig temporäre Fehler und abgelaufene Claims; nutzt dieselben persistenten Claims. Abgelaufener Claim wird unklar statt blind erneut gesendet. Dauerhaft fehlgeschlagene/unklare Nachrichten zur manuellen Sichtung über begrenzte ID-Seiten, keine automatische Neuzustellung oder Statusverfälschung. Begrenzte Zählerlöschung mit Ablaufprüfung plus fünf Minuten Sicherheitsabstand und frischer transaktionaler Prüfung gegen gleichzeitige Aktualisierung. Keine Löschung von Erklärungen, kein Scheduler/TTL/automatischer laufender Auftrag. 103/103 Backend (17 neu) und 7/7 neue lokale Firestore-Emulatorfälle. +24 → **926** (842 technisch + 84 praktisch), Zähler 3/4.
- **10.9.3.6 – IP-unabhängiger Missbrauchsschutz:** Fünf neue Dateien `public_rate_limits.js`, `public_repository.js`, `public_endpoint.js`, `public_ingress.spec.js`, `public_ingress_firestore.emulator.spec.js`; vollständiger Ersatz von `rate_limits.js`, `http_handler.js`, `maintenance_repository.js`. Ergänzter, explizit IP-unabhängiger Controller, weil die genaue vertrauenswürdige Client-IP-Grenze der Firebase-Hosting-/Functions-Proxykette nicht hinreichend belegt ist. Keine Auswertung von req.ip, Socket-IP oder verschleierbaren Forwarded-Headern. Gleicher pseudonymer Empfängerschlüssel wie im bisherigen Modus (5 neue Erklärungen pro Stunde je Empfänger), zusätzlicher globaler Vorschlagswert 30/Stunde und 100/rollenden 24 Stunden. Neuer globaler Zähler gemeinsam mit Empfänger und Erklärung atomar; keine zusätzlichen Zählerbuchungen bei gleichem Vorgang, Konflikt oder abgelehnter Anfrage; begrenzter Retry-After-Hinweis (1–86400 Sekunden bei globalem Limit). Bereinigung berücksichtigt globales 24h-Fenster plus Sicherheitsabstand. 122/122 Backend (19 neu) und 18/18 lokale Firestore-Emulatorfälle (6 neu, 5 HTTP- und 7 Wartungsfälle wiederholt). +25 → **951** (867 technisch + 84 praktisch), Zähler **4/4**. Die absichtlich ausgelösten PERMISSION_DENIED-Meldungen bei unzulässigen Clientzugriffen sind erwartete erfolgreiche Negativtests. Beide Modi bleiben Testarchitektur, keinesfalls als zwei öffentliche alternative Routen freigeben, sonst Umgehungsgefahr des globalen Limits. Kein Produktivexport/Rewrite.

Seit letzter Sicherung 844 insgesamt +107 technische Prüfungen (84 neue Backendtests, 23 neue Firestore-Emulatorfälle) und 0 neue praktische Prüfungen; seit 761 insgesamt +190 Prüfungen (170 technische, 20 praktische). Wiederholte Läufe nicht erneut gezählt. Letzter Nutzerlauf 122/122 Backend + 18/18 lokaler Emulator, Code 0, sauber heruntergefahren, Git-Diff-Check erfolgreich. Das ist keine neue vollständige Projektregression. Die vorherigen Flutter- und übrigen Backend-/Regel-/Lösch-Gesamtregressionen bleiben unverändert historische Nachweise. Kein neuer Flutter-/Android-/Web-Build seit den genannten Backend-Paketen, kein neuer Analyzerlauf erforderlich für deren reine JS-Änderungen; zuletzt 0 Fehler/0 Warnungen/4 bekannte Infos in storage_service.dart 232/433/434/435.

**Laufzeit und Freigaben:** Firebase Studio lokal Node v20.19.1/npm 10.8.2, functions `engines.node` 24. npm-Warnung EBADENGINE bei Installation, sämtliche gezielten Tests dennoch bestanden; kein SDK-/Node-/CLI-Upgrade vorgenommen, produktive Node-24-Runtime nicht tatsächlich geprüft. Firebase CLI 15.1.0; Updatehinweis 16.0.1 nicht ausgeführt. Nur genehmigte Nodemailer-Abhängigkeit, keine weiteren Pakete, keine Firebase-Rules-/Hosting-/Index.js-Konfigurationsänderung, kein neuer Git-Commit/Push, kein Deployment, keine Secrets, kein echter SMTP-Versand, keine reale Kündigung, Erstattung oder Widerrufserklärung. Alle Tests im bestehenden isolierten Demo-Projekt `demo-filalog-deletion`, nicht im Produktivprojekt. Monitoring V2 weiterhin disabled im Entwicklungsstand, Live-Konfiguration nicht verifiziert.

**Kosten- und Freigaberahmen unverändert:** Bestehendes einziges STRATO-Postfach support@filalog.de nutzen; keine zweite Mailbox, kein zusätzliches kostenpflichtiges Abo/Relay/Cloud-Dienst, keine dauerhaft laufende Funktion. Ziel 0 EUR zusätzliche monatliche Kosten, keine Zusicherung von Null-Verbrauchskosten. Limits begrenzen neue erfolgreiche Annahmen, nicht alle HTTP-Aufrufe, Firestore-Reads, SMTP-Versuche oder Google-Costs. Verteilte Angriffe oder ein ausgeschöpftes gemeinsames Limit können auch berechtigte Nutzer beeinträchtigen; vor Produktionsbetrieb Kapazität, Verfügbarkeit, alternative Wege, Schutz und Abläufe ausdrücklich prüfen. Keine echten Zugangsdaten in Chat, Client, Source, Git, Logs oder Archiv; Secrets, Dienstkonfiguration, Tests mit echtem Versand/Anbietern und Releases erst nach Freigabe. Kein produktiver Endpoint, kein Scheduler und keine Firestore-TTL-Regel allein durch diese Module eingerichtet.

**10.9 ist noch in Arbeit.** Rechtliche Einordnung der unmittelbaren (auch unentgeltlichen) FilaLog-Verträge, § 312 Abs. 1a und § 356a BGB, Erreichbarkeit, tatsächliche unverzügliche Bestätigung auf dauerhaftem Datenträger, Vertragsbestätigung/Anbieterrollen und angemessene Schutzgrenzen sind Freigabepunkte. Ein gespeicherter Widerruf ist nicht die Bestätigung einer rechtlichen Wirksamkeitsprüfung, einer Kündigung, einer Erstattung, einer Kontolöschung oder Premium-Änderung. SMTP-Akzeptanz ist keine Garantie der Postfachzustellung. Keine solche automatische Vertrags-/Zahlungs-/Kontomaßnahme in den neuen Modulen. Paddle/Google-Wege erhalten; reale berechtigte Anbietertransaktionen erst in Schritt 12 mit Zustimmung. Keine pauschale juristische Freigabe.

### Fortschreibung der Prüfzählung seit bestätigter 844er-Sicherung

| Meilenstein | Technisch/automatisiert | Praktisch | Gesamt | Sicherungszähler |
|---|---:|---:|---:|---|
| 10.9.3.2 – bestätigte 844er-Sicherung | 760 | 84 | 844 | 0/4 |
| 10.9.3.3 – 24 Backend + 5 Emulator neu | 789 | 84 | 873 | 1/4 |
| 10.9.3.4 – 24 Backend + 5 Emulator neu | 818 | 84 | 902 | 2/4 |
| 10.9.3.5 – 17 Backend + 7 Emulator neu | 842 | 84 | 926 | 3/4 |
| 10.9.3.6 – 19 Backend + 6 Emulator neu | 867 | 84 | 951 | 4/4 |

| Tatsächlicher Nutzerlauf | Ergebnis | Neue Prüfungen |
|---|---:|---:|
| 10.9.3.3 Backend inklusive `delivery.spec.js` (22) und `nodemailer_contract.spec.js` (2) | 62/62 | 24 |
| `delivery_firestore.emulator.spec.js` | 5/5 | 5 |
| 10.9.3.4 Backend inklusive `http_handler.spec.js` | 86/86 | 24 |
| `http_endpoint.emulator.spec.js` | 5/5 | 5 |
| 10.9.3.5 Backend inklusive `maintenance.spec.js` | 103/103 | 17 |
| `maintenance_firestore.emulator.spec.js` | 7/7 | 7 |
| 10.9.3.6 Backend inklusive `public_ingress.spec.js` | 122/122 | 19 |
| Drei sequenzielle Emulator-Suites (`http_endpoint`, `maintenance_firestore`, `public_ingress_firestore`) | 18/18 | 6 |

Letzter Backendlauf `node --test functions/withdrawal/withdrawal.spec.js functions/withdrawal/firestore_repository.spec.js functions/withdrawal/delivery.spec.js functions/withdrawal/nodemailer_contract.spec.js functions/withdrawal/http_handler.spec.js functions/withdrawal/maintenance.spec.js functions/withdrawal/public_ingress.spec.js`: 122 Tests, 122 bestanden, 0 fehlgeschlagen, keine übersprungen (225,21 ms). Letzter Emulatorlauf `firebase emulators:exec --project demo-filalog-deletion --config firebase.emulator.json --only auth,firestore` mit `node --test --test-concurrency=1` und den drei genannten Dateien: 18/18, drei Suites, Code 0, sauber beendet (14,48 s). Sequenziell, da Suiten den isolierten Testbestand jeweils löschen. Erwartete Firestore-PERMISSION_DENIED-Logs beim Test der Abweisung von unberechtigten Clients. Kein realer HTTP-Socket/Hosting-Rewrite oder echtes SMTP in diesen Tests; nur Controller und Fake-Transport mit tatsächlichem lokalen Firestore-Emulator. 28 unterschiedliche neue Widerruf-Emulatorprüfungen seit 10.9.3.2 insgesamt (5 Speicherung + 5 Versand + 5 HTTP + 7 Wartung + 6 IP-unabhängiger Schutz), nicht alle in einem einzelnen letzten Lauf. 122 unterschiedliche Widerruf-Backendtests seit 10.9.3.1, zuletzt alle gemeinsam bestätigt. Keine neue Gesamtregression des gesamten Projekts. Reine private Paket-/Archivprüfung nicht erneut zählen.

### Neue Prüfabdeckung

- 10.9.3.3: Unabhängige Empfänger-/Supportzustände, Reihenfolge, Wiederholungen und konkurrierende Claims, sicherer temporärer Retry inkl. stabiler Message-ID und Versuchslimit, dauerhafte/unklare Fehler, Persistenzfehler vor/ nach SMTP, Lease-Ablauf und falsche Token, fehlerhafte gespeicherte Erklärungen, TLS/Absender/Envelope/Timeout/kein Rohlog, keine Nachricht ohne Credential/validen Datensatz, falsche Empfänger-Akzeptanz, echte lokale Nodemailer-MIME-Serialisierung ohne Versand. Emulator: transaktionale persistente Zustände ohne Inhaltsänderung, konkurrierende Zustellung, Retry und abgelaufene Claims, keine Clientmanipulation.
- 10.9.3.4: Dauerhaft persistierter Empfang vor Versand, keine falsche SMTP-Bestätigung, Empfang bei vorübergehendem/unklarem Versandfehler, Konflikt und idempotente Wiederholung, keine Antwort bei unklarer Speicherung, Rate-Limit, falsche Methode/Pfad/Origin/Content-Type/Encoding/Größe/JSON, Raw-Body statt manipulierter Preparse, lokale Zeit-/Parallelitätslimits, keine Storage-Zugriffe ohne verifizierte Quelladresse. Emulator: echte Transaktionen über Controller und Fake-Transport, Wiederholung, Konflikt und abgewiesene gefälschte Quellheader.
- 10.9.3.5: Begrenzte und konkurrierend sichere Wiederherstellung ohne erneuten HTTP-Aufruf, fällige Zeitpunkte, aktive und abgelaufene Claims, keine blind erneute Zustellung terminaler Fälle, unabhängiger Support, begrenzte Review-Pagination, keine Daten-/Fehlertext-Leaks, kontrollierte Bereinigung inkl. Sicherheitsabstand, ungültige Daten/Uhr/Parameter, Transaktions-/Löschfehler und bewahrte erneuerte Zähler. Emulator: sieben bestätigte echte Firestore-Query-/Transaktions-/Zeitfensterfälle.
- 10.9.3.6: Identischer Empfänger-HMAC, rollendes globales Stunden-/Tagesfenster, Ablauf, Rückwärts-Uhr, korrupter Zustand; atomare Erklärung + Empfänger + global, keine Roh-IP, kein Zählerwrite bei Ablehnung oder Konflikt, gemeinsames Budget über gleichzeitige Instanzen, Retry trotz Limit, Commit-Failure, getrennte HTTP-Receipt, lokale Admission, 429/Retry-After, sichere Bereinigung des längeren globalen Fensters. Emulator: sechs neue Fälle – (1) tatsächlicher persistierter Controllerempfang ohne Quelladresse und gleicher Receipt/keine doppelten Fake-Sends; (2) konkurrierende Endpunktinstanzen und gefälschte Header teilen ein globales Stundenbudget; (3) Tageslimit über Stunden hinweg, gleiche UUID weiterhin möglich; (4) gemeinsamer Empfängerzähler beider Modi, keine globale Buchung bei abgelehnter Erklärung; (5) richtige Ablauf-/Grace-Bereinigung des globalen Zählers unter Erhalt der Erklärung; (6) unbefugte Gast-/Kontozugriffe können globalen Zähler nicht lesen, überschreiben oder löschen. Alle bestätigt.

### Noch ausstehend (nicht gezählt)

Zweisprachiges zugängliches Zwei-Stufen-Formular, Eingabe- und Fokus-/Navigationsprüfung auf Mobil/Desktop, richtige UUID-Stabilität, verständliche Anzeige für unklaren Empfang bzw. bestätigten Empfang mit separat zutreffendem Mailstatus, Fehlerwege und alternative Erklärung. Öffentliche Firebase-Routing-/Hosting-/Functions-Anbindung und eine einzige gewählte Schutzarchitektur, vertrauenswürdige Konfiguration inkl. Runtime Node 24, echte HTTP-/Browser-E2E-Prüfung in isolierter Umgebung, sichere IAM-/Secret-Konfiguration erst nach Freigabe. Realer STRATO-Test und Verbraucher-/Support-Eingangsbestätigung inkl. Datum/Uhrzeit/Inhalt, Bounce-/Ausfall-/Operator-/Wiederaufnahmeverfahren und verbindliche Bereinigungs-/Aufbewahrungspolitik, Belastungs-/Verfügbarkeits-/Kostenprüfung insbesondere bei möglichem Ausschöpfen globaler Limits. Keine echten Test-E-Mails, Anbietertransaktionen, Secrets oder Deployments ungefragt. Vollständige Rechts-/Flutter-/Backend-/Regel-/Löschregression später, reale Geräte- und Anbieterprüfung in 12. Keine vollständige Rechtskonformität oder Nullkosten garantieren.

## Historische Fortschreibung 18.12.2026 – Widerruf 10.9.3.7 bis 10.9.3.8.2 und Kündigungszugang 10.10

**Dieser Abschnitt und die Stand-Zeile am Dokumentanfang haben Vorrang vor früheren Status-, Zähler-, Sicherungs- und Planangaben.** Frühere Dokumentationsstände bleiben als Historie erhalten. Grundlage sind die übernommenen vollständigen Dateipakete und bestätigten Nutzer-Terminalausgaben sowie praktische Screenshots/Emulatorabfrage vom 18.12.2026. Keine neue Gesamtregression, Produktivabfrage oder juristische Freigabe durch die Dokumentationsübernahme.

**Letzte bestätigte Gesamtsicherung:** Nach Stand 951 wurden alle drei Dokumente übernommen; die anfänglich beanstandeten zusätzlichen Leerzeilen am Dateiende wurden korrigiert, der anschließende gezielte Diff-Check war erfolgreich. Archiv `FilaLog_FirebaseStudio_Recht_Schritt_10_9_3_6_951Pruefungen_OK_2026-12-18.tar.gz`, 81 MB, GZIP OK, TAR OK, SHA256 `8b64a1fbca6d8850de0d9900bea218a09347d65745f2973b70a9cb2930ec7055`. Danach 595 MB auf /home frei; Sicherungszähler 0/4. Die früheren Sicherungen bleiben historische bestätigte Nachweise.

**Jetzt fällige Gesamtsicherung:** Nach Übernahme und erfolgreichem Dokumentationscheck `FilaLog_FirebaseStudio_Recht_Schritt_10_10_1012Pruefungen_OK_2026-12-18.tar.gz` erstellen. GZIP-/TAR-Integrität, Größe, SHA256 und freien Speicher prüfen. Bis zu dem bestätigten neuen Archiv bleibt der Sicherungszähler 4/4; es wird nicht als bereits vorhanden geführt. Zuletzt 594 MB auf /home frei (96 % belegt). Keine unnötigen Builds, Installationen oder zweiten Archivkopien auf /home, keine Löschung vorhandener Sicherungen ohne Zustimmung. Dokumentations- und Archivprüfungen erhöhen den fortgeschriebenen fachlichen Prüfstand nicht.

### Bestätigte vier Arbeitspakete seit 951

| Schritt | Neue technische Prüfungen | Neue praktische Prüfungen | Gesamtstand | Sicherungszähler |
|---|---:|---:|---:|---|
| Bestätigte 951er-Sicherung | 867 (Ausgangsbestand) | 84 (Ausgangsbestand) | 951 | 0/4 |
| 10.9.3.7 – DE/EN-Formular einschließlich Vorschaukorrektur | +25 | +7 | 983 | 1/4 |
| 10.9.3.8.1 – lokaler HTTP-/Firestore-End-to-End-Test | +11 | +2 | 996 | 2/4 |
| 10.9.3.8.2 – Firebase-Runtime-Vorbereitung | +10 | 0 | 1006 | 3/4 |
| 10.10 – Kündigungszugang | +6 | 0 | 1012 | 4/4 |

In Summe +61 neue Prüfungen (52 technisch, 9 praktisch). Wiederholte Tests werden nicht erneut gezählt. Letzter Nutzerlauf 10.10: Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos in storage_service.dart 232/433/434/435; gezielt 21/21 Flutter (3 neu) und 11/11 Node-Webtests (3 neu), Diff-Check erfolgreich. Keine neue vollständige Projektregression und kein neuer Web-/Android-Release-Build. Monitoring V2 bleibt im Entwicklungsstand disabled. Kein neuer Git-Commit/Push, Deployment, SDK-/CLI-Update, keine neuen Abhängigkeiten seit dem genehmigten Nodemailer-Paket, keine Secrets, kein echter Versand oder echte Anbietertransaktion.

### Bestätigter Funktionsumfang und Grenzen

- **10.9.3.7:** Neues zweistufiges Formular DE/EN unter `web/withdrawal/form/` (index.html, form.css, config.mjs, copy.mjs, model.mjs, client.mjs, form.mjs), separater lokaler Vorschau-Runner `tools/filalog_emulator/withdrawal_form_preview.js` und `test/legal/withdrawal_form.test.cjs`. Name, Vertrag/Vertragsteil und elektronische Bestätigungsadresse; keine notwendige Registrierung, Bestell-ID oder Begründung; eindeutige letzte Bestätigung. Stabiler Vorgang bei unklarem Empfang, kein blindes automatisches Absenden, klare Trennung von Eingang und SMTP-Zustand; TXT-Eingangsnachweis mit Erklärung, Server-Zeitpunkt und ID. Die anfängliche HTTP-302-Antwort der Cloud-Workstations-Vorschau wurde auf die fehlende Gateway-Sitzung eingegrenzt. Nur explizite isolierte Vorschau nutzt vorhandene Same-Origin-Credentials; Live-Modus unverändert ohne Credentials, Redirects werden weiterhin als unklar behandelt. 23 ursprüngliche + 2 neue Tests, zuletzt 25/25; 7 praktische Prüfungen mit fiktiven Daten, kein echter Widerruf oder Mailversand. Korrektur gehört zum selben Arbeitspaket.
- **10.9.3.8.1:** Vier vollständige Dateien: Vorschau-Runner erweitert, `functions/withdrawal/emulator_preview.js`, `emulator_preview.spec.js`, `emulator_preview.firestore.emulator.spec.js`. Lokaler Webclient → tatsächliche HTTP-Grenze → vorhandener Controller → lokaler Firestore-Emulator → simulierte Kunden-/Support-Mail. Nur isolierte Demo-/Loopback-Umgebung und Test-E-Mail-Adressen; keine echten E-Mails. 31/31 HTTP-/Formulartests (25 wiederholt, 6 neu), 5/5 echte lokale Firestore-Integrationstests. Zwei neue praktische Prüfungen: Browser-Empfang und bestätigter persistierter Datensatz mit identischem Zeitstempel, beiden getrennten simulierten Versandzuständen und je einem Versuch. Empfang in DE/EN darstellbar. Keine produktive Erklärung, reale SMTP-Verbindung oder Cloud-Funktion.
- **10.9.3.8.2:** `functions/withdrawal/firebase_runtime.js`, `firebase_runtime.spec.js`, `firebase_runtime.sdk.spec.js`. Vorbereitete, nicht registrierte Firebase-v2-HTTPS-Bindung `submitDirectWithdrawal`, europe-west1, minInstances 0, maxInstances 1, concurrency 4, CPU 1, 256 MiB, Timeout 90 s; konkrete Optionen sind Entwicklungswerte, keine Kostenobergrenze. Ein explizites boolesches Release-Gate `FILALOG_WITHDRAWAL_ENABLED` (default false) und zwei lediglich definierte Secret-Parameter `FILALOG_WITHDRAWAL_RATE_KEY`, `FILALOG_WITHDRAWAL_SMTP_PASSWORD`. Falscher Projekt-/Emulator-Kontext, Pfad, Query, Methode oder fehlende/ungültige Konfiguration führt zu Ablehnung, kein unkontrollierter Initialisierungszugriff; nur eine lazy gecachte öffentliche IP-unabhängige Endpoint-Komposition. 10/10 neue Tests (8 Runtime, 2 SDK einschließlich nicht exportiertem Zustand). Tatsächliches SDK lokal akzeptiert vorbereitete Bindung ohne Initialisierung/Secret-Lesen. **Keine Exportregistrierung in functions/index.js, kein Hosting-Rewrite in firebase.json und kein Live-Secret.** Das veröffentlichbare Formular bleibt deaktiviert, keine öffentliche Verlinkung des eigenen Formulars. Node 24 als tatsächliche Produktionsruntime noch nicht geprüft.
- **10.10:** Vollständiger Ersatz von `web/index.html`, `web/cancellation/index.html`, `lib/auth/pages/trial_expired_page.dart`, `test/auth/trial_expired_page_test.dart`; neu `test/legal/cancellation_access_web_contract.test.cjs`. Öffentlicher Kündigungszugang neben App-Öffnen/Widerruf (Footer bleibt), bestehender SubscriptionCancellationLink nach abgelaufener Testphase unabhängig von Kauf/Login. Kein Umbau vorhandener Kauf-/Abo-Logik. Zweisprachige Anbieterwahl mit Paddle-Portal und Paddle-Kontakt, Google-Play-Abonnementverwaltung und offizieller Hilfe, Hinweis auf weitere Rechte, Bestätigung und Kontakt bei Problemen; Kündigung, Widerruf, Kontolöschung und Deinstallation bleiben getrennt. Links ohne FilaLog-Login-Zwang; Anbieter können Identifizierung verlangen. Öffnen eines Links löst keine Kündigung aus. Drei neue Flutter-Zugangsfälle (Gast, Web, Android) und drei neue Web-Vertragstests. Keine zusätzliche Kündigungs-API, keine neuen ARB-Schlüssel, Pakete, Dienste oder Kosten. Keine praktische Bestätigung realer Kündigung/Beendigungszeitpunkte; tatsächliche rechtliche Eignung der Anbieterwege bleibt offen.

### Gezielte bestätigte Prüfungen seit 951

| Nutzerlauf | Bestanden | Neue technische Fälle |
|---|---:|---:|
| 10.9.3.7 Formulartests inkl. Vorschaukorrektur | 25/25 | 25 |
| 10.9.3.8.1 Formulartests und HTTP-Bridge | 31/31 | 6 |
| 10.9.3.8.1 Firestore-Integration (lokaler Demo-Emulator) | 5/5 | 5 |
| 10.9.3.8.2 Firebase-Runtime + SDK-Vertrag | 10/10 | 10 |
| 10.10 TrialExpired Flutter | 21/21 | 3 |
| 10.10 Kündigungs- und Widerrufs-Webtests | 11/11 | 3 |

Summe: 52 neue technische/automatisierte Fälle; zusätzlich neun praktische Prüfungen im bisherigen Entwicklungs-/Emulator-Prüfumfang. Die 25 Formulartests enthalten die 23 ursprünglichen Fälle und zwei neue zur Preview-Credential-Abgrenzung/Redirect-Sicherheit; nicht doppelt zählen. Praktische Nachweise in 10.9.3.7 betreffen zweisprachige Anzeige, Pflichtfeldvalidierung, Bestätigungsstufe, kontrollierte unklare Rückmeldung und anschließend bestätigten Empfang, TXT-Nachweis und Sprachwechsel bei erhaltenem Ergebnis (7). In 10.9.3.8.1 zwei zusätzlich bestätigte Nachweise für den realen lokalen Datenfluss, Browser-Empfang und Persistenz/Zustellzustände im Firestore-Emulator (2). Keine neuen praktischen Anbieter-/Geräteprüfungen in 10.9.3.8.2 und 10.10.

HTTP-/Firestore-Integration umfasst echte lokale HTTP-Bytes, Origin/Query-/Größenprüfung, nicht-fiktive Adresse vor Storage abweisen, getrennte simulierte Mailzustände, stabilen Vorgang bei verlorenem Response ohne doppelte Versuche und sichere Retry-/Unklarheitszustände. Letzte tatsächliche Emulatorabfrage: Vorgang `ff81cd35-e951-4157-b60f-e2abb73e7785`, Zeitpunkt `2026-12-18T13:51:57.398Z`, gespeicherte Erklärung korrekt, Kundenbestätigung und Support-Benachrichtigung simuliert OK, keine mehrfachen Versandversuche. Keine echten personenbezogenen Testdaten oder echter Kundenvorgang. Firebase-SDK-Test bestätigt nur vorbereitete Registrierung, nicht echte Cloud-Runtime oder Routing. 10.10 neue Flutter-Fälle: aktivierbarer Kündigungslink für Gast, Web und Android ohne Kauf; nicht externer tatsächlicher Provider-Nachweis. Neue Web-Fälle: öffentliche prominente Position und vollständige Anbieter-/Fallback-Ziele für DE/EN. Alle acht bereits vorhandenen Widerrufs-Webtests wiederholt bestanden.

Letzter Lauf 10.10: `flutter analyze --no-pub --no-fatal-infos` 4,4 s, die vier bekannten Infos (keine Fehler/Warnungen); `flutter test --no-pub --concurrency=1 test/auth/trial_expired_page_test.dart` 21 bestanden; `node --test test/legal/cancellation_access_web_contract.test.cjs test/legal/withdrawal_access_web_contract.test.cjs test/legal/withdrawal_web_contract.test.cjs` 11 bestanden, 0 fehlgeschlagen, 0 übersprungen, 77,03 ms, Diff-Check OK, 594 MB frei. Keine neue vollständige Gesamtregression; historische Gesamtläufe bleiben gesonderte Nachweise.

**Offene Prüfnachweise (nicht gezählt):** rechtlicher Gesamtabgleich in 10.13; reale öffentliche Firebase-/Hosting-Anbindung inkl. einzigem Endpoint, Live-Gate, Secret-/IAM-Konfiguration, echter Node-24-Runtime, Formularverlinkung und vollständige End-to-End-Freigabe in 12. Reale STRATO-Eingangsbestätigung mit Inhalt/Zeitpunkt und Postfachzustellung, Ausfall/Bounce/Operator/Wiederaufnahme, Bereinigung/Aufbewahrung, Schutz/Kosten/Verfügbarkeit; echte Anbieter-Kündigungen/Widerrufe und Bestätigungen sowie die weiteren bereits vorgesehenen Releaseprüfungen. Keine Live-Tests, Zugangsdaten, Aktivierung oder Deployment ohne Zustimmung. Keine zusätzlichen Tests um ihrer Anzahl willen; nur nötige noch offene fachliche Nachweise.

## Aktuelle Fortschreibung 21.12.2026 – Abschluss Recht 10.11 bis 10.14

**Maßgeblicher aktueller Status:** Dieser Abschnitt und die Stand-Zeile am Dokumentanfang ersetzen alle älteren Status-, Zähler-, Sicherungs- und Wiedereinstiegsangaben. Historische Nachweise bleiben erhalten. Grundlage: zuvor geprüfte vollständige Dateipakete, die vom Betreiber bestätigten Übernahmen, Terminalausgaben, Screenshots und praktischen Inhaltsnachweise bis 21.12.2026. Keine unabhängige Prüfung der Live-Konfiguration, keine juristische Freigabe und keine Veröffentlichung.

### Sicherungen und Prüfstand

Die drei Dokumentationsdateien bei 1012 Prüfungen wurden am 18.12. übernommen; die Stand-Zeilen und der gezielte Diff-Check wurden erfolgreich bestätigt. Das Archiv `FilaLog_FirebaseStudio_Recht_Schritt_10_10_1012Pruefungen_OK_2026-12-18.tar.gz` wurde erfolgreich erstellt (81 MB, GZIP OK, TAR OK, SHA256 `ce53ee5bc0e441c09526da8d624a63999ba3fe36b7b263568cf718d7f8768442`). Danach 514 MB auf /home frei; Sicherungszähler 0/4. Die früheren Sicherungen bleiben erhalten.

| Schritt | Neue automatisierte/technische Prüfungen | Neue praktische Prüfungen | Gesamtstand | Sicherungszähler |
|---|---:|---:|---:|---|
| Bestätigte 1012er-Sicherung | 919 (Ausgangsbestand) | 93 (Ausgangsbestand) | 1012 | 0/4 |
| 10.11 – Nutzungsbedingungen/AGB | +5 | +5 | 1022 | 1/4 |
| 10.12 – Datenschutzerklärung | +5 | +5 | 1032 | 2/4 |
| 10.13 – Rechtlicher Gesamtabgleich und öffentliche Rechtsseiten | +6 | +4 | 1042 | 3/4 |
| 10.14 – Abschlussregression und Dokumentations-/Sicherungscheckpoint | 0 (113 wiederholte Tests bestanden) | 0 | 1042 | 4/4, Sicherung ausstehend |

In Summe +30 fortgeschriebene Prüfungen (16 automatisiert/technisch, 14 praktisch) seit der 1012er-Sicherung. Der vierte geplante Arbeitsschritt ist der abschließende Regression-/Dokumentationscheckpoint, kein weiteres Funktionspaket. Wiederholte Tests, Dokumentationsprüfung, Preisbestätigung und Archivintegritätsprüfung werden nicht als neue fachliche Prüfungsfälle gezählt.

**Neu fällige Gesamtsicherung:** Nach bestätigter Übernahme aller vier Dokumentationsdateien und erfolgreichem gezielten Diff-Check das Archiv `FilaLog_FirebaseStudio_Recht_Schritt_10_14_1042Pruefungen_OK_2026-12-21.tar.gz` erstellen. Archivgröße, GZIP-/TAR-Integrität, SHA256 und freien Speicher prüfen. Das Archiv ist noch nicht bestätigt; Sicherungszähler erst danach 0/4. Letzter Nutzerlauf /home 506 MB frei, 97 % belegt. Vor Archivierung erneut prüfen; keine doppelte Archivkopie, unnötigen Builds, Installationen oder Löschung vorhandener Sicherungen ohne Zustimmung. Projektarchive sind keine Sicherungen produktiver Datenbanken.

### 10.11 bis 10.13 – bestätigter Änderungs- und Prüfumfang

- **10.11 – AGB/Nutzungsbedingungen DE/EN:** vollständige `lib/l10n/app_de.arb`, `lib/l10n/app_en.arb`, `lib/legal/terms_of_service_page.dart`, `web/terms/index.html`, `test/legal/terms_of_service_page_test.dart` und `test/legal/terms_web_contract.test.cjs`. Anbieter, Leistungsumfang, kostenloser Test, Kauf/Verlängerung, Kündigung/Widerruf/Erstattung, Konto/Sicherung, zulässige Nutzung, eigene Inhalte/Urheberrechte, Aktualisierung, Mängelrechte, Haftung, Kontakt und geltendes Recht. Keine automatische Zustimmung durch bloße Nutzung, keine pauschale Beschränkung gesetzlicher Rechte oder Beanspruchung fremder Katalogrechte. Zweisprachige App-/Web-Textgleichheit und Sprachwahl ohne Browser-Speicherabhängigkeit geprüft. Nutzer: gen-l10n, Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos, 2/2 Flutter, 3/3 Node, Diff-Check OK, fünf praktische Prüfungen (DE, EN, hell, dunkel, Scrollen/Lesbarkeit anhand der vorgelegten Ansichten). Keine Einbeziehungs-/Versionsannahmelogik implementiert; konkrete vorvertragliche Einbeziehung und Vertragsbestätigung noch prüfen.
- **10.12 – Datenschutzerklärung DE/EN:** vollständige ARB-Dateien wie oben, `lib/legal/privacy_policy_page.dart`, `web/privacy/index.html`, `test/legal/privacy_policy_page_test.dart` und `test/legal/privacy_web_contract.test.cjs`. Tatsächliche und vorbereitete Datenflüsse differenziert, insbesondere Gast-/Test-/Kontodaten, Cloud-Sync, Firebase/Google, Play/Paddle, STRATO, Endgeräte-/Backupdaten, Altstatistik, Löschreste, noch deaktiviertes Monitoring V2 und nicht freigegebenes Widerrufsformular. Keine neue Datenerhebung, Zahlungs-/Monitoring-Aktivierung oder Einwilligungsfunktion durch dieses Textpaket. Nutzer: gen-l10n, Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos, 2/2 Flutter, 3/3 Node, Diff-Check OK, fünf praktische Prüfungen (DE, EN, hell, dunkel, Scrollen/Lesbarkeit anhand der vorgelegten Ansichten). Die alte direkte FilaLog-PayPal-Integration wurde laut Betreiber nie für echte Käufe/Abonnements genutzt; das ist keine Aussage über mögliche Zahlungsarten innerhalb von Paddle oder historische Testdaten.
- **10.13 – öffentlicher Rechtszugang und Gesamtabgleich:** neu `web/imprint/index.html`, `web/consumer/index.html`, `test/legal/public_legal_access_web_contract.test.cjs` und `docs/LEGAL_RELEASE_CHECK.md`; angepasst `web/index.html`. Öffentliche Rechtsnavigation um Impressum, Verbraucherinformationen und Kontolöschung ergänzt. DE/EN statische Texte stimmen mit vorhandenen Flutter-ARB-Inhalten überein; Sprachwechsel funktioniert in Tests auch bei gesperrtem Browserspeicher. Keine zusätzlichen SDKs, Formulare oder Analysefunktionen in den neuen Informationsseiten. Bestehende Kauf-/App-Startlogik nicht umgebaut. Nach anfänglich fehlender Testdatei bestätigte der Betreiber die fünf vollständigen Dateien per Dateiliste; anschließender Nutzerlauf 12/12 Node (6 neu, 6 wiederholt), Diff-Check OK. Die vier praktischen Inhaltsnachweise sind jeweils Impressum DE/EN und Verbraucherinformationen DE/EN, belegt durch übermittelte Vorschautexte (Port 5175, Node-Vorschau ohne Python-Installation). Sie zählen als Inhaltsprüfung, nicht als vollständiger visueller, barrierefreier oder produktiver Link-/Endgeräte-Nachweis. Anbieterweg nicht real ausgelöst. Die neue Checkliste hält verbleibende Freigabepunkte verbindlich fest.

**Vom Betreiber am 21.12. bestätigt:** Google Play (Android) 2,49 EUR pro Monat oder 19,99 EUR pro Jahr; Paddle (Web) ausschließlich 19,99 EUR pro Jahr. Rechnerischer Monatswert des Jahresabos etwa 1,67 EUR, keine monatliche Paddle-Abrechnung. Die Verbraucherinformationen stimmen damit überein. Keine Preis- oder Tarifänderung nötig. Tatsächlich angezeigte Endpreise, länderspezifische Angebote, Laufzeiten und Verlängerungs-/Kündigungsbedingungen im realen Checkout bleiben gesonderte Freigabenachweise. Steuerliche Identifikationsnummern (USt-IdNr./W-IdNr.) werden vom Betreiber anhand seiner Unterlagen nachgesehen; Erinnerung ist von ihm eingerichtet. Keine Nummer erfinden oder private Steuernummer veröffentlichen. Keine separate geschäftliche Telefonnummer vorhanden und keine zusätzliche kostenpflichtige Nummer gewünscht; konkrete Kontaktpflichten und geeignete Umsetzung bleiben zu klären. Keine zusätzliche Kauf-/Telefondienstleistung beauftragt.

### 10.14 – bestätigte Abschlussregression der Rechtstexte

| Ausführung (Nutzerterminal 21.12.2026) | Ergebnis |
|---|---|
| `flutter analyze --no-pub --no-fatal-infos` | 0 Fehler, 0 Warnungen, 4 bekannte Infos in storage_service.dart:232/433/434/435 (3,3 s) |
| `flutter test --no-pub --concurrency=1 test/legal test/auth/trial_expired_page_test.dart` | 55/55 bestanden (28 s) |
| `node --test test/legal/*.test.cjs` | 58/58 bestanden, 0 fehlgeschlagen, 0 abgebrochen, 0 übersprungen (302,10 ms) |
| `git diff --check` | erfolgreich |
| `df -h /home` | 525 MB vor, 506 MB nach dem Lauf, 97 % belegt |

113 bestandene wiederholte automatisierte Tests: gezielte Rechts-/Zugangsregression, keine vollständige Projektregression. Die Webtests prüfen Sprach-/Textgleichheit, öffentliche Rechtsnavigation, Provider-Zugänge und den weiterhin deaktivierten elektronischen FilaLog-Widerruf einschließlich kontrollierter Vorschau, Empfangs- und Fehlerzustände. Die Tests bestätigen keine realen Provider-Transaktionen, tatsächliche Zustellung oder produktive Hosting-/Runtime-Anbindung. Keine Änderung an App-/Backend-Code durch die Abschlussdokumentation.

**Status Schritt 10:** Die vorbereitenden Rechtstexte, der technische Zugang, der isolierte Widerrufs-Entwicklungs-/Emulatorumfang und die gezielte Abschlussregression sind abgeschlossen. Dokumentationsübernahme und Gesamtsicherung sind noch zu bestätigen. Eine juristische oder produktive Freigabe ist ausdrücklich nicht erfolgt. Maßgebliche Checkliste: `docs/LEGAL_RELEASE_CHECK.md` (Freigabestand 21.12.2026, ursprüngliche Quellenprüfung 18.12.2026).

### Zähl- und Freigabegrenzen

Alle 55 Flutter- und 58 Webtests der Abschlussregression sind Wiederholungen bereits erfasster Fälle. 1.042 fortgeschriebene Prüfungen sind ein kumulativer Projekt-Nachweis, nicht die Anzahl heute in einem Lauf ausgeführter Tests und nicht ausschließlich ein Satz eindeutig benannter automatisierter Tests. Vier bekannte Analyzer-Infos wurden nicht als neue Fehler, Tests oder Korrekturschritt gezählt. Praktische Inhaltsnachweise sind keine vollständige Geräte-/Link-/Produktionsprüfung. Nochmalige Ausführung der alten Backend-/Rules-/Emulatorregression oder eines Release-Builds wurde in 10.14 bewusst nicht veranlasst. Die vollständige Release-Regression, konkrete Anbieter-/Vertrags-/Rechts-/Datenschutzprüfung, tatsächliche Laufzeit und STRATO-Zustellung, Betriebs-/Aufbewahrungsnachweise sowie die weiteren bereits dokumentierten Freigabepunkte bleiben für die dafür vorgesehenen Aufgaben verbindlich. Eine etwaig bereits bestehende Live-Pflicht ist separat zeitnah zu klären. Für die nächste Arbeit 11.1 erst Dokumentationsübernahme, gezielten Diff-Check und neue Gesamtsicherung bestätigen.


## Aktuelle Fortschreibung 22.12.2026 – Abschluss 11.1 bis 11.6 (Vorrang vor älteren Zwischenständen)

Die 1042er-Gesamtsicherung vom 21.12. wurde durch den Betreiber bestätigt: 81 MB, GZIP/TAR OK, SHA256 e07c2e937fd5aea7167dbd7ced22f89099e2db0eb3adc15a3aeb6d84c3b5df7a. Damit Zähler 0/4. Die früheren Angaben zur noch ausstehenden Sicherung und Übernahme sind historisch. Keine neue Git- oder Deployment-Aktion.

| Schritt | Bestätigter Umfang | Neue technisch/automatisiert | Neue praktisch | Gesamt | Zähler |
|---|---|---:|---:|---:|---:|
| 10.14 Sicherung | Archiv bestätigt | 0 | 0 | 1042 | 0/4 |
| 11.1 Dichten | 452 auf v1.3 verschoben (Betreiberentscheidung) | 0 | 0 | 1042 | 0/4 |
| 11.2 Katalog-Assets/Lizenz | CSV- und Lizenz-SHA256 unverändert, 4/4 Tests inkl. neuem Manifesttest, keine Altdateien gelöscht | 1 | 0 | 1043 | 1/4 |
| 11.3 Versionsanzeige | Gemeinsames AppVersionLabel, Einstellungen/Über und Rechtstextfuß; 42/42 Rechtstexttests inkl. 7 neuen Tests, DE/EN in beiden Ansichten per Screenshot geprüft | 7 | 4 | 1054 | 2/4 |
| 11.4 Splashscreen | Gemeinsames AppVersionLabel; 10/10 Tests (3 neu, 7 Wiederholung), Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos, Diff-Check OK | 3 | 0 | 1057 | 3/4 |
| 11.5 Nachbestelllinks | Umfang geklärt; auf v1.3 verschoben, keine Umsetzung | 0 | 0 | 1057 | 3/4 |
| 11.6 Farbpunkte | Bereits vorhanden; Screenshot einer älteren v1.2 und Quellcodebestand bestätigen Einzel-/Mehrfarbpunkte. Keine neue Implementierung oder zusätzliche Testzählung | 0 | 0 | 1057 | 3/4 |

Letzter bestätigter freier Speicher: 428 MB auf /home, 97 % belegt. Keine zusätzliche Sicherung, kein Build oder Cache-/Dateilöschen ohne Bedarf/Abstimmung. Nächste tatsächliche abgeschlossene Änderung führt zu 4/4; dann Dokumentationsabgleich und bestätigte Gesamtsicherung. Flutter-Version 1.2.1+13 im bekannten Entwicklungsstand unverändert. Tatsächliche Splashscreen-Darstellung, Web-Build-/Cache-Abgleich und Android-Paket-/Versionsprüfung im Releaseumfang Schritt 12. Keine Produktionskonfiguration oder juristische Freigabe behauptet.

### Klärung 11.5: Nachbestellfunktion erst für v1.3

Der bisher unklare Begriff xNn-Herstellerlink bezeichnet keinen separaten Hersteller im aktiven Katalog. Betreiberziel vom 22.12.: Wenn z. B. SUNLU PLA Schwarz aufgebraucht ist, aus der Bearbeitungs-/Filamentdetailseite die passende Hersteller-Produkt-/Materialseite öffnen (SUNLU PLA, alle dort angebotenen PLA-Farben), nicht einen eigenen Link für jede Farbe pflegen. Zuordnung nach Hersteller und Material; weitere Unterscheidung nach Variante nur bei Bedarf. Keine erfundenen Links. Zentrale, wartbare Zuordnung mit überprüften Hersteller-/Produktseiten, bei fehlendem Ziel keinen irreführenden Nachbestelllink anzeigen; optionaler eigener Produktlink, externe Browsernavigation und Umgang mit geänderten Links als Vorschläge für spätere Detailplanung. Keine automatische Bestellung, kein In-App-Kauf von Filament, keine Affiliate-/Trackingintegration ohne gesonderte Entscheidung. Datenflüsse, Fremdseiten-/Linkhinweise, Quellen und ggf. Anbieter-/Vergütungsbeziehungen erst bei Umsetzung prüfen. Zusammen mit 452 offenen Materialdichten, Barcode-/Leerspulenfunktionen und Katalogpflege für v1.3 eingeplant. Betreiber hat ausdrücklich entschieden: nicht in v1.2.

### 11.6 / 11.7 und weitere Reihenfolge

Im vorhandenen Quellstand verwenden beide Filament-Dropdowns in lib/pages/cost_page.dart (mobil und Desktop) das Widget lib/widgets/cost/filament_dropdown_item.dart. Es unterstützt bis zu vier Farbpunkte, weitere Farben als +N, Gewichts- und Warnhinweise. Screenshot zeigt u. a. vierfarbiges Sunlu und zweifarbiges Amazon Basics. Betreiber bestätigt Funktion in älterer v1.2; keine bereits funktionierende Implementierung erneut bearbeiten. Endgültiges Release weiterhin im normalen UI-Testumfang prüfen. In lib/pages/history_page.dart existieren drei Filter-Dropdowns (Sortierung, Zeitraum, Material) mit isExpanded und flex-Verteilung 2:1:1. Der Betreiber hat am 22.12. anhand seiner Screenshots bestätigt, dass die Ansicht bereits fertig war; 11.7 bleibt unverändert. Danach 11.8 Backup-Import/-Export (11.8.1 bestätigt, Einbindung noch offen), 11.9 vier Analyzer-Infos, 11.9.1 responsive Hauptnavigation (neue ausdrückliche Betreiberentscheidung), 11.10 DE/EN-Abschlussprüfung, 12 Releaseprüfungen, 13 Veröffentlichung.

### Anwalt / offene rechtliche Freigabe

Der Betreiber hat eine unverbindliche Kostenanfrage an einen Fachanwalt geschickt; Antwort und Kostenangebot stehen nach bekanntem Stand aus. Die vorbereitete Anwaltsmappe vom 21.12. (separate Erstübersicht und ZIP mit DE/EN-Rechtstexten, Technik- und Quellenunterlagen) wurde dem Betreiber bereitgestellt; keine Weitergabe, kostenpflichtige Beauftragung oder juristische Freigabe durch den Assistenten. Vor Weitergabe Umfang/Kosten abgestimmt klären. Steuerliche ID(s) werden später vom Betreiber anhand seiner Unterlagen ergänzt, nicht erfunden. Öffentliche ältere Kontolöschungsseite mit aktuellem Löschablauf und Datenschutz abgleichen; tatsächliche Provider-Vertrags-/Kauf-/Kündigungs-/Widerrufswege, Endgeräte-/SDK-Datenflüsse, AVV-/Übermittlungs-/Aufbewahrungsnachweise und Quelle/Lizenz-Freigaben weiterhin offen. Preise laut ausdrücklicher Betreiberbestätigung: Paddle nur 19,99 EUR/Jahr; Google Play 2,49 EUR/Monat oder 19,99 EUR/Jahr. Historische abweichende Preisangaben nicht als aktuell behandeln. Monitoring V2 und direkter elektronischer FilaLog-Widerruf bleiben deaktiviert. Alle übrigen Freigabevorbehalte aus LEGAL_RELEASE_CHECK.md bleiben erhalten.

## Fortschreibung 22.12.2026 – Schritt 11.8.1 / neue Betreiberentscheidung zur Desktop-Navigation

- 11.7: Betreiber bestätigt anhand zweier Screenshots aus der vorhandenen v1.2, dass die Druckhistorie bereits ausreichende Dropdown-Breiten, Suche, Filter-Reset, aufklappbare Monatsgruppen, Ein-/Mehrfarbanzeige und Druckauftragsdaten besitzt. Kein erneuter Umbau. Die Bestätigung einer bestehenden Funktion erhöht den fortgeschriebenen Prüfstand nicht; gezielte Prüfung im tatsächlichen Release bleibt Teil von Schritt 12.
- 11.8.1: Vollständige Dateien lib/models/print_job.dart, lib/services/inventory_backup_codec.dart und test/services/inventory_backup_codec_test.dart laut Betreiber übernommen. Separater JSON-Codec für vorhandene Backup-Struktur (filaments, jobs, exportDate), Legacy-Stunden und fehlende ältere Spulen-/ID-Felder, Prüfung von Pflichtlisten, Datentypen, IDs, Spuleneinträgen, Farben, endlichen numerischen Werten und Kostenfeldern. Vorgeschlagene Obergrenze 10 MiB pro Datei im Codec; vor Integration Auswirkungen auf große gültige Bestände und verständliche Fehleranzeige prüfen. PrintJob.fromJson erhält die bekannten vorzeichenbehafteten costBreakdown-Schlüssel manualAdjustment und actualProfit, ohne beliebige andere negative Kostenwerte zu akzeptieren.
- Nutzerterminal: 30/30 gezielte Flutter-Tests erfolgreich (13 neue Codec-/Modelltests + 17 wiederholte Kostenrechner-Tests); Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos in storage_service.dart:232/433/434/435; git diff --check erfolgreich. SDK-Update-Hinweis ignorieren, kein Flutter-Upgrade. 1057 + 13 = 1070 (959 automatisiert/technisch + 111 praktisch), Sicherungszähler 4/4. Die bisherige Settings-Import-/Export-Oberfläche verwendet den Codec noch nicht. Keine erfolgreiche Ende-zu-Ende-Import-/Export-Prüfung, keine tatsächliche Wiederherstellung in der Cloud oder Änderung von Nutzerdaten behaupten.
- 11.8.2: Einbindung der validierten Daten in AppState, mit bestehender Sync-Warteschlange, UID-/Sitzungs- und Löschsperren, lokalem Speichern sowie ausstehender Synchronisierung korrekt umgehen. Keine Erfolgsmeldung bei abgebrochenem Export oder nicht bestätigter Speicherung; vor ersetzendem Import klare Bestätigung, bei Fehlern bisherige Daten und Wiederherstellungsmöglichkeiten schützen. Anschließend UI/DE/EN- und praktische Prüfungen im Rahmen von 11.8.3. Kein unkontrolliertes Überschreiben des Cloud-Bestands.

### 11.9.1 – Responsive Hauptnavigation (aus v1.3 vorgezogen)

Ausdrückliche Betreiberentscheidung am 22.12.2026: Die bestehende Navigation soll noch in v1.2.1 auf breiten Webfenstern links statt unten angezeigt werden. Die Vergleichsbilder dienen ausschließlich zur Erläuterung der adaptiven Platzierung, nicht als Vorlage für eine fremde Oberfläche. Eigenes FilaLog-Design, die sechs bisherigen Reiter (Dashboard, Filament, Kosten, Historie, Statistik, Einstellungen), DE/EN, eigene Icons und bestehende Light-/Dark-Farben behalten. Schmale Fenster und Android-Handys behalten die bisherige untere Navigation. Dynamischer Wechsel ohne Neuladen und ohne Wechsel der aktuell offenen Hauptseite. Kein neues Login, keine zusätzlichen Datenerhebungen oder Abhängigkeiten; die bestehende Auswahl- und optionale Monitoring-Logik erhalten (Monitoring V2 weiterhin deaktiviert). Zentraler Ansatz über lib/pages/main_navigation.dart und separaten Navigationswidgets, unter Berücksichtigung von ResponsiveContent (maxWidth 1400), vorhandenen Layouts und der 1000-Pixel-Schwelle im Kostenrechner. Vorschlag: linke Leiste bei einer nutzbaren Breite ab ca. 1280 logischen Pixeln, etwa 200–216 Pixel breit, bei schmaleren Fenstern BottomNavigationBar. Bei der Umsetzung tatsächlichen Platzbedarf, kurze Fensterhöhen, Tastatur-/Fokuszugänglichkeit, SafeArea, DE/EN, hell/dunkel, Wechsel der Fenstergröße, Beibehaltung von Auswahl bzw. Seitenzustand (insbesondere ungespeicherte Eingaben), Sync-Warnbanner und keine zusätzlichen Monitoring-Screen-Ereignisse durch Größenänderung prüfen. Schwelle und Breite sind vorläufige Implementierungsvorschläge, nicht bereits getestet oder fest vorgegeben. Keine Neugestaltung der einzelnen sechs Funktionsseiten und keine neue Funktion aus den Vergleichsbildern. Umsetzung und Tests stehen aus; nach Abschluss 11.8 und 11.9, vor 11.10 (DE/EN-Abschlussprüfung). 11.1 fehlende Dichten und 11.5 Hersteller-Nachbestelllinks bleiben v1.3.

### Bestätigter Sicherungscheckpoint 1070

Die vom Betreiber am 22.12.2026 übermittelten Terminalausgaben bestätigen die Übernahme/Prüfung der Stand-Zeilen in DATA_PROCESSING.md, ROADMAP.md und TEST_STATUS.md und den Diff-Check für docs/. Anschließend wurde die Projektsicherung `FilaLog_FirebaseStudio_Schritt_11_8_1_1070Pruefungen_OK_2026-12-22.tar.gz` erfolgreich erzeugt: 81 MB, GZIP OK, TAR OK, SHA256 `b897d6ac4aebd32b2a46c83f63ce9690b301c94cc1e00fb4dd90fb7557483ec8`. Vorher 447 MB frei, danach 366 MB frei auf /home (98 % belegt). Sicherungszähler jetzt 0/4; Prüfstand unverändert 1070 (959 automatisiert/technisch + 111 praktisch). Die Ausgabe belegt die Archivintegritätsprüfungen, keinen Auszug der einzelnen Dateinamen oder eine Wiederherstellungsprobe. Diese Fortschreibung entsteht erst nach dem Archiv und ist daher nicht als darin enthalten bestätigt. Kein zusätzliches Archiv allein wegen der Dokumentationsfortschreibung erforderlich. Kein neuer Git-Commit/Push, keine Bereinigung, kein Deployment, kein SDK-Update und keine produktive Datenänderung durchgeführt. Nächster fachlicher Schritt: 11.8.2.

Alle offenen rechtlichen Freigabepunkte bleiben bestehen (insbesondere Anwaltsantwort/Kostenangebot, steuerliche ID(s), alte öffentliche Kontolöschungsseite, reale Provider- und Datenschutz-/SDK-Freigaben, Monitoring V2 und direkter Widerruf deaktiviert). Weitere Veröffentlichung nur nach abgestimmter Freigabe. Die Fortschreibung ist keine juristische Prüfung.

### Neue verbindliche Release- und Rechtspflege (Betreiberentscheidung 22.12.2026)

ROADMAP.md enthält nun die maßgebliche aktuelle Übersicht der Schritte 1–13 sowie die Produktplanung für V1.3 (vorhandene Katalog-/Scan-/Wiege-/Nachbestellziele und neue öffentliche Produktwebseite im eigenen FilaLog-Stil) und V2.0 (optionale stufenweise Druckeranbindung, zunächst Machbarkeit und lesender Zugriff, später geprüfter Jobimport und freiwillige automatische Bestandsbuchung). Diese Ideen sind noch nicht implementiert oder getestet. Weitere Hersteller/Adapter, QR/NFC, Importformate, Statistik/Projekt-/Wartungsfunktionen und iOS sind mögliche spätere Aufgaben ohne Kosten- oder Funktionszusage.

Vor Abschluss V1.2.1 verbindlich 12.0.1 Git-Sicherung/Remote-Abgleich nach Freigabe vor kontrollierter Speicherbereinigung 12.0.2; je nach tatsächlichem Platzmangel nach Abstimmung vorziehen. Erst Bestandsaufnahme und sichere externe Ablage/Integritätsprüfung notwendiger Archive, dann konkret freigegebene regenerierbare Dateien bereinigen. Keine unkontrollierte Löschung, insbesondere nicht Quellcode, Katalog-/Lizenzdateien, fremde Projekte, .emu, Schlüssel oder Nutzerdaten. Vor Release finaler Git-/Release-Kandidatenabgleich 12.18 und vollständige Sicherung; keine automatische Deployment-Aktion, kein Flutter-Upgrade.

Datenschutz und Rechtskonformität sind dauerhafte Freigabekriterien: vor Planung und während jeder Umsetzung notwendige Datenflüsse/Empfänger/Sicherheit/Rechtsgrundlagen/Aufbewahrung/Löschung/Einwilligungen/Quellen/Anbieterkosten dokumentieren und prüfen, vor jedem Release und jeder relevanten Aktivierung die aktuellen tatsächlichen Funktionen, Anbieter- und Rechtsanforderungen und Rechtstexte/Store-Datensicherheitsangaben DE/EN abgleichen und notwendige Anpassungen vornehmen (12.16.1). Nach jeder Veröffentlichung am tatsächlichen Web-/Android-/Produktivstand nachprüfen und erforderliche rechtliche oder technische Aktualisierungen/Ergänzungen unverzüglich bearbeiten (13.15); auch zwischen Releases bei relevanten Änderungen und regelmäßig erneut prüfen. Keine Datenerhebung durch geplante Funktionen ohne gesonderte Datenschutz-/Sicherheits-/Kostenfreigabe. Bestehende offene Freigabepunkte, anwaltliche Kosten-/Auftragsklärung, steuerliche ID(s), alte öffentliche Kontolöschseite und deaktiviertes Monitoring V2/direkter Widerruf bleiben erhalten. Keine juristische Freigabe oder neue Quellenprüfung in dieser reinen Planung.

## Aktuelle Fortschreibung 22.12.2026 – Abschluss 11.8.2 bis 11.9.1 (maßgeblich)

Ausgangspunkt ist der bestätigte 1070er-Checkpoint (959 automatisiert/technisch + 111 praktisch, Zähler 0/4). Die früheren Angaben zur noch ausstehenden Backup-Integration und Desktop-Navigation sind historisch. Die Projektdateien wurden in Firebase Studio durch den Betreiber anhand der gelieferten vollständigen Dateien und SHA256-Prüfsummen übernommen. Die tatsächlichen Tests sind durch seine Terminalausgaben bzw. praktische Bestätigungen belegt, nicht durch einen zusätzlichen vollständigen Projektlauf des Assistenten.

| Schritt | Bestätigter Umfang | Neue technisch/automatisiert | Neue praktisch | Gesamt | Sicherungszähler |
|---|---|---:|---:|---:|---:|
| 11.8.2 | AppState-Integration; 72/72 gezielte Tests, davon 15 neue und 57 wiederholte | 15 | 0 | 1085 | 1/4 |
| 11.8.3 | Datei-/UI-/Sitzungsschutz, DE/EN; nach Widgettest-Korrektur 94/94 Gesamtprüfung, davon 22 neue und 72 wiederholte; sechs praktische Backup-Prüfungen im vereinbarten Webumfang | 22 | 6 | 1113 | 2/4 |
| 11.9 | Vier Analyzer-Infos bereinigt; 64/64 Storage-/AppState-Tests, davon 3 neue und 61 wiederholte; Analyzer ohne Beanstandungen | 3 | 0 | 1116 | 3/4 |
| 11.9.1 | Responsive Navigation; 26/26 (10 neue Navigationstests + 16 wiederholte Backup-Widgettests), anschließend Designkorrektur | 10 | 0 | 1126 | 4/4 nach praktischer Bestätigung |
| 11.9.1 Design/Praxis | 12/12 Navigationstests (2 neue Kontrast-/Schriftprüfungen, 10 Wiederholungen); sieben praktische Navigationsprüfungen einschließlich der abschließend bestätigten Light-/Dark-Optik | 2 | 7 | 1135 | 4/4 |

Kumulativ 1070 + 52 neue technisch/automatisierte Prüfungen + 13 neue praktische Prüfungen = 1135 (1011 automatisiert/technisch + 124 praktisch). Die gezielten Wiederholungs- und Korrekturläufe werden nicht erneut addiert; insbesondere werden die zuvor gesondert bestätigten 16 korrigierten Backup-Widgettests nicht zusätzlich zur Gesamtprüfung gezählt. Sicherungszähler 4/4; die optische Korrektur innerhalb 11.9.1 ist kein eigener Sicherungsschritt. Die Zählung ist fortgeschriebener Projektnachweis, nicht die Anzahl in einem einzigen Testlauf. Das 1070er-Archiv ist weiterhin die letzte bestätigte Gesamtsicherung; ein neues 1135er-Archiv ist noch nicht erstellt.

### 11.8.2 / 11.8.3 – Backup-Integration und Bedienung bestätigt

- 11.8.2: lib/state/app_state.dart, lib/state/app_state_dependencies.dart, lib/services/inventory_backup_cloud_limits.dart und test/state/inventory_backup_import_test.dart. Der aktuelle Bestand wird mit den validierten Daten nach ausdrücklicher Bestätigung vollständig ersetzt, nicht zusammengeführt. Einmaliges Bestätigungsticket mit Sitzungs-/UID-/Löschgeneration, Inventarfingerprint und AppState-Identität; Sperren, bestehende Save-Warteschlange und Revisionskontrolle berücksichtigen. Backup-Daten nicht innerhalb einer anderen Sitzung veröffentlichen; Wiederherstellung nur nach bestätigter Speicherung als erfolgreich melden. Bei unklarer Cloud-Schreibung bestehende UID-gebundene Wiederherstellungssicherung und Schreibsperre nutzen, nicht ungeprüft erneut importieren. Konservativer Cloud-Größenvorabtest für das bestehende Ein-Dokument-Schema: 900 KiB geschätzte Felddaten, keine Garantie der Serverannahme.
- 11.8.3: lib/pages/settings_page.dart, lib/widgets/settings/backup_settings_card.dart, lib/services/inventory_backup_file_service.dart, lib/state/app_state.dart, lib/l10n/app_de.arb und app_en.arb mit passenden Tests. FilePicker (bereits vorhandene Abhängigkeit) für JSON-Auswahl und -Export, begrenztes Stream-Lesen bis zum Codec-Limit von 10 MiB. DE/EN-Ersatzdialog zeigt vorhandene und eingehende Mengen (Filamente/Druckaufträge), warnt auch bei leerem Backup, empfiehlt vorherigen Export, verlangt eine ausdrückliche Bestätigung; Abbruch verändert den Bestand nicht. Browser-Download wird als Übergabe an den Browser und nicht als bestätigte lokale Speicherung bezeichnet. Lokalisierte Status-/Fehleranzeigen und Schutz bei Widget-/Sitzungswechsel; zwei zusätzliche AppState-Tests decken das Zeitfenster zwischen Abmeldung und Auth-Ereignis einschließlich Cloud-Recovery-Daten ab.
- Die ARB-Dateien wurden mit flutter gen-l10n verarbeitet. Der erste kombinierte Widgettestlauf hatte drei fehlgeschlagene Fälle in der asynchronen Teststeuerung; der korrigierte vollständige Test (test/widgets/settings/backup_settings_card_test.dart) wurde übernommen und bestand 16/16. Anschließend 94/94 im gemeinsamen Lauf (Import, AppState, Codec, Storage, Dateiservice und Widget). Analyzer zu diesem Zeitpunkt nur vier bekannte Infos, Diff-Check erfolgreich. Keine fehlgeschlagenen oder wiederholten Testfälle zusätzlich zählen.
- Sechs praktische Backup-Prüfungen im bislang vereinbarten Webumfang bestätigt. Screenshots dokumentieren u. a. den deutschen Bestätigungsdialog mit unterschiedlichen Bestandszahlen, die Ablehnung einer ungültigen Datei ohne Bestandsänderung laut UI und die englische Ersatzwarnung. Die praktische Bestätigung umfasst nicht automatisch alle Cloud-Randfälle, Geräte, reale Netzwerkabbrüche oder beliebig große Bestände; reale Android-Dateiauswahl/-speicherung, vollständiger Plattform-/Cloud-Regressionstest und tatsächlicher Release-Kandidat bleiben in Schritt 12 zu prüfen.

### 11.9 – Analyzer-Bereinigung

lib/services/storage_service.dart: vier bisherige use_null_aware_elements-Hinweise beseitigt; optionale Metadaten weiterhin nur bei Nicht-null enthalten (Revision 0 und vorhandene Werte erhalten, Reihenfolge beim Matching/Serialisieren unverändert). test/services/storage_service_null_aware_metadata_test.dart: drei zusätzliche Regressionstests. Nutzerterminal: SHA256 der beiden Dateien OK, flutter analyze --no-pub: „No issues found!“ (3,2 s); 64/64 gezielte Speicher-/AppState-Tests erfolgreich, git diff --check OK. Kein Flutter-/Dart-/Abhängigkeitsupgrade. Der zuvor wiederholt dokumentierte Analyzer-Stand mit vier Infos ist historisch.

### 11.9.1 – Responsive Hauptnavigation und Designkorrektur

- Dateien: lib/pages/main_navigation.dart, neues lib/widgets/navigation/adaptive_main_navigation.dart und test/widgets/navigation/adaptive_main_navigation_test.dart. Die sechs vorhandenen Ziele Dashboard, Filament, Kosten, Historie, Statistik und Einstellungen behalten ihre Reihenfolge, Seite, Übersetzung und Icons. Umsetzung zentralisiert und modular; keine Neugestaltung der einzelnen Inhalte und kein neuer Home-Reiter (öffentliche Produktwebseite bleibt V1.3).
- Tatsächliche Schwelle: Web ab 1200 logischen Pixeln verfügbare Breite linke Seitenleiste mit 200 Pixeln; darunter bestehende BottomNavigationBar. Native Android-Layouts behalten weiterhin die untere Navigation auch bei größerer Breite. ResponsiveContent max. 1400 bleibt bestehen. Stabile Position des aktiven Seitenwidgets im Elementbaum beim Größenwechsel, kein zusätzlicher Aufruf des Seitenauswahl-Callbacks allein durch Resize; vorhandenen Sync-Warnbanner und Monitoring-Aufrufpfad beibehalten, keine Aktivierung von Monitoring V2. Seitenwechsel selbst behalten die bisherige Logik; keine neue dauerhafte Zustandsspeicherung aller sechs Seiten. Seitenleiste ist scrollbar für geringe Fensterhöhe.
- Nach Screenshots und Betreiberwunsch ausschließlich Desktop-Optik angepasst: Light Mode mit dem gleichen hellblaugrauen Seitenhintergrund (#E9EEF5), dunklen Labels/Icons und blauem aktiven Reiter, Dark Mode mit vorhandener dunkler Sidebar-Oberfläche (#111118), weißen inaktiven Labels/Icons und hellerem Lila für den aktiven Reiter (#C4B5FD). Beschriftungen 16 logische Pixel, Gewicht w600 bzw. w700 aktiv. Mobile Farben/Navigation unverändert. Zwei zusätzliche Widgettests prüfen Farben, Schriftstärke und rechnerischen Textkontrast (mindestens 4,5:1 im geprüften Standardzustand); keine vollständige Barrierefreiheitszertifizierung.
- Erstlauf 26/26 (10 neue + 16 bekannte), korrigierter Navigationslauf 12/12 (2 zusätzliche + 10 bekannte), SHA256 jeweils OK, Analyzer ohne Beanstandungen, git diff --check erfolgreich. Letzter Analyzer dauerte 122,4 s, Navigationstest 9 s. Dies ist keine vollständige Release-Regression.
- Betreiber bestätigte sieben Szenarien: maximierte Webansicht links; schmales Browserfenster unten; sechs Ziele erreichbar; ungespeicherte Eingaben im Kostenrechner beim Größenwechsel erhalten (Screenshots zeigen dieselben Werte); Light/Dark nach optischer Korrektur abschließend positiv bestätigt; DE/EN-Umschaltung; Erreichbarkeit/Scrollen in geringer Fensterhöhe nach Betreiberangabe (zusätzlich automatisiert geprüft; Screenshots zeigen nicht jede Prüfung). Keine eigenständige praktische Android- oder umfassende Tastatur-/Screenreaderprüfung behauptet. Endgültige Plattform-/Responsive-Regression bleibt 12.14/12.15.

### Checkpoint und nächste Schritte

Letzter bestätigter Speicherstand: 341 MB auf /home, 98 % belegt. Speicherproblem vor weiteren aufwendigen Tests/Builds und vor dem 4/4-Archiv lösen. Zunächst diese Dokumentation übernehmen und Diff-/Standprüfung durchführen. Nur lesende Bestandsaufnahme (df/du, alte Projektarchive, Git-Status/Diffs und Workflow-Konfiguration) vornehmen. Bei diesem Platzblocker dürfen die bereits vorgesehenen Schritte 12.0.1/12.0.2 in Abstimmung vor 11.10 vorgezogen werden: Git-Vorsicherung und Remote-/Workflow-Abgleich erst nach Freigabe, vor konkreter Bereinigung; notwendige alte Archive vorher extern nachweislich sichern und SHA256/Integrität prüfen. Keine doppelte Archivkopie auf dem knappen Home-Dateisystem; erst nach ausreichendem freien Speicher und Freigabe neues vollständiges Archiv erstellen und Integrität sowie SHA256 bestätigen. Sicherungszähler erst danach 0/4. Alte Archive, fremde Projekte, Nutzerdaten, .emu, Git-Historie, Quell-/Katalog-/Lizenzdateien, Schlüssel nicht ungeprüft löschen. Noch kein neuer Commit, Push, Deployment, Flutter-Upgrade oder eine Speicherbereinigung erfolgt. Nach bestätigtem Checkpoint: 11.10 (DE/EN-Abschlussprüfung), danach restliche 12 und 13 wie verbindliche Roadmap.

Datenschutz und Rechts-/Anbieter-Freigaben einschließlich Anwaltsantwort, geeigneter steuerlicher Angaben, alter öffentlicher Kontolöschseite und tatsächlich notwendiger Rechtstext-/SDK-/Provider-Anpassungen sind weiterhin offen; keine juristische oder produktive Freigabe. Monitoring V2 und direkter elektronischer FilaLog-Widerruf bleiben im dokumentierten Entwicklungsstand deaktiviert. Kein Produktivstatus neu verifiziert. Laufende Rechtspflege vor/nach jeder Veröffentlichung und bei relevanten Änderungen bleibt verbindlich. V1.3: öffentliche Informations-/Home-Seite, Hersteller-Materiallinks, Barcode-/Leerspulenfunktionen und Dichtedaten. Eigene QR-Etiketten und NFC frühestens V1.4 bzw. noch später nach Machbarkeit und Betreiberentscheidung; iOS ausdrücklich weit nach hinten, nur erwägen wenn Web/Android stabil und wirtschaftlich tragfähig sind und Aufwand, Geräte-/Store-Kosten und Tests abgestimmt wurden. V2.0 optionale, stufenweise Druckeranbindung bleibt Zielrichtung, keine neue Funktion in diesem Arbeitspaket.

### Letzte technische und praktische Nachweise (Übernahme am 22.12.2026)

| Prüfblock | Nutzerterminal / Nachweis |
|---|---|
| 11.8.2 Import, AppState, Codec, Storage | 72/72, Analyzer 4 bekannte Infos, Diff OK |
| 11.8.3 gen-l10n, Widgettest-Korrektur | korrigierte Datei-SHA OK; 16/16 gezielt, Diff OK |
| 11.8.3 kombinierte Backup-Gesamtprüfung | 94/94, Analyzer 4 bekannte Infos, Diff OK |
| Backup-Praxis | 6 bestätigte Prüfungen, einschließlich der dokumentierten Warn-/Fehler-/Sprachscreenshots |
| 11.9 Storage/AppState | 64/64, Analyzer 0/0/0, Diff OK |
| 11.9.1 Navigation/Backup | 26/26, Analyzer 0/0/0, Diff OK |
| 11.9.1 Design | 12/12, Analyzer 0/0/0 (122,4 s), Diff OK |
| Navigation-Praxis | 7 bestätigte Szenarien einschließlich der abschließenden Light-/Dark-Screenshots |
| Speicher | /home 341 MB frei, 98 % belegt |

Letzter Zielstand der übernommenen Navigationsdateien (SHA256 laut Nutzerterminal):
- lib/pages/main_navigation.dart: 5cab3efe831d347444b4f819f6a24cfd7ba90bafcdd83316448f9817b477622a
- lib/widgets/navigation/adaptive_main_navigation.dart: cbf0fad9ad419442892f3469b00549f34d7c764242ea5e86ce28f4629a28dff2
- test/widgets/navigation/adaptive_main_navigation_test.dart: 4f27df8876400007e7c28ee26eb8a88defff9debb82221452e119fe0fa58fea4

Nicht zusätzlich ausgeführt: vollständige Flutter-/Backend-/Rules-/Emulatorregression, Android-/Web-Release-Build, tatsächlicher WASM-Build, produktive Provider-/Drucker-Integration. Kein neuer Git-Abgleich oder Produktionsdeployment. Nächster Prüfblock erst nach aktualisierter Doku und Speicher-/Sicherungscheckpoint.
