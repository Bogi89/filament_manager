# FilaLog – Teil 1: Gesamtprojekt und Roadmap
Stand: 09.12.2026 | 509 fortgeschriebene Prüfungen (502 automatisiert/technisch + 7 historisch praktisch) | Abschlussregression 476/476 | Sicherungszähler vor Dokumentationsübernahme 1/4 | Schritt 6.7.7

## Abschlussstand 09.12.2026
- 6.5 abgeschlossen: zwei sequenzielle Web-Integrationstests, gleicher Browserkontext und Origin, neuer Tab/frischer App-Runtime. Persistenter Profilmarker, leerer Gastbestand, erneute Registrierung derselben E-Mail, neue UID, Trial-Erhalt, Emulator-Verifizierung, leerer Bestand und keine alten UID-Backups geprüft. Beide Läufe erfolgreich, Exit 0. Kein vollständiger Browserprozess-Neustart, keine echte E-Mail-Zustellung.
- Änderungen in 6.5: tools/filalog_emulator/run_integration_test.js, integration_test/account_deletion_test.dart, integration_test/account_restart_registration_test.dart. Explizites Chromium-Profil und Wiederverwendung des alten Tabs verursachten Testinfrastrukturfehler; neuer Tab und Prozessbereinigung erfolgreich. Keine produktive App-Datei in 6.5 geändert. Nachlauf: keine Chrome/Chromium/ChromeDriver-Prozesse, /dev/shm 64 MB frei.
- 6.6 abgeschlossen im vereinbarten Prüfumfang: sechs Recovery-Emulatortests und 92 Flutter-Tests erneut bestanden; keine Dateiänderungen. Expired/Unverified über bestehende automatisierte Abdeckung, keine zusätzliche praktische Google-Reauth, tatsächliche HTTP-Unterbrechung oder zeitgesteuerte Scheduler-Ausführung nachgewiesen.
- 6.7.1–6.7.6 abgeschlossen: Flutter 293, Backend 152, Firestore-Regeln 24, Lösch-/Recovery-Emulator 7 (1+6), zusammen 476/476. Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos. Web Release 57,8 s erfolgreich, WASM dry run erfolgreich. Kein echter WASM- oder Android-Build.
- 509 ist fortgeschriebener Prüfstand, kein einzelner Testlauf. Wiederholungen nicht erneut addiert. Letzte bestätigte Sicherung 508; neue Sicherung und Git-Abgleich noch offen. Monitoring V2 im Entwicklungsstand disabled; Live-Konfiguration nicht verifiziert. Kein Deployment.
- Nächste Schritte: 6.7.7 Dokumentationsübernahme, 6.7.8 TAR.GZ-Sicherung, 6.8 Git-Status/Commit/Push/Remote-Abgleich, 7 Google Play Billing, 8 Paddle, 9 Monitoring V2, 10 Rechtstexte, 11 Restfunktionen, 12 Releaseprüfungen, 13 Veröffentlichung. Nur Reihenfolge der Zahlungsarbeitspakete getauscht.

## Verbindlicher Auftrag an den nächsten Chat
Release v1.2 zeitnah abschließen. Seit Wochen Sicherheitsarbeit; keine abgeschlossenen Bereiche ohne konkreten neuen Fehler erneut aufrollen. Keine Testinfrastruktur als Selbstzweck. Bestehende Paddle-/Play-/Monitoring-Implementierungen gezielt absichern, nicht neu entwickeln. Zusammengehörige Arbeiten bündeln, zielgerichtete Tests, Regression an Meilensteinen. Bei Blockern kurz Ursache, kleinste tragfähige Lösung und Release-Relevanz klären; optionale Verbesserungen dokumentieren und nur nach Freigabe verschieben. Rechtliche Dokumentation parallel fortführen. Vollständige Dateien mit Pfaden als ZIP, manuelle Übernahme, ein Terminalbefehl und Ergebnis abwarten. Keine Git-/Deploy-/SDK-/CLI-/Monitoring-Änderung ohne Freigabe. Sicherung nach vier tatsächlichen abgeschlossenen Änderungen; Korrekturversuche nicht separat zählen. Keine Löschung fremder Projekte oder .emu. Chatwechsel bei Bedarf mit drei aktualisierten Dokumenten. Retro Collection vorerst pausiert; separat Git sichern und verifizieren vor etwaiger Löschung, nicht Teil dieses Releases.

## Aktueller Stand
Entwicklung 1.2.1+13, Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos, Web Release erfolgreich, praktische UI-Kontolöschung und Bestandslöschung erfolgreich. Android, echtes WASM, echte Zahlungen und Rechtsfreigabe offen. Monitoring V2 disabled im Entwicklungsquellcode. 509 ist fortgeschriebener Prüfstand, kein einzelner Gesamtlauf. Letzte bestätigte Sicherung (508) 88 MB, GZIP/TAR und identische Projektkopie bestätigt. Git zuletzt 02.12. bestätigt, spätere Änderungen nicht gepusht.

## Historischer Projektkontext
## 1. Projektidentität und Ziel
FilaLog ist eine Filament- und Druckkostenverwaltung für 3D-Drucker-Nutzer. Flutter/Dart, Android und Web (https://filalog.de), iOS später. Paket de.filalog.app; Dart-Paket filament_manager_v2. Firebase Auth, Firestore, Hosting und Cloud Functions; Google Play Billing und Paddle für Premium. Entwicklung in Firebase Studio, Repository ~/filament_manager, Branch beta-cache-fix, https://github.com/Bogi89/filament_manager. Deutsch und Englisch. Gastmodus ohne verpflichtendes Konto; registrierte Nutzer mit Cloud-Synchronisierung. Ziel ist eine zuverlässige, wirtschaftlich tragfähige App, nicht ein möglichst großer Funktionsumfang vor dem Release.

## 2. Historische Roadmap (rekonstruiert aus früheren Arbeitsständen)
Die Phasen wurden im Laufe der Entwicklung mehrfach neu nummeriert. Die folgenden historischen Pläne sind keine Behauptung, dass jeder damalige Einzelpunkt bereits abgeschlossen ist.

| Ursprüngliche Phase (Juli 2026) | Inhalt | Heutige Einordnung |
|---|---|---|
| 1 | Add Filament fertigstellen | Kernfunktion vorhanden; spätere Erweiterung Multi-Spulen |
| 2 | Design Add Filament | Grundfunktion vorhanden; weitere UX-Optimierung möglich |
| 3 | Dashboard, Kosten, Historie, Statistik, Einstellungen | Kernbereiche vorhanden; v1.2 erweitert sie |
| 4 | Gast, E-Mail, Google, Firebase | Implementiert; Sync geprüft; Kontolöschung bis 6.7.6 geprüft |
| 5 | Backup/Restore JSON | Lokale Sicherungsmechanismen vorhanden; vollständiger aktueller Restore-Test nicht belegt |
| 6 | Fehlerbereinigung, Tests, Store-Assets, Name, Google Play, Web, Release | App veröffentlicht; neue Release-Prüfung offen |

Frühere Architekturarbeiten: EditableTemperature, SectionCard, InventoryCostSection, getrennte Desktop-/Mobile-Layouts; Refactoring von FilamentSection und PrintSettingsSection. Die zeitweise umfassende Auslagerung aus add_filament_page.dart wurde nicht pauschal als erfolgreich übernommen. Keine erneute Umstrukturierung ohne konkreten Bedarf. Historie: Farbpunkte, PageHeader, Monatsgruppen, persistierte Auf-/Zuklappzustände waren Arbeitsziele; exakter Abschluss jedes historischen Unterpunkts nicht erneut verifiziert. Bekannter späterer UI-Punkt: Historie-Dropdown zu schmal.

Weitere historische v1.0-Phasen (August): 1 Rechtliches, 2 Über, 3 Support, 4 Login/Registrierung/Firebase/Cloud, 5 finale Tests, 6 Play Store. Rechtliches muss für v1.2 neu geprüft werden. Keine historische Phasennummer mit der aktuellen Kontolösch-Roadmap verwechseln. Grundsatz seit August: notwendige Release-Inhalte zuerst, Feintuning danach.

## 3. Releases und Nutzung
- v1.0: erste Veröffentlichung; exaktes Datum hier nicht unabhängig bestätigt.
- v1.1: Filamentkatalog und Temperaturprofile. Historisch als live dokumentiert: v1.1.0+9; v1.1.1+11 am 13.10.2026 eingereicht (SDK 36). Aktueller Store-Status nicht live abgefragt.
- Git-Historie enthält v1.2.0+12 und Vorbereitung v1.2.1; pubspec des geprüften Entwicklungsarchivs: 1.2.1+13. Git-Commit ist kein Nachweis eines veröffentlichten Builds.
- Historischer Nutzungsstand 05.11.: über 100 Gaststarts, sechs registrierte E-Mails (zwei eigene, vier externe). Keine aktuelle Nutzerzahl daraus ableiten.
- Wirtschaftliches Ziel: mindestens ein zahlender Nutzer bis Jahresende 2026. Premium-Preise nach bisherigem Plan: 19,99 EUR/Jahr, 2,49 EUR/Monat; Paddle-Jahresabo und Play-Monatsabo im aktuellen Prüfplan. Tatsächliche Store-Angebote, Steuern, Gebühren und Erlöse separat prüfen. Keine bestätigte aktuelle Zahl zahlender externer Kunden.
- Monitoring-Kosten: Ziel 0 EUR, maximal unter 5 EUR (bisheriger Zielrahmen, keine Kostengarantie). Keine Nutzerprofile oder Passwörter im Monitoring. Kein DAU/WAU/MAU-Jargon in der Admin-UI.

## 4. Verbindliche v1.2-Roadmap (Stand Oktober, fortgeschrieben)
| Punkt | Status / nächste Aktion |
|---|---|
| 1 Spulenanzahl Dashboard/Filament-Tab | umgesetzt laut Projektstand |
| 2 Dichteintegration | Web und dichtebasierte Berechnung umgesetzt; 452 fehlende Katalogdichten historisch offen, Quellen/Lizenzen prüfen |
| 3 Erweiterter Druckkostenrechner | dichtebasiert umgesetzt; optionale Verschleiß-/weitere Kosten als ursprüngliches Ziel, Detailumfang vor Release prüfen |
| 4 Flutter/Android-Kompatibilität, 16-KB-Seiten | Android-Releaseprüfung noch offen; keine SDK-Upgrades ohne Freigabe |
| 5 Versionsanzeige | Git-Historie belegt automatische Anzeige/Versionsverlauf; Splash-Altanzeige bei Release prüfen |
| 6 xNn-Herstellerlink | Status nicht eindeutig belegt, prüfen |
| 7 Mehrere Spulen mit individuellen Restgewichten | umgesetzt, Anlege-Reihenfolge |
| 8 Spulenauswahl bei Druckjobs/Bestandsänderung | umgesetzt laut Arbeitsstand; abschließende Regression inklusive Rückbuchung |
| 9 Farbpunkte im Kostenrechner | vorgesehen; finalen UI-Stand prüfen |
| 10 Web-/Android-Tests | Web-Teil mehrfach erfolgreich; Android und verbleibende E2E-Sonderfälle offen |
| 11 Master-Katalog (Dichte, Barcode, Temperaturen, Spulengewicht) | fortlaufend; Quellen/Lizenzen und Datenqualität offen |

Weitere v1.2-Arbeiten: Dashboard-Warnungen/kritische Filamente, Quick Actions und Statistik; Gast-zu-Konto-Sync abgesichert; Kontolöschung und Sicherheit; Zahlungsabwicklung; Monitoring 2.0; Rechtstexte DE/EN. Multi-Spulen und Druckkostenrechner nicht ohne neuen Fehler erneut aufrollen.

## 6. Katalog und langfristige Entwicklung
Masterdatei tools/filament_density/filalog_community_gesamt_v3.json. Historische Stände Ende Oktober: 51.412, später 51.060/51.055 Datensätze; 4.705 fehlende Color-Werte; 6.115 Abweichungen in 515 Gruppen, 2.651 auffällige Einträge. Nicht als aktuelle Zählung ausgeben. Pflichtfelder Brand, Material, Variant, Color, Hex; Variant Basic bei fehlender Serie; Mehrfarbig intern mit „ + “. Francofil 336 korrigiert, Gizmo Dorks 73, Creality Hyper 54; Protopasta 286 Vorschläge/157 Gruppen historisch offen. Export 37 Hersteller, ca. 8.519 Einträge. Katalog-Arbeitsdateien bewusst nicht im neuen Git-Commit. Quellen, Lizenzbedingungen, Namens-/Farbnormalisierung und aktuelle Zahlen separat prüfen.

v1.3: Barcode-Scanner, Produktzuordnung, Leerspulengewicht und Restgewicht durch Wiegen; fehlende Dichten. Scanner und externe Datenquellen hinsichtlich Kosten und Lizenzen prüfen. Historisch vorgesehene farbige 3D-Spulen, NFC, weitere Sprachen, Komfortfunktionen, Nutzerfeedback, Druckerverwaltung, Lagerverwaltung und Leerspulen-Datenbank bleiben langfristige Ideen. Frühere v2.0-Planung NFC/Cloud-Sync ist historisch; Cloud-Sync wurde vorgezogen. Keine festen Release-Termine oder Zusage aller Ideen. iOS später, Web ermöglicht bereits plattformübergreifenden Zugang.

## 7. Arbeitsregeln
Vollständige Dateien, keine Teilcodes; modular, nachvollziehbar, produktionsfähig. Vor Änderungen Originaldateien und Abhängigkeiten prüfen, Fehlerquellen und Architektur kurz erklären. Kleine Schritte, ein Terminalbefehl pro Schritt, Ergebnisse abwarten. ZIP mit vollständigen betroffenen Dateien und exakten Pfaden; Nutzer übernimmt manuell in Firebase Studio. Keine eigenständige ZIP-Übernahme, kein Git/Deployment/SDK-Upgrade ohne Freigabe. Kumulative Sicherung nach vier tatsächlichen Änderungen; Sicherungen nicht mit Git verwechseln. Keine Daten löschen, die anderen Projekten gehören. Rechtliche Fakten laufend dokumentieren. Teil 2 enthält den konkreten Wiedereinstieg, Teil 3 die technische Rechtsgrundlage.

## Vollständige aktuelle 13-Schritte-Roadmap (Grundlage Nutzerfassung 07.12., aktualisiert)
2. Ursprüngliche Roadmap für FilaLog v1.2
Das sind die allgemeinen Funktionsänderungen, die wir für Version 1.2 vorgesehen hatten, bevor wir mit der umfangreichen Sicherheitsüberarbeitung begonnen haben.
Nr.	Aufgabe	Status
1	Spulenanzahl im Dashboard und Filament-Tab	🟢
2	Integration der Materialdichte in g/cm³	🟢
2.1	Fehlende 452 Materialdichten im Katalog ergänzen	⚪
2.2	Quellen und Datenlizenzen prüfen	⚪
3	Erweiterter dichtebasierter Druckkostenrechner	🟢
4	Flutter-/Android-Kompatibilität	🟡
4.1	16-KB-Speicherseiten abschließend prüfen	⚪
5	Korrekte Versionsanzeige inklusive Splashscreen	⚪
6	Herstellerlink xNn korrigieren	⚪
7	Mehrere Spulen mit individuellen Restgewichten anlegen	🟢
8	Explizite Spulenauswahl bei Druckaufträgen	🟢
9	Farbpunkte im Druckkostenrechner	⚪
10	Abschließende Web- und Android-Tests	⚪
11	Erweiterter Master-Filamentkatalog	🟡

Die abgeschlossenen Funktionen müssen vor der Veröffentlichung noch gemeinsam im Rahmen der Release-Regression überprüft werden.
3. Sicherheitsüberarbeitung und Kontolöschung
Schritt 1 – Lokale Datensicherheit
Abgeschlossen
Aufgabe	Status
Lokale Datensicherung überprüfen	🟢
Gastdaten und registrierte Kontodaten trennen	🟢
Benutzerbezogene Cloud-Sicherungen bereinigen	🟢
storage_service.dart absichern	🟢
Lokale Sicherungen nach Kontolöschung entfernen	🟢
Automatisierte Storage-Tests	🟢

Schritt 2 – AppState und Synchronisierung
Abgeschlossen
Aufgabe	Status
Gast-zu-Konto-Synchronisierung korrigieren	🟢
AppState während Kontolöschung sperren	🟢
Laufende Speichervorgänge berücksichtigen	🟢
Neue Speichervorgänge während Löschung verhindern	🟢
Benutzerwechsel absichern	🟢
Veraltete asynchrone Rückmeldungen verhindern	🟢
AppState-Abhängigkeiten modular auslagern	🟢
Automatisierte Tests	🟢

Schritt 3 – Serverseitige Kontolöschung
Implementiert und automatisiert geprüft
Schritt	Aufgabe	Status
3.1	Serverseitige Kontolöschung	🟢
3.2	Firestore-Regeln und Löschsperren	🟢
3.3	Flutter-Kontolöschungsservice	🟢
3.4	Recovery-System für unterbrochene Löschungen	🟢
3.5	Startup-Gate und Wiederherstellung	🟢

Dabei wurden unter anderem folgende Sicherheitsmechanismen umgesetzt:
- Erneute Authentifizierung vor der Kontolöschung.
- Serverseitige Prüfung der Benutzer-UID.
- Maximal fünf Minuten alte Authentifizierung.
- Schutz vor parallelen Löschvorgängen.
- Schutz vor erneutem Schreiben bereits gelöschter Benutzerdaten.
- Bereinigung zugeordneter Firestore-Daten.
- Entfernung zugeordneter Monitoring-Daten.
- Bereinigung lokaler benutzerbezogener Sicherungen.
- Wiederaufnahme unterbrochener Löschvorgänge.
- Geschützte Abfrage des Löschstatus.
- Entfernung des Firebase-Auth-Kontos.
- Berücksichtigung weiterhin aufzubewahrender Zahlungsdaten.
Praktische Prüfung in Schritt 6.1–6.4 erfolgreich; Neustart/Neuregistrierung und verbleibende Sonderfälle offen.
Schritt 4 – Benutzeroberfläche der Kontolöschung
Abgeschlossen
Schritt	Aufgabe	Status
4.1	AppState-Übergabe und Sitzungswechsel	🟢
4.2	Kontolöschungscontroller	🟢
4.3	Fünf modulare Kontolöschungswidgets	🟢
4.4	Kontolöschungsseite	🟢
4.5	Deutsche und englische Übersetzungen	🟢
4.6	Controller-, Widget- und Seitentests	🟢
4.7	Gesamtregression, Analyzer und Web-Build	🟢

Abgeschlossen am 02.12.2026.
Schritt 5 – Integration in FilaLog
Abgeschlossen
Schritt	Aufgabe	Status
5.1	Bestehende Einstellungen analysieren	🟢
5.2	Authentifizierung und Navigation prüfen	🟢
5.3	Übersetzungen und Sicherheitsanforderungen	🟢
5.4	Kontolöschung in FilaLog integrieren	🟢
5.4.1	Gemeinsamer Kontolöschungszugang	🟢
5.4.2	Modulare Kontoeinstellungen	🟢
5.4.3	Integration in die Einstellungen	🟢
5.4.4	Integration bei abgelaufenem Testzeitraum	🟢
5.4.5	Integration bei nicht bestätigter E-Mail	🟢
5.4.6	Premium- und Kündigungshinweise DE/EN	🟢
5.5	Controller- und Widget-Tests	🟢
5.6	Vollständige Regression	🟢
5.7	Abschluss und Projektsicherung	🟢

Damit existieren drei unterschiedliche Zugänge zur Kontolöschung.

Auch Nutzer mit abgelaufenem Testzeitraum oder nicht bestätigter E-Mail können somit auf die Kontolöschungsfunktion zugreifen.

Abgeschlossen am 03.12.2026 mit einem fortgeschriebenen Prüfstand von 471.

4. Schritt 6 – Praktische Kontolöschung
Aktueller Arbeitsbereich
Schritt 6.1 – Isolierte Testumgebung
Schritt	Aufgabe	Status
6.1.1	Firebase-Konfiguration analysieren	🟢
6.1.2	Firebase Functions analysieren	🟢
6.1.3	Authentifizierung und externe Dienste prüfen	🟢
6.1.4	Isolierte Testumgebung vorbereiten	🟢
6.1.5.1	App-Umgebungsschalter	🟢
6.1.5.2	Separate Firebase-Initialisierung	🟢
6.1.5.3	Backend für Emulatorbetrieb vorbereiten	🟢
6.1.5.4	Separaten Web-Testbuild erstellen	🟢
6.1.5.5	Externe Zahlungsfunktionen im Testbetrieb sperren	🟢
6.1.5.6	Statische Sicherheitsprüfungen	🟢
6.1.6	Praktischer Browser-Starttest	🟢

Wir verwenden ein separates Firebase-Demoprojekt, damit keine echten Benutzerkonten für diese Löschtests verwendet werden.
Schritt 6.2 – Praktischer Backend-Löschtest
9 von 9 Prüfungen bestanden
Prüfung	Status
Testkonto erstellen	🟢
Testzeitraum initialisieren	🟢
Firestore-Testdokument kontrollieren	🟢
Erneute Authentifizierung	🟢
Kontolöschung ausführen	🟢
Löschstatus completed bestätigen	🟢
Falschen Statusschlüssel abweisen	🟢
Entfernung des Firestore-Dokuments	🟢
Entfernung des Auth-Kontos und Anmeldung verhindern	🟢

Dieser Teil funktioniert bereits vollständig.

Die serverseitige Kontolöschung wurde tatsächlich im Emulator ausgeführt und nicht lediglich simuliert.
Schritt 6.3 – Praktische Kontolöschung über die Benutzeroberfläche: ABGESCHLOSSEN 08.12.2026
6.3.1–6.3.5: Browserprobe, ChromeDriver, Flutter integration_test, Release-Test, asynchrone Steuerung, Controller-Eingabe und Scrollnavigation. 6.3.5d.35 erfolgreich: Login, Dashboard, Einstellungen (Index 5), Kontokarte, Löschseite, Abo-Hinweis, Passwort, Checkbox, Löschung, Welcome, Firestore/Auth entfernt, Anmeldung abgewiesen. 6.3.6 Sicherung 507 Prüfungen, 88 MB, geprüft. Physische Tastatureingabe nicht getestet.

Schritt 6.4 – Vollständigkeit der Datenlöschung: ABGESCHLOSSEN 08.12.2026
6.4.1 bestehende Backend- und Recovery-Tests abgeglichen; 6.4.2/3 Storage/AppState-Tests abgeglichen; 6.4.4/5 Models und Bestandsmethoden geprüft; 6.4.6 erweiterter Integrationstest; 6.4.7 Analyzer; 6.4.8 erfolgreicher Web-Test mit zwei Spulen, Druckauftrag, Cloud-Bestand und lokalen UID-Sicherungen. Keine produktive Datei geändert. Verknüpfte Monitoring-/Zahlungsdaten durch vorhandene Backend-Tests abgedeckt, keine echten Abos gekündigt.

Schritt 6.5 – Neustart und Neuregistrierung: ABGESCHLOSSEN (08.12.)
Siehe Abschlussstand und ACCOUNT_DELETION.md; neuer Tab statt vollständigem Browserprozess-Neustart.

Schritt 6.6 – Sonderfälle und Wiederherstellung: ABGESCHLOSSEN im vereinbarten Prüfumfang (08.12.)
Siehe Abschlussstand; praktische Google-Reauth bleibt offen.

Schritt 6.7 – Abschluss der Kontolöschung
6.7.1 Flutter-Regression: 293/293
6.7.2 Backend-Regression: 152/152
6.7.3 Firestore-Regeln: 24/24
6.7.4 Lösch-/Recovery-Emulator: 7/7
6.7.5 Analyzer: 0 Fehler, 0 Warnungen, 4 Infos
6.7.6 Web-Release-Build: erfolgreich
6.7.7 Technische Dokumentation: Übernahme offen
6.7.8 TAR.GZ-Abschlusssicherung: offen
6.8 Git: Status/Dateien prüfen, Commit, Push, Remote-Abgleich: offen

5. Schritt 7 – Google Play Billing
Teilweise vorgeprüft
Schritt	Aufgabe	Status
7.1	Bestehende Billing-Implementierung analysieren	🟡
7.2	Serverseitige Kaufverifizierung	🟡
7.3	Sichere Zuordnung zum Firebase-Konto	🟡
7.4	Benutzerwechsel während Kaufvorgang	⚪
7.5	Parallele Initialisierungen absichern	⚪
7.6	Wiederherstellung bestehender Käufe	⚪
7.7	Kauf erst nach erfolgreicher Verifizierung abschließen	🟡
7.8	Verlängerung und Ablauf von Abonnements	⚪
7.9	Kündigungen und Rückerstattungen	⚪
7.10	Kontolöschung bei aktivem Play-Abonnement	⚪
7.11	Praktischer Android-Kauftest	⚪
7.12	Technische und rechtliche Dokumentation	🟡
7.13	Abschlussregression und Sicherung	⚪

Auch hier handelt es sich überwiegend um die Überprüfung und Absicherung einer bestehenden Funktion.
6. Schritt 8 – Paddle und Web-Premium
Teilweise vorgeprüft
Paddle ist bereits in FilaLog integriert. Wir müssen es nicht vollständig neu entwickeln, sondern die bestehende Implementierung absichern und überprüfen.
Schritt	Aufgabe	Status
8.1	Bestehende Paddle-Implementierung analysieren	🟡
8.2	Checkout-Referenzen und Benutzerzuordnung	🟡
8.3	Benutzerwechsel während eines Checkouts	⚪
8.4	Webhook-Signaturprüfung	🟡
8.5	Doppelte und parallele Webhooks absichern	🟡
8.6	Premium-Freischaltung serverseitig überprüfen	🟡
8.7	Abonnementverlängerungen	⚪
8.8	Kündigungen und Ablauf von Premium	⚪
8.9	Rückerstattungen	⚪
8.10	Kontolöschung bei aktivem Paddle-Abonnement	⚪
8.11	Kündigung nach bereits erfolgter Kontolöschung	⚪
8.12	Gesetzliche Anforderungen an Kündigungsbutton	⚪
8.13	Sandbox-Zahlungstest	⚪
8.14	Technische und rechtliche Dokumentation	🟡
8.15	Abschlussregression und Sicherung	⚪

Besonders wichtig sind die korrekte Benutzerzuordnung, verspätete Webhook-Ereignisse und der Schutz vor dem Wiederanlegen bereits gelöschter Benutzerdaten.
7. Schritt 9 – Monitoring V2
Implementiert, noch nicht vollständig freigegeben
Schritt	Aufgabe	Status
9.1	Monitoring-V2-Architektur	🟢
9.2	Ereignis-Whitelist	🟢
9.3	Serverseitige Aggregation	🟢
9.4	Admin-Monitoring-Zugriff absichern	🟢
9.5	Gast- und registrierte Nutzer unterscheiden	🟢
9.6	Kontolöschung berücksichtigen	🟢
9.7	Paddle-Premium-Ereignisse abschließend prüfen	🟡
9.8	Google-Play-Premium-Ereignisse abschließend prüfen	🟡
9.9	Historische Daten und Übernahme prüfen	🟡
9.10	Firestore-Kosten abschließend bewerten	⚪
9.11	Datenschutz und Datenaufbewahrung	🟡
9.12	Vollständige Monitoring-Regression	⚪
9.13	Monitoring V2 aktivieren	🔒

Die vorgesehenen Kennzahlen bleiben unter anderem:
Kennzahl	Vorgesehen
Gäste heute	Ja
Registrierte heute	Ja
Gesamt Gäste	Ja
Gesamt registrierte Konten	Ja
App-Starts	Ja
App-Resumes	Ja
Premium-Abschlüsse	Ja
DAU / WAU / MAU	Nein
Personenbezogene Nutzerprofile	Nein
Passwörter erfassen	Nein

Das Kostenziel bleibt möglichst 0 Euro und maximal unter 5 Euro für das Monitoring.

Monitoring V2 bleibt bis zur ausdrücklichen Freigabe deaktiviert.

8. Schritt 10 – Rechtliche Dokumentation und Rechtstexte
Technische Dokumentation läuft bereits
Dieser Bereich ist besonders wichtig, weil wir die App nicht nur technisch funktionsfähig, sondern auch rechtlich sauber aufstellen wollen.
10.1 – Technische Dokumentation für die Rechtsprüfung
Bereich	Status
Firebase Authentication	🟡
Cloud Firestore	🟡
Firebase Hosting	🟡
Firebase Cloud Functions	🟡
Gastmodus und Testzeitraum	🟡
Lokale Datenspeicherung	🟡
Synchronisierung und Sicherungen	🟡
Kontolöschung	🟡
Wiederherstellung unterbrochener Löschungen	🟡
Datenaufbewahrung und Löschfristen	🟡
Paddle und Zahlungsdaten	🟡
Google Play Billing	🟡
Google-Anmeldung	🟡
Monitoring V2	🟡
Externe Skripte und Netzwerkverbindungen	🟡
Rechtsgrundlagen und Drittanbieter	⚪ Abschließende Prüfung

Wir dokumentieren diese Informationen bereits während der Entwicklung. Die Rechtstexte müssen nicht erst vollständig bei null begonnen werden, wenn alle technischen Arbeiten abgeschlossen sind.
10.2 – Vollständige Rechtstexte
Dokument	Deutsch	Englisch
Datenschutzerklärung	⚪	⚪
Impressum	⚪	⚪
Nutzungsbedingungen	⚪	⚪
Widerrufsbelehrung	⚪	⚪
Rückerstattungsbedingungen	⚪	⚪
Premium- und Abonnementbedingungen	⚪	⚪
Informationen zur Kontolöschung	🟡	🟡
Kündigungsinformationen	🟡	🟡

Offen bedeutet hier, dass die überarbeitete, vollständige und abschließend geprüfte Fassung für v1.2 noch aussteht. Bestehende Texte sind bereits vorhanden.
10.3 – Rechtliche Abschlussprüfung
Aufgabe	Status
DSGVO-Anforderungen überprüfen	⚪
Aufbewahrungspflichten überprüfen	⚪
Kontolöschung und verbleibende Zahlungsdaten	⚪
Kündigungsbutton und Verbraucherrecht	⚪
Änderungen der Rechtslage 2026 berücksichtigen	⚪
Google-Play-Anforderungen überprüfen	⚪
Paddle-Anforderungen überprüfen	⚪
Unterlagen für anwaltliche Prüfung zusammenstellen	⚪
Rechtstexte in App und Webseite integrieren	⚪

Die technische Dokumentation ersetzt keine abschließende juristische Prüfung. Insbesondere müssen wir sauber unterscheiden, welche Daten tatsächlich gelöscht, anonymisiert oder weiterhin aufbewahrt werden.
9. Schritt 11 – Verbleibende Funktionen und Korrekturen für v1.2
Schritt	Aufgabe	Status
11.1	Fehlende Materialdichten bearbeiten	⚪
11.2	Katalogdaten und Quellenlizenzen prüfen	⚪
11.3	Versionsanzeige korrigieren	⚪
11.4	Splashscreen-Version korrigieren	⚪
11.5	xNn-Herstellerlink korrigieren	⚪
11.6	Farbpunkte im Druckkostenrechner	⚪
11.7	Dropdown im Historie-Tab verbreitern	⚪
11.8	Backup-Import und -Export absichern	⚪
11.9	Vier bekannte Analyzer-Infos bereinigen	⚪
11.10	Deutsche und englische Übersetzungen abschließend prüfen	⚪

Beim Backup-Import und -Export hatten wir bereits mögliche Schwachstellen entdeckt, beispielsweise nicht vollständig abgewartete Speichervorgänge und eine möglicherweise zu früh angezeigte Erfolgsmeldung.

Diese Punkte sind nicht vergessen.
10. Schritt 12 – Abschließende Release-Prüfung
Offen
Schritt	Aufgabe
12.1	Vollständige Flutter-Tests
12.2	Vollständige Backend-Tests
12.3	Firestore-Regeltests
12.4	Kontolöschungsregression
12.5	Synchronisierungsregression
12.6	Paddle-Regression
12.7	Google-Play-Billing-Regression
12.8	Monitoring-Regression
12.9	Analyzer-Abschlussprüfung
12.10	Web-Release-Build
12.11	WASM-Kompatibilität abschließend bewerten
12.12	Android-Release-Build
12.13	Android-16-KB-Kompatibilität
12.14	Praktische Tests auf Android
12.15	Praktische Tests im Web
12.16	Versionsnummer und Buildnummer finalisieren
12.17	Vollständige Projektsicherung
12.18	GitHub-Sicherung und Abgleich nach Freigabe

11. Schritt 13 – Veröffentlichung von FilaLog v1.2
Offen
Schritt	Aufgabe
13.1	Produktionskonfiguration abschließend prüfen
13.2	Firebase-Regeln nach Freigabe veröffentlichen
13.3	Firebase Functions nach Freigabe veröffentlichen
13.4	Rechtstexte veröffentlichen
13.5	Web-Version auf filalog.de veröffentlichen
13.6	Produktionsfunktionen kontrollieren
13.7	Android-App-Bundle erstellen
13.8	Google-Play-Store-Angaben aktualisieren
13.9	Datenschutzerklärung und Datensicherheit im Play Store prüfen
13.10	Android-Update einreichen
13.11	Google-Play-Freigabe abwarten
13.12	Veröffentlichung kontrollieren
13.13	Monitoring V2 nach ausdrücklicher Freigabe aktivieren
13.14	Abschließende Sicherung und Projektübergabe


12. Geplante Weiterentwicklung nach v1.2
Diese Aufgaben gehören grundsätzlich zur späteren Weiterentwicklung und sollen uns nicht unnötig bei der aktuellen Veröffentlichung aufhalten.
Aufgabe	Geplant
Barcode-Scanner	v1.3
Barcode-Produktzuordnung	v1.3
Leerspulengewichte	v1.3
Restgewicht durch Wiegen ermitteln	v1.3
Erweiterte Filament-Masterdatenbank	Fortlaufend
Weitere Hersteller und Materialien	Fortlaufend
iOS-Version	Später

Die vollständige Erweiterung der Masterdatenbank geht über die für v1.2 erforderliche Ergänzung der Materialdichten hinaus.


**Abgrenzung:** 452 Dichten stehen in der jüngsten Roadmap unter v1.2, ältere Planung nennt v1.3. Vor Schritt 11 Umfang ausdrücklich entscheiden, nicht stillschweigend streichen. Alle offenen Punkte bleiben erhalten.
