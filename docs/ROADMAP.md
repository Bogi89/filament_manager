# FilaLog – Teil 1: Gesamtprojekt und Roadmap
Stand: 22.12.2026 | 1135 fortgeschriebene Prüfungen (1011 automatisiert/technisch + 124 praktisch) | Schritte 11.8 bis 11.9.1 bestätigt | Sicherungszähler 4/4 | Dokumentationsübernahme, Git-/Speicherprüfung und Gesamtsicherung vor 11.10 offen

## Maßgeblicher aktueller Arbeitsplan – V1.2.1 (22.12.2026)

Diese Übersicht ist die verbindliche aktuelle Roadmap. Die ausführlichen früheren Arbeitspakete, Unterpunkte, historischen Stände und Nachweise bleiben im unteren Dokumentteil erhalten; ihre alten Statuszeilen sind keine parallelen Arbeitsaufträge. Erledigt bedeutet nur „im dokumentierten Prüfumfang bestätigt“, nicht produktiv oder juristisch freigegeben. Keine Wiederholung abgeschlossener Arbeiten ohne konkreten Anlass; übergreifende Release-Regression bleibt erforderlich. Versionsbezeichnung im Entwicklungsstand: 1.2.1+13, endgültiger Release-Build noch festzulegen.

### Schritte 1 bis 13 – vollständige Übersicht

| Schritt | Aufgabe | Aktueller Stand / noch zu tun |
|---|---|---|
| 1 | Lokale Datensicherheit | Technisch abgeschlossen: Gast-/Kontodaten trennen, lokale Sicherungen und Löschung. Release-Regression 12. |
| 2 | AppState und Synchronisierung | Technisch und im bisherigen Praxisumfang bestätigt: Gastübernahme, Sitzungswechsel, Speichersperren und Sync. Regression einschließlich Backup-Einbindung in 12. |
| 3 | Serverseitige Kontolöschung | Implementiert und automatisiert geprüft: Auth, Firestore, Löschsperren, Recovery und Startup-Gate. Produktivkonfiguration offen. |
| 4 | Benutzeroberfläche der Kontolöschung | Abgeschlossen im Entwicklungs-/UI-Testumfang: Controller, modulare Seite, DE/EN, Regression. |
| 5 | Integration in FilaLog | Abgeschlossen im bisherigen Prüfumfang, auch bei abgelaufenem Test und unbestätigter E-Mail. Öffentliche ältere Kontolöschungsseite in 10/12 noch abgleichen. |
| 6 | Praktische Kontolöschung und Recovery | Abgeschlossen im isolierten Entwicklungs-/Emulator-Prüfumfang; frühere Git-Sicherung 6.8 bestätigt. Praktische Google-Reauth auf echtem Gerät und produktive Randfälle in 12. |
| 7 | Google Play Billing | Technische Kaufverifizierung, Zuordnung, Wiederherstellung, Verlängerung, Erstattung und Löschsicherheit geprüft. Reale Lizenztester-/Store-/RTDN-Prüfungen in 12. |
| 8 | Paddle / Web-Premium | Technische Sicherheits- und Regressionsarbeiten abgeschlossen im dokumentierten Umfang. Sandbox-/Provider-/Checkout-/Webhook-/Kündigungs-/Erstattungswege und rechtliche Verkäuferrolle in 12 prüfen. |
| 9 | Monitoring V2 | Entwicklung und bisherige technische Regression abgeschlossen; Betriebs-, Kosten-, Datenschutz-, Aufbewahrungs- und Live-Freigaben offen. Bleibt deaktiviert. |
| 10 | Rechtliche Dokumentation und Rechtstexte | 10.1–10.14 Entwicklungs-/Emulator-Prüfumfang abgeschlossen, DE/EN-Pakete und Anwaltsmappe vorbereitet. Keine juristische Freigabe. Offene Punkte aus LEGAL_RELEASE_CHECK.md vor 13 klären; laufende Rechtspflege für jede Version gilt. |
| 11 | Restfunktionen und Korrekturen | 11.8–11.9.1 bestätigt. 11.10 noch offen, vorher Dokumentation, Git-/Speicherprüfung und 4/4-Sicherung. 11.1/11.5 bleiben V1.3. |
| 12 | Abschließende Release-Prüfungen | Offen. Neu ausdrücklich verpflichtend: Git-Sicherungscheckpoint vor kontrollierter Speicherbereinigung, dann Release-Regressions-/Build-/Geräte-/Anbieter-/Freigabeprüfungen, finaler Git-Abgleich. |
| 13 | Veröffentlichung von V1.2.1 | Offen; nur nach technischer und abgestimmter rechtlicher Freigabe. Web/Firebase, Android/Store, reale Produktionskontrolle, Nachlauf, rechtliche Nachprüfung und Übergabe. Monitoring und direkter Widerruf nicht automatisch aktivieren. |

### Schritt 11 – verbleibende Restarbeiten in Reihenfolge

| Unterpunkt | Aufgabe | Stand |
|---|---|---|
| 11.1 | Historisch 452 fehlende Dichten | Ausdrücklich V1.3; tatsächliche Restanzahl später verifizieren. |
| 11.2 | Katalogdaten und Quellenlizenzen | Technische Bestands-/Asset-Abgrenzung erledigt, rechtliche Quellen-/Lizenzfreigabe in 10/12 offen. |
| 11.3 | Versionsanzeige | Technisch und praktisch DE/EN bestätigt. |
| 11.4 | Splashscreen-Version | Technisch bestätigt; echte Release-Darstellung in 12. |
| 11.5 | Hersteller-/Materialseiten zum Nachbestellen | Ausdrücklich V1.3. |
| 11.6 | Farbpunkte für ein-/mehrfarbige Filamente im Kostenrechner | Bereits vorhanden; bestätigt, kein Umbau. |
| 11.7 | Filterbreite und Darstellung der Historie | Bereits vorhanden; Betreiber bestätigt, kein Umbau. |
| 11.8.1 | JSON-Codec, Altformat und signierte Kostenkorrekturen prüfen | 13 neue Tests, 17 Wiederholungen, 30/30 erfolgreich. Gesamtsicherung bestätigt. |
| 11.8.2 | Sichere Backup-Integration in AppState und Speicher-/Cloud-Ablauf | Bestätigt: 15 neue Tests, 72/72 gezielt. |
| 11.8.3 | Import-/Export-Oberfläche, klare Bestätigung, DE/EN und Praxistests | Bestätigt: 22 neue technische + 6 praktische Prüfungen, 94/94 Gesamtprüfung. Plattform-/Release-Regression in 12. |
| 11.9 | Vier bekannte Analyzer-Infos | Bestätigt: Analyzer 0/0/0, 64/64, davon 3 neu. Kein Flutter-Upgrade. |
| 11.9.1 | Responsive Navigation links auf breiten Webfenstern, unten bei schmalen Fenstern/Handy | Bestätigt: Web ab 1200 logischen Pixeln links (200 Pixel breit); 12 neue technische und 7 praktische Prüfungen inkl. Designkorrektur, 26/26 und 12/12 gezielte Läufe. |
| 11.10 | DE/EN-Abschlussprüfung | Nächster fachlicher Schritt nach Doku, Git-/Speicherprüfung und erfolgreicher 4/4-Sicherung. Tatsächliche Texte, Navigation, Rechtstext-Links, Light/Dark, Backup und Layout. |

### Schritt 12 – verbindliche Vorbereitung und Release-Nachweise

**Wichtig: Speicher ist ein Release-Blocker.** Zuletzt 341 MB auf /home frei (98 % belegt); Sicherungszähler 4/4. Git und Speicherbereinigung sind jetzt ausdrücklich eingeplant, nicht bereits ausgeführt. Vor aufwendigen Builds muss genug Speicher für tatsächliche temporäre Build-/SDK-/Gradle-/Flutter-/Emulatordateien vorhanden sein. Keine pauschale Garantie anhand einer willkürlichen MB-Zahl. Wenn bereits bei Schritt 11 Platzmangel droht, die kontrollierte Vorprüfung nach Rücksprache früher durchführen, statt Builds ins volle Dateisystem zu starten.

| Unterpunkt | Pflichtaufgabe vor Veröffentlichung |
|---|---|
| 12.0.1 | **Git-Vorsicherung vor Bereinigung:** nach Abschluss 11 (bei Platzblocker ggf. früher mit Freigabe), aktuelle Sicherung/Arbeitsstand abgleichen, Branch, Remotes, Status, Diffs und unversionierte Dateien prüfen; Quellcode, Tests und Doku gezielt aufnehmen, sensible Daten, Schlüssel, .env, lokale Nutzer-/Testdaten, Archive und Build-/Cacheartefakte nicht blind committen. Workflow-/Auto-Deploy-Risiko prüfen. Erst nach Freigabe Commit/Push und tatsächlichen Remote-HEAD-Abgleich durchführen. Git ersetzt weder Projektarchiv noch produktive Datenbank-Sicherung. Kein Force-Push. |
| 12.0.2 | **Kontrolliert Speicher freimachen:** Bestandsaufnahme (df/du) nach tatsächlichen Verursachern; regenerierbare Caches/Buildartefakte, alte Archive und Arbeitsstände getrennt bewerten. Wichtige Archive vorher nachweislich an einen sicheren anderen Speicherort kopieren/herunterladen und Integrität prüfen; keine zusätzliche Kopie auf dem knappen /home. Keine fremden Projekte (Retro Collection), .emu, Git-Historie, Quell-/Katalog-/Lizenzdateien, Schlüssel oder Nutzerdaten ohne ausdrückliche Einzelentscheidung löschen. Bereinigungsliste vor Ausführung zeigen, Freigabe einholen, anschließend df/du, Git-Status/HEAD und erforderliche Projektprüfungen. Kein SDK-Wechsel und kein blindes rm -rf. |
| 12.1 | Vollständige Flutter-Tests |
| 12.2 | Vollständige Backend-Tests |
| 12.3 | Firestore-Regeltests |
| 12.4 | Kontolöschungs-/Recovery-Regression einschließlich altem öffentlichen Löschzugang |
| 12.5 | Synchronisierungs-, Gastübernahme- und Backup-Regression |
| 12.6 | Paddle-Regression einschließlich realitätsnaher Sandbox-/Provider-Prüfungen vor Freigabe |
| 12.7 | Google-Play-Billing-Regression einschließlich interner Lizenztester, Wiederherstellung, RTDN und korrekter Zuordnung; keine echten Käufe ohne Freigabe |
| 12.8 | Monitoring-Regression, Kosten, Live-Zugriffs-/TTL-/IAM-/App-Check-Prüfung; keine Aktivierung ohne Entscheidung |
| 12.9 | Analyzer-Abschlussprüfung |
| 12.10 | Web-Release-Build und Prüfung tatsächlich ausgelieferter Assets/Cache/Routes |
| 12.11 | WASM-Kompatibilität bewerten; dry run nicht mit echtem Build gleichsetzen |
| 12.12 | Android-Release-Build |
| 12.13 | Android-16-KB-Kompatibilität des tatsächlichen Kandidaten |
| 12.14 | Praktische Android-Tests, auch Login/Google-Reauth, Anzeige, Kauf/Restore/Links im genehmigten Testmodus |
| 12.15 | Praktische Web-/Browserprüfungen, auch responsive Navigation, Backup, Gast/Login, DE/EN, Rechtstexte, Anbieterwege und Barrierearmut |
| 12.16 | Versions-/Buildnummer finalisieren; den tatsächlich einzureichenden Release-Kandidaten vor Freigabe erneut prüfen, bei Änderungen betroffene Builds/Tests wiederholen |
| 12.16.1 | Verbindliches Datenschutz-/Rechts-/Provider-Release-Gate (siehe LEGAL_RELEASE_CHECK.md): echte Datenflüsse, Rechtstexte, Verkäufer-/Preisinformationen, Kündigungs-/Widerrufswege, Aufbewahrung, Einwilligungen, Store-Angaben, Anwalt und steuerliche Angaben. Offene einschlägige Live-Pflichten nicht bis nach dem Release aufschieben. |
| 12.17 | Vollständige Projektsicherung des freizugebenden Kandidaten, SHA256/Archivintegrität und sichere Ablage |
| 12.18 | Finaler Git-Checkpoint/Remote-Abgleich nach Freigabe: freigegebene Quellen/Doku und tatsächlich geprüfter Release-Kandidat eindeutig zuordnen; kein automatisches Deployment. |

Die Tabellenreihenfolge ist der Arbeitsplan, kein Versprechen, dass alle Tests in einem einzigen Lauf ausgeführt werden. Versionsnummer/Buildkonfiguration vor der jeweiligen Kandidatenerzeugung prüfen; Änderungen danach durch erneuten Abgleich absichern. Bei Prüfungsfehlern nicht veröffentlichen, bis die konkrete Ursache behoben oder die Freigabe-Relevanz nachvollziehbar und ausdrücklich geklärt ist.

### Schritt 13 – Veröffentlichung und Nachlauf

| Unterpunkt | Aufgabe (alle offen; Ausführung erst nach Freigabe) |
|---|---|
| 13.1 | Produktionskonfiguration, Release-Kandidat, Berechtigungen, Secret-/Rollback-/Wiederherstellungsplan, Freigabegrenzen und Kosten prüfen |
| 13.2 | Firebase-Regeln nach Freigabe veröffentlichen |
| 13.3 | Firebase Functions nach Freigabe veröffentlichen |
| 13.4 | Abgestimmte aktuelle Rechtstexte DE/EN veröffentlichen; öffentliche Anbieterwege erreichbar |
| 13.5 | Web-Version auf filalog.de veröffentlichen |
| 13.6 | Produktionsfunktionen kontrolliert prüfen, keine fremden Konten/Daten verändern |
| 13.7 | Geprüftes Android-App-Bundle für Einreichung bereitstellen bzw. bei Änderungen neu bauen und prüfen |
| 13.8 | Google-Play-Store-Angaben und tatsächlichen Funktionsumfang aktualisieren |
| 13.9 | Datenschutz-/Datensicherheitsangaben im Play Store mit tatsächlichen Datenflüssen abgleichen |
| 13.10 | Android-Update nach Freigabe einreichen |
| 13.11 | Google-Play-Freigabe abwarten |
| 13.12 | Tatsächliche Veröffentlichung auf Web/Android und Versionsstände kontrollieren |
| 13.13 | Monitoring V2 nur bei separat bestätigter technischer/rechtlicher/Kostenfreigabe aktivieren; direkten Widerruf nur bei gesondert erfüllten und bestätigten Freigabepunkten aus Schritt 10/12 freigeben. Notwendige rechtliche Funktionen dürfen nicht allein durch Verschieben in den Nachlauf als erledigt gelten. |
| 13.14 | Abschließende Sicherung, Git-/Doku-/Versionsabgleich und Projektübergabe nach Freigabe |
| 13.15 | **Verbindlicher Nachlauf nach jeder Veröffentlichung:** tatsächliche Datenflüsse, neue/entfernte Funktionen, SDKs, öffentliche Rechtsseiten, Verträge/Provider, Rechtezugänge, Store-Angaben, Kosten und Sicherheitsbefunde verifizieren; Abweichungen bzw. inzwischen nötige rechtliche Anpassungen umgehend bearbeiten, beide Sprachfassungen synchron halten, dokumentieren und bei erforderlichen Produktänderungen ein Folge-Release vorbereiten. |

### Dauerhafte Qualitäts-, Datenschutz- und Rechtsregeln – gelten für alle Schritte und Versionen

Datenschutz ist kein einmaliger Abschluss von Schritt 10, sondern verbindlicher Bestandteil jeder Funktionsplanung, Implementierung, Prüfung und Veröffentlichung. Neue Funktionen erst datenschutzgerecht entwerfen, nicht erst im Nachhinein die Datenschutzerklärung ergänzen. Fachanwaltliche Prüfung nach abgestimmtem Umfang und Kosten einplanen; keine technische Dokumentation als juristische Freigabe ausgeben.

1. **Vor Entwicklung:** Nutzen, notwendige Daten, Alternativen mit weniger Daten, Empfänger/Anbieter/Datenwege, Gerätezugriffe, Rechtsgrundlage und ggf. Einwilligungs-/Widerrufsmechanismus, Speicherorte, Aufbewahrung/Löschung, Sicherheits-/Kostenrisiken sowie mögliche zusätzliche Prüfpflichten erfassen. Nur tatsächlich notwendige Daten; optionale Dienste und Tracking nicht ungeprüft aktivieren. Keine Passwörter oder Zahlungsdetails in Logs/Monitoring.
2. **Während der Entwicklung:** Datenflüsse und Pfade in DATA_PROCESSING.md fortschreiben; Zugangskontrolle, Mandantentrennung, Geheimnisschutz, Verschlüsselung/Übertragung, minimale Berechtigungen, sichere Updates, Fehler-/Lösch-/Recovery-Pfade und sinnvolle Aufbewahrung technisch berücksichtigen. Neue SDKs/APIs/Unterauftragnehmer, Lizenzen und ggf. Vertragsunterlagen prüfen. Für neue risikoreiche Verarbeitung ggf. zusätzliche Folgenabschätzung und fachliche Prüfung klären. Neue Funktionen/Anbieter erst nach Freigabe live schalten.
3. **Vor *jeder* Veröffentlichung und relevanten Aktivierung:** Änderungen gegen den tatsächlich geprüften Build und die Live-Konfiguration abgleichen. Datenschutz, Impressum, AGB/Nutzungsbedingungen, Verbraucher-/Premium-/Preis-/Vertragsinformationen, Widerruf, Kündigung, Erstattung, Kontakt-/Kontolöschzugänge, Quellen/Bild-/Open-Source-Lizenzen, ggf. Einwilligungsoberfläche, Barrierearmut und Store-Datensicherheitsangaben auf Aktualität/Relevanz kontrollieren. Notwendige Texte/Prozesse in DE/EN vor Aktivierung bzw. Veröffentlichung anpassen; unveränderte Punkte dennoch im Check protokollieren. Eine bloße neue Datenschutzerklärung legitimiert keinen tatsächlich unzulässigen Datenfluss. Anforderungen der jeweils anwendbaren Rechtslage und Anbieterbedingungen anhand aktueller Quellen und ggf. Anwalt prüfen. Offene kritische Punkte sind Release-Blocker. Rechtliche Änderungen schon bei Bedarf im laufenden Betrieb bearbeiten.
4. **Nach *jeder* Veröffentlichung:** Live-Web- und Store-Fassung (auch direkter Zugriff ohne Anmeldung), tatsächlich zugeordnete Versionen, Datenflüsse/Netzwerkzugriffe, Anbieterwege, Lösch-/Supportprozesse und Kosten nachprüfen; insbesondere kontrollieren, dass die Anpassungen technisch ausgeliefert wurden. Bei Bedarf Rechtsinformationen/Verfahren umgehend ergänzen, korrigieren oder weitere Freigaben einholen. Änderungsbedarf, Stand/Datum, betroffene Version, Quellen, offene Fragen und Nachweise in ROADMAP.md, DATA_PROCESSING.md, TEST_STATUS.md und LEGAL_RELEASE_CHECK.md dokumentieren. Frühere Fassungen/Nachweise nachvollziehbar erhalten, keine unnötigen personenbezogenen Daten archivieren.
5. **Zwischen Releases:** regelmäßig und bei Änderungen von Gesetzen, Anbieterbedingungen, Preisen, SDKs, Sicherheitslage, Daten-/Vertragsflüssen, Integrationen oder Nutzerbeschwerden erneut prüfen, nicht auf den nächsten Versionssprung warten. Regelmäßig Bestand/Löschfristen/Zugriffsberechtigungen und tatsächliche Dienste abgleichen. Konkrete Prüftermine und Aufwand mit Betreiber abstimmen. Anwalt nur nach abgestimmtem Auftrag/Kostenrahmen beauftragen.
6. **Generelle Arbeitsweise:** DE/EN, Light/Dark, Barrierearmut, mobile/desktop Ansichten, gezielte Tests und Meilensteinregressionen; vollständige modulare Dateien, keine ungefragten Deployments, Git-/SDK-Änderungen, zusätzliche Fixkosten oder Löschungen. Sicherung nach vier tatsächlichen abgeschlossenen Änderungen; Wiederholungen und reine Dokumentation nicht doppelt zählen.

## Produkt-Roadmap nach V1.2.1 – Ausbau in eigenem FilaLog-Stil

Die Versionen sind Zielrahmen, keine festen Veröffentlichungstermine oder Zusage aller vorgeschlagenen Funktionen. Neue Aufgaben erst nach Abschluss/Freigabe der vorherigen Version anfangen. Bestehende Roadmap-Punkte erhalten, Autofunktionen aus Vergleichsseiten nicht ungeprüft übernehmen. Die folgenden als „geplant“ bezeichneten V1.3-Ziele wurden mit dem Betreiber besprochen; optionale Ideen und Reihenfolge sind Vorschläge zur späteren Freigabe. Versionierung kann bei Abhängigkeiten, Kosten, Nutzerfeedback oder Sicherheits-/Rechtsbedarf angepasst werden.

### V1.3 – Katalog, Spulenerfassung, Produktwebseite

| Bereich | Geplant / Umfang und Abgrenzung |
|---|---|
| Materialdichten | Die historisch 452 fehlenden Werte anhand der tatsächlichen aktuellen Kataloggrundlage verifizieren und recherchieren; Herkunft, Einheit, Hersteller-/Variantenbezug und Qualitätskennzeichnung, keine erfundenen Standardwerte. |
| Erweiterte Masterdatenbank | Bestehende Excel-/Kataloggrundlage fortführen; Hersteller, Material, Variante, Farben/Mehrfarbigkeit, Durchmesser, Temperaturen, Dichten, Barcode/GTIN, Spulengewicht und ggf. Produkt-URL. Quelle/Lizenz/Erlaubnis und Auslieferungsumfang dokumentieren. Fehlende Daten als unbekannt behandeln und manuelle Eingabe erlauben. |
| Barcode-Scanner und Produktzuordnung | Scan und manueller Fallback, GTIN/Produktvarianten, bekannte und unbekannte Codes, eindeutige Auswahl bei Mehrdeutigkeit. Zunächst lokale/verifizierte Daten, externe APIs nur nach Prüfung von tatsächlichen Nutzungsbedingungen, Datenschutz, Kosten, Qualität und Erlaubnissen; kein kostenpflichtiger Anbieter ungefragt. Kameraberechtigung nur bei benötigtem Scan. |
| Leerspulengewichte und Restgewicht durch Wiegen | Hersteller-/Spulenmodell bzw. individuelles Leergewicht erfassen, Brutto minus Tara, Einheit/Validierung, Spulenwechsel/Unsicherheit und manuelle Korrektur. Keine vorgetäuschte Messung; Restwert darf nicht unkontrolliert negativ werden. |
| Hersteller-/Material-Nachbestellung | Geprüfte zentrale Produktfamilienlinks (z. B. SUNLU PLA), nicht tausende Einzel-Farb-URLs; aus Bearbeitungs-/Detailseite öffnen. Externe Links, optional Nutzerlink erst prüfen; keine automatische Bestellung, Affiliate-Integration oder Tracking ohne neue ausdrückliche Entscheidung. |
| **Öffentliche Produktwebseite und Home-Zugang (neu am 22.12.)** | Bestehende öffentliche Landingpage ausbauen (eigene Blau-/Violett-/Light-/Dark-Optik, eigene Texte und tatsächliche FilaLog-Screenshots). Interessenten vor Registrierung verständlich informieren: Nutzen, Funktionen wie Bestand/Multi-Spulen, Druckkosten, Historie, Statistiken, Cloud-Sync/Sicherungen; aktuelle Preise/Testphase, FAQ, Über den Entwickler, Neuigkeiten, Support, Android/Web und gut erreichbare öffentliche Rechts-/Kontolösch-/Kündigungs-/Widerrufsseiten. Web-Home jederzeit erreichbar, persönliches Dashboard bleibt getrennt; beim Rückwechsel keine ungespeicherten Eingaben verlieren. Öffentliche Route, App-Start, bestehende URLs/Deep Links, PWA/Cache, responsive Darstellung, DE/EN, Tastatur-/Lesbarkeit und Datenflüsse (insbesondere SDK-Start vor Nutzeraktion) gezielt prüfen. Möglichst schlanke Website, keine zusätzliche Analyse oder externe Skripte ohne Prüfung. Vergleichsseiten zeigen nur die gewünschte Informationsstruktur, keine Kopie fremder Designs, Grafiken, Texte oder Funktionen. Keine erfundenen Nutzerzahlen/Testimonials oder Funktionen bewerben, die nicht verfügbar sind. Route (z. B. getrennte öffentliche Startseite und App-Bereich) erst bei Umsetzung anhand der vorhandenen Hosting-/Routing-Architektur festlegen. |
| V1.3 Release | Für jede tatsächliche Erweiterung Doku, Datenschutz/Recht, Tests, Kostenprüfung, Freigabe, Git/Sicherung, Web-/Android-Release und Live-Nachlauf wie oben. |

### V1.4 und spätere Zwischenversionen – zusätzliche mögliche Verbesserungen (Priorisierung offen)

- Eigene QR-/Barcode-Etiketten für individuell erfasste Spulen und Lagerplätze **frühestens V1.4** (Betreiberentscheidung); A4-/Etikettendruck, lokaler Scan, kurze interne IDs statt personenbezogener Inhalte in öffentlich lesbaren Codes. GS1-Produktcode und interne Spulen-ID trennen; Produktbarcodescan bleibt V1.3.
- CSV-/Excel-Import und -Export sowie optionaler Umzug aus kompatiblen Inventarformaten: Vorschau, Mapping, Duplikaterkennung, sensible Inhalte/Dateisicherheit, Transaktions-/Recovery-Schutz und Rechte an Fremdformaten/Quellen prüfen. Keine KI-Verarbeitung von Fotos/Rechnungen ohne gesonderte Daten-/Kostenentscheidung.
- Lagerorte und Lagergruppen, Inventurhilfe, lieferbare Alternativen, Mindestbestand/Nachschubhinweise, Filter-/Suchkomfort, freiwillig konfigurierbare Benachrichtigungen. Bestandswarnungen haben bereits vorhandene Grundlage; kein erneuter Umbau ohne konkreten Bedarf.
- Erweiterte Monats-/Jahresstatistiken (Verbrauch, Kosten, Material/Hersteller), Projekt-/Mehrplattenplanung mit Materialbedarf, Druckzeit, kalkulierten und tatsächlichen Kosten; eigenes Layout, kein Nachbau fremder Visualisierungen.
- NFC frühestens V1.4 oder später nach ausdrücklicher Betreiberentscheidung. Eigene Farb-/Spulenvisualisierungen, weitere Sprachen und Hilfe/Dokumentation bei Bedarf; Aufwand, Zugänglichkeit und Datenschutz zuerst prüfen.
- **iOS weit nach hinten verschoben, ohne Zielversion.** Vorrang haben ein stabiler Web- und Android-Betrieb sowie dessen wirtschaftliche Tragfähigkeit. Vor einer iOS-Entscheidung tatsächliche Entwicklerkonto-/Store-Kosten, benötigte Testhardware, Account-/Build-/Testaufwand und Nutzen prüfen; keine Verpflichtung zur iOS-Umsetzung und keine Anschaffung/Anmeldung ohne Freigabe. Auch andere optionale Funktionen können später verschoben werden.
- Nutzerfeedback strukturiert auswerten, vorhandenen Support nutzen. Keine Pflicht für Community, öffentliche Profile, Rankings, Challenges, Werbung, Partner-/Rabattportal oder externe Analyse. Falls später gewünscht, diese eigenständig freigeben und mit eigenen Funktionen/Datenschutzkonzept planen.

### V2.0 – Druckerverwaltung und sichere Druckeranbindung (Zielrichtung, technische Machbarkeit noch offen)

Ziel: FilaLog entwickelt sich schrittweise von manueller Filament-/Druckkostenverwaltung zu einer optional verbundenen Werkstattverwaltung. Manuelle Bestandsführung muss weiterhin ohne Druckeranbindung funktionieren. Nicht alle Druckermodelle oder Cloud-Schnittstellen sind automatisch nutzbar. Start mit einem tatsächlich verfügbaren Testgerät (Betreiber verfügt über Creality Hi Combo) und einer nachweislich zulässigen/stabilen Schnittstelle; Hardwareauswahl erst nach Prüfung. Mögliche weitere Ökosysteme zur Untersuchung: Creality, Bambu Lab, Prusa, Anycubic, Klipper/Moonraker oder OctoPrint. Keine Aussage, dass ein bestimmtes Modell, jede AMS-/CFS-Funktion oder API aktuell unterstützt wird. Keine festen Zusatzkosten, Verträge oder Reverse-Engineering-Integration ohne Prüfung/Freigabe.

| Stufe | Inhalt / mögliche Funktionen |
|---|---|
| 2.0-A – Machbarkeit | Offizielle/veröffentlichte Schnittstellen und Anbieter-/Lizenzbedingungen, verfügbare lokale/Cloud-Optionen, Authentifizierung, tatsächliche Geräte-/Job-/Slot-Daten, Aktualisierungsintervalle und Kosten recherchieren; stabile Modulschnittstelle für Herstelleradapter definieren, isolierte Tests mit Mock-/Testgerät. Kein Zugriff auf fremde Drucker. |
| 2.0-B – Druckerverwaltung, Lesen | Drucker manuell anlegen, optional gezielt koppeln/entkoppeln; Status, laufender Job, Fortschritt, geschätzte Druckzeit und mehrerer Drucker/Material-Slots, soweit technische Schnittstellen zuverlässig liefern. Online/Offline/Fehlerzustände anzeigen; keine Fernsteuerung, kein Zwang zur Hersteller-Cloud. |
| 2.0-C – Spulen-/Slotzuordnung | Manuelle eindeutige Zuordnung eigener Spulen zu tatsächlichen Einzugs-/Materialsystem-Slots, Warnung bei fehlender/mehrdeutiger Zuordnung oder niedrigem Bestand; Nutzer kann korrigieren. Modell- und Druckerwechsel korrekt behandeln. |
| 2.0-D – Druckaufträge übernehmen | Verifizierte abgeschlossene Jobs, Druckzeit und tatsächliche/geschätzte Verbrauchsdaten unterscheiden; Importvorschau, manuelle Freigabe bei unklarer Zuordnung, Druckfehler/Abbruch/Pause/mehrfarbige Drucke/fehlende Informationen berücksichtigen. Kein erfundener Verbrauch. |
| 2.0-E – Optionale automatische Bestandsbuchung | Erst nach erfolgreichen Stufen A–D: ausdrücklich aktivierbar, nur verifizierte abgeschlossene Aufträge, eindeutige Job-/Drucker-/Spulen-Zuordnung, idempotent bei Duplikaten/Webhooks/Resumes, Transaktions-/Undo-/Korrekturmöglichkeit, keine doppelten Abbuchungen und kein stiller negativer Bestand; mit laufender Synchronisierung/Benutzerwechsel/Kontolöschung verträglich. Unklare Daten nicht automatisch abbuchen. |
| 2.0-F – Erweiterte Werkstattübersicht | Möglich: mehrere Drucker, Druckjob- und Projektübersicht, Materialbedarf/-reservierung, optionale lokale 3MF-/G-Code-Auswertung nur sicherer lesender Parser/unterstützte Formate, keine Ausführung beliebiger Dateien; tatsächliche Material-/Strom-/Wartungskosten, Wartungsintervalle, Ersatzteile, individuell konfigurierbare Hinweise. |
| 2.0-G – Weitere Adapter / spätere Erweiterung | Nach Nutzerbedarf, Testhardware, Schnittstellenstabilität, Zustimmung, Rechts-/Kostenprüfung und Wartbarkeit. Keine Zusage universeller Herstellerintegration. Separate Prüfung möglicher Steuerungsfunktionen (Start/Stop/Fernsteuerung) einschließlich physischer Risiken, expliziter Autorisierung und Folgen bei Verbindungsverlust; nicht Teil der ersten Anbindungsstufen. |

#### Verbindliche zusätzliche Sicherheits- und Datenschutzanforderungen für Druckeranbindung

- Verbindung freiwillig und explizit je Drucker/Konto, entkoppelbar. Nur minimal notwendige Berechtigungen; Zugangstokens/Schlüssel getrennt, sicher und widerrufbar speichern, niemals in Quellcode, URL, Logs oder Monitoring. Benutzerpasswörter nicht für eine eigene Drucker-Cloud speichern. Anbieter-/OAuth-/API-Zugänge und mögliche Vertrags-/Lizenzbedingungen zuerst verifizieren.
- Lokale IP-Adressen/Gerätekennungen, Jobnamen/Dateien, Seriennummern, Verbrauchsdaten, IP-/Netzwerk-/Cloud- und Support-/Protokolldaten ausdrücklich in der Datenflussplanung erfassen. Keine unnötigen Kameraaufnahmen, GPS-/Standortdaten, Geometrie-/G-Code-Datei-Uploads, Druckerprofilerstellung oder Übertragung an einen neuen Drittanbieter.
- Lokalen Zugriff bevorzugen, soweit sinnvoll und technisch sicher; Web-/Android-Plattformgrenzen, LAN-/TLS-Sicherheit, gegebenenfalls separaten freiwilligen lokalen Vermittler und Offline-Strategie prüfen. Keine öffentlichen Portfreigaben, ungeprüften Netzwerkscans oder automatische Weitergabe lokaler Drucker ins Internet. Kein Versprechen über rein lokale Datenhaltung, solange Firebase/Hersteller-Cloud oder andere Datenwege tatsächlich genutzt werden.
- Strikte Kontotrennung, Folgen des Entkoppelns und des FilaLog-Kontolöschens (lokale Daten, serverseitige Zuordnungen, Tokens/Widerruf, Webhooks/Jobs, notwendige Restdaten), Fehler-/Retry-/Migrations-/Offline-/Wiederherstellungs-/Dubletten-/Missbrauchs-Tests. Drucker niemals automatisch starten/stoppen oder unbeaufsichtigte sicherheitsrelevante Aktionen ausführen, sofern nicht separat sicher konzipiert und ausdrücklich freigegeben.
- Für jede Integration tatsächlichen Datenfluss, Rollen, Aufbewahrung/Löschung, Anbieterunterlagen, Drittland-/Vertrags-/Lizenzfragen, Kosten, Telemetrie und ggf. weitere datenschutzrechtliche Prüfungen dokumentieren. Datenschutz/AGB/Verbraucherinfos/Store-Datensicherheitsangaben und sonstige erforderliche Texte/Prozesse vor Aktivierung abgleichen; nach Release nochmals am realen Betrieb prüfen. Die bestehende Freigabesperre für Monitoring V2 und direktem Widerruf nicht durch neue Druckerereignisse umgehen.

**Produktprinzip:** Lieber eine kleine, nachweislich funktionierende Druckeranbindung als viele unzuverlässige Integrationen. Funktionsumfang und Preisgestaltung separat anhand Nutzernutzen und Betriebskosten entscheiden; keine Pflicht zu einem neuen Tarif oder zusätzlichen Fixkosten. V2.0 erst konkret planen, wenn V1.3 und die grundlegenden Sicherheits-/Rechtsanforderungen stabil abgeschlossen sind.

---

## Historische Langfassung und Nachweisarchiv der Schritte 1–13

Die nachfolgenden historischen Planfassungen und Detailnachweise bleiben bewusst vollständig erhalten. Bei widersprüchlichen alten Status-, Sicherungs- oder Versionsangaben gilt die obige aktuelle Übersicht zusammen mit dem jüngsten bestätigten Nachlauf. Die späteren Aufgaben V1.3/V2.0 sind oben aktuell zusammengefasst.

## Historischer Abschlussstand Schritt 6 (09.12.2026)
- 6.5 abgeschlossen: zwei sequenzielle Web-Integrationstests, gleicher Browserkontext und Origin, neuer Tab/frischer App-Runtime. Persistenter Profilmarker, leerer Gastbestand, erneute Registrierung derselben E-Mail, neue UID, Trial-Erhalt, Emulator-Verifizierung, leerer Bestand und keine alten UID-Backups geprüft. Beide Läufe erfolgreich, Exit 0. Kein vollständiger Browserprozess-Neustart, keine echte E-Mail-Zustellung.
- Änderungen in 6.5: tools/filalog_emulator/run_integration_test.js, integration_test/account_deletion_test.dart, integration_test/account_restart_registration_test.dart. Explizites Chromium-Profil und Wiederverwendung des alten Tabs verursachten Testinfrastrukturfehler; neuer Tab und Prozessbereinigung erfolgreich. Keine produktive App-Datei in 6.5 geändert. Nachlauf: keine Chrome/Chromium/ChromeDriver-Prozesse, /dev/shm 64 MB frei.
- 6.6 abgeschlossen im vereinbarten Prüfumfang: sechs Recovery-Emulatortests und 92 Flutter-Tests erneut bestanden; keine Dateiänderungen. Expired/Unverified über bestehende automatisierte Abdeckung, keine zusätzliche praktische Google-Reauth, tatsächliche HTTP-Unterbrechung oder zeitgesteuerte Scheduler-Ausführung nachgewiesen.
- 6.7.1–6.7.6 abgeschlossen: Flutter 293, Backend 152, Firestore-Regeln 24, Lösch-/Recovery-Emulator 7 (1+6), zusammen 476/476. Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos. Web Release 57,8 s erfolgreich, WASM dry run erfolgreich. Kein echter WASM- oder Android-Build.
- 509 ist fortgeschriebener Prüfstand, kein einzelner Testlauf. Wiederholungen nicht erneut addiert. Letzte bestätigte Sicherung 508; neue Sicherung und Git-Abgleich noch offen. Monitoring V2 im Entwicklungsstand disabled; Live-Konfiguration nicht verifiziert. Kein Deployment.
- Nächste Schritte: 6.7.7 Dokumentationsübernahme, 6.7.8 TAR.GZ-Sicherung, 6.8 Git-Status/Commit/Push/Remote-Abgleich, 7 Google Play Billing, 8 Paddle, 9 Monitoring V2, 10 Rechtstexte, 11 Restfunktionen, 12 Releaseprüfungen, 13 Veröffentlichung. Nur Reihenfolge der Zahlungsarbeitspakete getauscht.

## Verbindlicher Auftrag an den nächsten Chat
Release v1.2 zeitnah abschließen. Seit Wochen Sicherheitsarbeit; keine abgeschlossenen Bereiche ohne konkreten neuen Fehler erneut aufrollen. Keine Testinfrastruktur als Selbstzweck. Bestehende Paddle-/Play-/Monitoring-Implementierungen gezielt absichern, nicht neu entwickeln. Zusammengehörige Arbeiten bündeln, zielgerichtete Tests, Regression an Meilensteinen. Bei Blockern kurz Ursache, kleinste tragfähige Lösung und Release-Relevanz klären; optionale Verbesserungen dokumentieren und nur nach Freigabe verschieben. Rechtliche Dokumentation parallel fortführen. Vollständige Dateien mit Pfaden als ZIP, manuelle Übernahme, ein Terminalbefehl und Ergebnis abwarten. Keine Git-/Deploy-/SDK-/CLI-/Monitoring-Änderung ohne Freigabe. Sicherung nach vier tatsächlichen abgeschlossenen Änderungen; Korrekturversuche nicht separat zählen. Keine Löschung fremder Projekte oder .emu. Chatwechsel bei Bedarf mit drei aktualisierten Dokumenten. Retro Collection vorerst pausiert; separat Git sichern und verifizieren vor etwaiger Löschung, nicht Teil dieses Releases.

## Historischer Stand vor Schritt 9
Entwicklung 1.2.1+13 (zuletzt bestätigter Buildstand). Schritt 6.8 Git-Checkpoint 152b6dd9a9203c201ee8cf6e58c037db6f6d6b79. Schritt 7 technisch abgeschlossen, Sicherung 530 bestätigt. Schritt 8.1–8.11 im vereinbarten technischen Umfang abgeschlossen; 8.12 Rechtsprüfung in Schritt 10; 8.13 Bestandsprüfung abgeschlossen, praktische Zahlungstests beider Anbieter nach ausdrücklicher Entscheidung vom 14.12. in Schritt 12. Aktuell 573 fortgeschriebene Prüfungen, letzte Sicherung 571 (8.9, 11.12., 82 MB, GZIP/TAR/cmp bestätigt). Sicherungszähler 1/4 vor Dokumentationsübernahme. Nächste Aktion 8.14 Übernahme, 8.15 Gesamtregression und Sicherung, danach 9–13. Kein neuer Git-Push oder Deployment seit Schritt 6.8; Monitoring V2 disabled laut Entwicklungsstand.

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
| 4 Flutter/Android-Kompatibilität, 16-KB-Seiten | Android-AAB erfolgreich; 16-KB-Kompatibilität separat prüfen; keine SDK-Upgrades ohne Freigabe |
| 5 Versionsanzeige | Git-Historie belegt automatische Anzeige/Versionsverlauf; Splash-Altanzeige bei Release prüfen |
| 6 xNn-Herstellerlink | Status nicht eindeutig belegt, prüfen |
| 7 Mehrere Spulen mit individuellen Restgewichten | umgesetzt, Anlege-Reihenfolge |
| 8 Spulenauswahl bei Druckjobs/Bestandsänderung | umgesetzt laut Arbeitsstand; abschließende Regression inklusive Rückbuchung |
| 9 Farbpunkte im Kostenrechner | vorgesehen; finalen UI-Stand prüfen |
| 10 Web-/Android-Tests | Web- und Android-Build erfolgreich; Geräte-/E2E-Sonderfälle offen |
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
6.7.7 Technische Dokumentation: übernommen
6.7.8 TAR.GZ-Abschlusssicherung: abgeschlossen (509)
6.8 Git: abgeschlossen, Remote-Abgleich bestätigt

5. Schritt 7 – Google Play Billing
Implementierung und automatisierte Prüfungen abgeschlossen; Praxisprüfung offen
Schritt	Aufgabe	Status
7.1	Bestehende Billing-Implementierung analysieren	Abgeschlossen im dokumentierten Umfang
7.2	Serverseitige Kaufverifizierung	Abgeschlossen im dokumentierten Umfang
7.3	Sichere Zuordnung zum Firebase-Konto	Abgeschlossen im dokumentierten Umfang
7.4	Benutzerwechsel während Kaufvorgang	Abgeschlossen im dokumentierten Umfang
7.5	Parallele Initialisierungen absichern	Abgeschlossen im dokumentierten Umfang
7.6	Wiederherstellung bestehender Käufe	Abgeschlossen im dokumentierten Umfang
7.7	Kauf erst nach erfolgreicher Verifizierung abschließen	Abgeschlossen im dokumentierten Umfang
7.8	Verlängerung und Ablauf von Abonnements	Abgeschlossen im dokumentierten Umfang
7.9	Kündigungen und Rückerstattungen	Abgeschlossen im dokumentierten Umfang
7.10	Kontolöschung bei aktivem Play-Abonnement	Abgeschlossen im dokumentierten Umfang
7.11	Android-Build und praktischer Kauftest	AAB erfolgreich; echter Kauf offen (Schritt 12 verbindlich)
7.12	Technische und rechtliche Dokumentation	Übernommen
7.13	Abschlussregression und Sicherung	Abgeschlossen (530; Praxis offen)

Auch hier handelt es sich überwiegend um die Überprüfung und Absicherung einer bestehenden Funktion.
6. Schritt 8 – Paddle und Web-Premium
Technisch bearbeitet; abschließende Regression und Praxisfreigabe offen
Paddle ist bereits in FilaLog integriert. Wir müssen es nicht vollständig neu entwickeln, sondern die bestehende Implementierung absichern und überprüfen.
Schritt	Aufgabe	Status
8.1	Bestehende Paddle-Implementierung analysieren	Technisch abgeschlossen; Praxis in Schritt 12
8.2	Checkout-Referenzen und Benutzerzuordnung	Technisch abgeschlossen; Praxis in Schritt 12
8.3	Benutzerwechsel während eines Checkouts	Technisch abgeschlossen; Praxis in Schritt 12
8.4	Webhook-Signaturprüfung	Technisch abgeschlossen; Praxis in Schritt 12
8.5	Doppelte und parallele Webhooks absichern	Technisch abgeschlossen; Praxis in Schritt 12
8.6	Premium-Freischaltung serverseitig überprüfen	Technisch abgeschlossen; Praxis in Schritt 12
8.7	Abonnementverlängerungen	Technisch abgeschlossen; Praxis in Schritt 12
8.8	Kündigungen und Ablauf von Premium	Technisch abgeschlossen; Praxis in Schritt 12
8.9	Rückerstattungen	Technisch abgeschlossen; Praxis in Schritt 12
8.10	Kontolöschung bei aktivem Paddle-Abonnement	Technisch abgeschlossen; Praxis in Schritt 12
8.11	Kündigung nach bereits erfolgter Kontolöschung	Technisch abgeschlossen; Praxis in Schritt 12
8.12	Gesetzliche Anforderungen an Kündigungsbutton	Rechtliche Prüfung in Schritt 10 offen
8.13	Sandbox-Zahlungstest	Bestandsprüfung abgeschlossen; Zahlungstests verbindlich in Schritt 12
8.14	Technische und rechtliche Dokumentation	Erstellt; Übernahme offen
8.15	Abschlussregression und Sicherung	Offen

Besonders wichtig sind die korrekte Benutzerzuordnung, verspätete Webhook-Ereignisse und der Schutz vor dem Wiederanlegen bereits gelöschter Benutzerdaten.
7. Schritt 9 – Monitoring V2 (historische Nummerierung; aktuelle Fortschreibung am Ende)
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
11.1	Fehlende Materialdichten bearbeiten	➡️ v1.3 (452, Betreiberentscheidung)
11.2	Katalogdaten und Quellenlizenzen prüfen	✅ Technischer Umfang; juristische Freigabe offen
11.3	Versionsanzeige korrigieren	✅ Technisch und praktisch DE/EN
11.4	Splashscreen-Version korrigieren	✅ Technisch; Release-Darstellung prüfen
11.5	Nachbestellfunktion: Hersteller-/Materiallink (früher xNn)	➡️ v1.3 (Betreiberentscheidung 22.12.)
11.6	Farbpunkte im Druckkostenrechner	✅ Bereits vorhanden, Quellabgleich/Screenshot älterer v1.2
11.7	Dropdown im Historie-Tab verbreitern	✅ Bereits vorhanden und durch Betreiber bestätigt
11.8	Backup-Import und -Export absichern	✅ 11.8.1–11.8.3 bestätigt (Release-Regression offen)
11.9	Vier bekannte Analyzer-Infos bereinigen	✅ Analyzer ohne Beanstandungen
11.9.1	Responsive Hauptnavigation (Desktop links, mobil unten)	✅ Technisch und praktisch bestätigt
11.10	Deutsche und englische Übersetzungen abschließend prüfen	⚪

Beim Backup-Import und -Export hatten wir bereits mögliche Schwachstellen entdeckt, beispielsweise nicht vollständig abgewartete Speichervorgänge und eine möglicherweise zu früh angezeigte Erfolgsmeldung.

Diese Punkte sind nicht vergessen.
10. Schritt 12 – Abschließende Release-Prüfung
Offen
Schritt	Aufgabe
12.0.1	Git-Vorsicherung und Remote-Abgleich nach Freigabe
12.0.2	Kontrollierte Speicherbereinigung und Integritätsprüfung nach Freigabe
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
12.16.1	Datenschutz-/Rechts-/Provider-Release-Gate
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
13.15	Verbindliche Datenschutz-/Rechts-/Betriebs-Nachprüfung nach jeder Veröffentlichung


12. Geplante Weiterentwicklung nach v1.2
Diese Aufgaben gehören grundsätzlich zur späteren Weiterentwicklung und sollen uns nicht unnötig bei der aktuellen Veröffentlichung aufhalten.
Aufgabe	Geplant
Barcode-Scanner	v1.3
Barcode-Produktzuordnung	v1.3
Leerspulengewichte	v1.3
452 fehlende Materialdichten	v1.3
Hersteller-/Material-Nachbestelllinks in Filament-Bearbeitungsseite	v1.3
Restgewicht durch Wiegen ermitteln	v1.3
Öffentliche Produktwebseite und Home-Zugang (eigenes FilaLog-Design)	v1.3
Optionale sichere Druckeranbindung und Werkstattverwaltung	v2.0 (stufenweiser Zielrahmen)
Erweiterte Filament-Masterdatenbank	Fortlaufend
Weitere Hersteller und Materialien	Fortlaufend
iOS-Version	Später

Die vollständige Erweiterung der Masterdatenbank geht über die für v1.2 erforderliche Ergänzung der Materialdichten hinaus.


**Abgrenzung:** 452 Dichten stehen in der jüngsten Roadmap unter v1.2, ältere Planung nennt v1.3. Vor Schritt 11 Umfang ausdrücklich entscheiden, nicht stillschweigend streichen. Alle offenen Punkte bleiben erhalten.

## Ergänzung 14.12.2026 – verbindliche Freigabegrenzen
Schritt 12: isolierte Testumgebung für aktuellen Paddle-Code vor externen Webhooks sicherstellen; Sandbox-Ziel zeigt derzeit auf produktives Firebase-Projekt. Keine Simulation gegen dieses Ziel ohne Freigabe. Vollständige praktische Prüfliste siehe PADDLE_BILLING.md; Google Play gemäß GOOGLE_PLAY_BILLING.md (Verschiebung inzwischen bestätigt). Schritt 10: § 312k BGB, Merchant-of-Record-Rollen und UID-Entfernung statt pauschaler Anonymisierung prüfen. Schritt 9: Kaufstatistik einschließlich Verlängerungen, Netto nach Erstattung, Status-/Ablaufkonsistenz, Sandbox-Ausschluss und Quellenbezeichnung prüfen. Keine Aktivierung ohne Freigabe.

## Aktuelle Fortschreibung 14.12.2026 – Monitoring (Vorrang vor älteren Nummerierungen)
9.4.9 technisch abgeschlossen: Google Play und Paddle Kaufereignisse; vier übrige serverseitige Konstanten bewusst nicht angebunden, Nutzerfreigabe. 584 Prüfungen, Sicherungszähler 1/4 vor Dokumentationsübernahme. 9.5 Datenschutz/Zugriff: Quellcodeabgleich dokumentiert; TTL für dedup.expiresAt, Live-Regeln/App Check/IAM vor Aktivierung verifizieren, Aufbewahrung und Rechtsgrundlagen in Schritt 10 klären. 9.6 Kosten, 9.7 Regression, 9.8 Dokumentation/Sicherung. Keine Aktivierung oder Deployments ohne Freigabe.

## Fortschreibung 15.12.2026 – Schritt 9.5 und 9.6 (historischer Stand)
- 9.5: Nutzerterminal bestätigt git diff --check und 59/59 gezielte Backendtests. Keine neuen Testfälle. Fortgeschriebener Prüfstand 584 (574 automatisiert/technisch, 10 praktisch), Sicherungszähler 2/4 vor diesem Paket, 3/4 erst nach erfolgreicher Übernahme und Prüfung.
- Firestore Standard, (default), eur3 (Europa Multi-Region), Google-verwaltete Verschlüsselung, Echtzeit aktiv. Löschschutz, PITR und geplante Datenbanksicherungen deaktiviert. Quellarchive ersetzen keine produktive Datensicherung; Schutzbedarf vor Release bewerten, keine Konfigurationsänderung vorgenommen.
- TTL-Richtlinie dedup / expiresAt / Offset 0 Sekunden laut Console vorhanden, Status „Wird bereitgestellt“. Ablauf nach 48 Stunden im Code; tatsächliche Löschung asynchron, nicht exakt nach 48 Stunden garantiert. Aktiven Status vor Rollout bestätigen; TTL gilt sammlungsgruppenweit. Keine tatsächliche Löschung nachgewiesen.
- Monitoring V2 bleibt im Entwicklungsstand disabled. Live-Regeln, App Check, IAM und TTL-Funktion vor Freigabe prüfen. Keine Aktivierung, kein Deployment, keine Git-Änderung.

### Kostenbestandsaufnahme und Modell (9.6)
Console 15.12.2026 07:13 GMT+1: 100/50.000 Reads, 3/20.000 Writes, 0/20.000 normale Deletes im aktuellen Kontingentzeitraum; kein 30-Tage-Durchschnitt. Abrechnung Oktober 0,00 EUR, November 0,11 EUR, Dezember bis 15.12. 0,02 EUR vor Einsparungen, 0,00 EUR netto, Prognose 0,00 EUR. Abrechnungskonto kostenpflichtig. Monitoring V2 noch nicht im Betrieb gemessen.
Modell je akzeptiertem Clientevent: Gast 1 Read, registriert 2 Reads, jeweils 2 Writes und 1 spätere TTL-Löschung. Ohne Wiederholungen, Admin-Abfragen und sonstige App-Nutzung. Freikontingente projektweit geteilt: 50.000 Reads, 20.000 Writes und 20.000 normale Deletes täglich, TTL-Löschungen ohne Freikontingent. Kalkulationsannahmen (keine verifizierten EUR-Tarife): 0,06/0,18/0,02 EUR je 100.000 Reads/Writes/TTL-Deletes. 30 Tage, 20 Events je Nutzer/Tag, sämtliche freien Reads/Writes verfügbar, registrierte Nutzer als Modell. Keine DAU-Erhebung dafür.

| Nutzer/Tag | Events/Tag | Writes/Tag | Modellkosten EUR/Monat |
|---:|---:|---:|---:|
| 10 | 200 | 400 | 0,0012 |
| 50 | 1000 | 2000 | 0,006 |
| 100 | 2000 | 4000 | 0,012 |
| 250 | 5000 | 10000 | 0,03 |
| 500 | 10000 | 20000 | 0,06 |
| 1000 | 20000 | 40000 | 1,20 |

Nur Operationskosten; keine Garantie für Gesamtkosten, Functions-Rechenzeit, Speicher, Netzwerk, Admin-Abfragen und übrige Nutzung fehlen. Exakte regionale EUR-Preise und realen Verbrauch nach Freigabe prüfen. Ziel möglichst 0 EUR, unter 5 EUR monatlich. Keine Funktionsstreichung aus Kostengründen erforderlich nach aktuellem Modell.
Vorhandenes monatliches Warnbudget 1 EUR, tatsächliche Ausgaben 50/90/100 Prozent (0,50/0,90/1 EUR), alle Dienste, Einsparungen berücksichtigt, E-Mail an Abrechnungsadministratoren und Nutzer aktiviert. Nur Benachrichtigungen, keine automatische Dienstpausierung. Projektname deutet auf FilaLog, ausgewählte Projekt-ID nicht sichtbar (1 von 2); vor Rollout bestätigen. Budget unverändert lassen; keine harte Kostengrenze, Abrechnungsverzögerung möglich.

9.6 fachlich im Modell abgeschlossen, Dokumentationsübernahme ausstehend. 9.7 Regression, 9.8 Abschlussdokumentation und Sicherung, danach 10 Rechtstexte. Offene Live-Freigabepunkte bleiben erhalten.

## Fortschreibung 15.12.2026 – Schritt 9.7 bis 9.7.6.5.6.8
Dieser Abschnitt hat Vorrang vor älteren Statusangaben. Nachweise beruhen auf den im Projektverlauf bestätigten Terminalausgaben und bisherigen Quellcodeanalysen; das aktuelle Archiv enthält nur Dokumentation. Keine erneute Quellcode- oder Live-Prüfung durch dieses Paket.
### Verbindlicher aktueller Arbeitsplan
9.6 Kostenprüfung und Dokumentation übernommen; 9.7.1–9.7.5 erste Regression abgeschlossen (548/548 Ausführungen). 9.7.6 Dashboard-Vollständigkeit ergänzt und sieben Bereiche freigegeben: Nutzerübersicht, Nutzungsentwicklung, Plattformen, Funktionsnutzung, Bestandsstatistik, Premium/Abos, Einnahmen. Keine Einzelprofile, DAU/WAU/MAU oder zusätzliche Identifikatoren.

| Schritt | Aufgabe | Status |
|---|---|---|
| 9.7.6.1–9.7.6.4 | Analyse, Kennzahlen, Freigabe und Datenschutzprinzipien | Abgeschlossen |
| 9.7.6.5.1 | UTC-Zeitstatistik | Abgeschlossen |
| 9.7.6.5.2 | Bestandsstatistik | Abgeschlossen |
| 9.7.6.5.3 | Premiumstatistik | Abgeschlossen |
| 9.7.6.5.4 | Kauf-/Refundstatistik | Abgeschlossen |
| 9.7.6.5.5 | Ereignisoptimierung und Rechnertests | Abgeschlossen |
| 9.7.6.5.6.1–7 | Legacy-Analyse, Flutter-Aufrufe, lokale Bereinigung, Backend-No-ops, doppelte Admin-Datei, Regression | Abgeschlossen |
| 9.7.6.5.6.8 | Dokumentation | Übernahme und Diff-Prüfung ausstehend |
| 9.7.6.6 | Modulares Admin-Dashboard mit sieben Bereichen | Offen, nächste Umsetzung |
| 9.7.6.7 | DE/EN-Übersetzungen | Offen |
| 9.7.6.8 | Dashboard-Tests und visuelle Prüfung | Offen |
| 9.8 | Monitoring-Gesamtabschluss, Dokumentation und Sicherung | Offen |
| 10 | Rechtstexte DE/EN | Offen |
| 11 | Restfunktionen v1.2 | Offen |
| 12 | Releaseprüfungen einschließlich echter Play-/Paddle-Zahlungen | Offen |
| 13 | Veröffentlichung nach Freigabe | Offen |

Aktuell 607 fortgeschriebene Prüfungen, letzte Regression 571/571 Ausführungen. Letzte bestätigte Sicherung 607 vom 15.12.2026 11:44, 82 MB, GZIP/TAR geprüft; Sicherungszähler 1/4 vor Dokumentationsübernahme, danach 2/4. Speicher 1,6 GB frei, 90 % belegt. Keine automatische Löschung von Archiven. Keine Git-, CLI-, SDK- oder Deployment-Änderung. Monitoring V2 disabled; produktive Altbestände nicht gelöscht. Vor Aktivierung TTL, Live-Konfiguration, Budgetprojekt, Rechtsgrundlagen und Aufbewahrung prüfen. Keine Aktivierung ohne Freigabe. Alte nummerierte Roadmap-Tabellen sind historisch, nicht als paralleler Arbeitsauftrag verwenden.

## Fortschreibung 16.12.2026 – Schritt 9.8
Dieser Abschnitt hat Vorrang vor früheren Status- und Planangaben. Grundlage sind die bestätigten Terminalausgaben, Screenshots und dokumentierten Implementierungsschritte. Das aktuelle Archiv enthält ausschließlich Dokumentation; keine erneute Quellcode-, Live- oder Rechtsprüfung. Abschluss von 9.8 erst nach bestätigter Übernahme und Diff-Prüfung.

| Schritt | Aufgabe | Status |
|---|---|---|
| 1–6 | Entwicklung, Sync, Sicherheit, Kontolöschung | Technisch abgeschlossen |
| 7 | Google Play Billing | Technisch abgeschlossen; reale Käufe in 12 |
| 8 | Paddle | Technisch abgeschlossen; reale Käufe in 12 |
| 9.1–9.7.6.5 | Monitoring-Backend, Ereignisse, Legacy-Bereinigung | Abgeschlossen im Entwicklungsstand |
| 9.7.6.6 | Modulare sieben Dashboard-Bereiche | Abgeschlossen |
| 9.7.6.7 | Einheitlich deutsche interne Oberfläche und Formate (statt DE/EN) | Abgeschlossen |
| 9.7.6.8.1–4 | Regression, Datenvertrag, Sicherheit | Abgeschlossen im Prüfumfang |
| 9.7.6.8.5 | Visuelle Vorschau, aufklappbare Bereiche, Feinschliff | Abgeschlossen im Prüfumfang |
| 9.7.6.8.6 | Abschließende technische Bewertung | Abgeschlossen |
| 9.8 | Gesamtabschluss und Dokumentation | Übernahme/Diff-Prüfung offen |
| 10 | Rechtliche Überarbeitung DE/EN | Nächster Schritt nach 9.8 |
| 11 | Restfunktionen v1.2 | Offen |
| 12 | Releaseprüfungen | Offen |
| 13 | Veröffentlichung nach Freigabe | Offen |

Aktuell 672 fortgeschriebene Prüfungen, letzte bestätigte Sicherung 672 vom 16.12.2026, 82 MB, GZIP/TAR geprüft. Zähler 0/4 vor diesem Paket, 1/4 nach bestätigter Übernahme. Keine weitere funktionale Dashboard-Änderung vorgesehen. Ältere Roadmap-Tabellen sind historische Arbeitsstände, keine parallelen Arbeitsaufträge.

### Freigabevorbehalte
Monitoring V2 bleibt im Entwicklungsquellcode disabled. Keine Aktivierung, kein Deployment, keine Git-, SDK- oder CLI-Änderung. Vor Freigabe produktive Functions, Regeln, IAM/App Check, TTL-Status (dedup/expiresAt, 48 Stunden im Code, asynchrone Löschung), Budgetprojekt und tatsächliche Kosten prüfen. Echte Play-/Paddle-Käufe, Erstattungen und Statistikzuordnung, reguläre App-Integration einschließlich Theme und echtes Android-Gerät in Schritt 12 prüfen. Rechtsgrundlagen, Informationspflichten, Aufbewahrung, Altbestände und Dienstleister in Schritt 10 klären. Keine produktiven Altbestände gelöscht. Quellarchive sind keine Datenbanksicherungen. Globaler Diff-Check wegen historischer Leerzeichen in web/premium/index.html noch zu bereinigen; gezielte Prüfungen bestanden. Speicher zuletzt 1,1 GB frei, 93 % belegt; vor Builds prüfen, keine Sicherungen ohne Zustimmung löschen.

## Historische Fortschreibung 17.12.2026 – Abschluss Monitoring und bisherige Rechtstexte

Dieser Abschnitt und die aktuelle Stand-Zeile haben Vorrang vor früheren historischen Planungen, Prüfzahlen und offenen Statusangaben. Grundlage: am 16.12. bestätigte Übernahme der Monitoring-Abschlussdokumentation, Nutzer-Terminalausgaben und praktische Bestätigungen vom 16.–17.12. Keine vollständige neue Quellcode-, Live- oder Rechtsprüfung durch diese Dokumentation. Falls die drei Dokumente seit 16.12. manuell geändert wurden, vor Übernahme mit aktuellen Originalen zusammenführen.

Schritt 9.8 ist nach Übernahme/Diff-Prüfung abgeschlossen. Monitoring V2 bleibt im Entwicklungsquellcode disabled. Technische Arbeiten zu Kontolöschung, Play, Paddle und Monitoring nicht ohne konkreten neuen Fehler erneut aufrollen. Reale Provider-/Releaseprüfungen in Schritt 12. Keine neue Git-Sicherung, Live-Aktivierung, Provideränderung, SDK-/CLI- oder Deployment-Änderung bestätigt.

Schritt 10.1 Bestandsaufnahme abgeschlossen. 10.2 Impressum DE/EN technisch überarbeitet; Umsatzsteuer-ID/Wirtschafts-ID nach Originalunterlagen und einschlägige Kontaktpflichten noch klären. Der Nutzer möchte private Telefonnummer nicht veröffentlichen, soweit rechtlich zulässig. Keine Rechtsfreigabe. 10.3 Urheberrecht DE/EN überarbeitet. 10.4 Bildnachweise, Quellen/Lizenzen und Google-Anmeldung im geprüften Umfang abgeschlossen. Nächster fachlicher Schritt **10.5 Haftungshinweise**. Danach noch Verbraucherinformationen, Premium-/Abo-Bedingungen, Erstattung, Widerruf, Kündigungsanforderungen, AGB/Nutzungsbedingungen, Datenschutzerklärung, App/Web/Provider-Abgleich und rechtliche Abschlussprüfung; Detailnummerierung und Reihenfolge nach 10.5 abstimmen. Schritte 11 (Restfunktionen), 12 (Releaseprüfungen), 13 (Veröffentlichung) offen. Keine automatische rechtliche Freigabe durch technische Umsetzung.

Letzter tatsächlicher Flutter-Gesamtlauf 396/396 (01:27), Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos in storage_service.dart 232/433/434/435, Speicher /home 932 MB frei/94 % belegt. Letzter bestätigter Git-Checkpoint 152b6dd9a9203c201ee8cf6e58c037db6f6d6b79. Letzte bestätigte Quell-Sicherung 684 am 17.12., 82 MB, GZIP/TAR bestätigt, SHA256 8005059057ea04e6b0190fc20a724853a91dbd7922a3868c19551648c53fd195. Die zusätzliche Sicherung mit 700 Prüfungen ist zum Zeitpunkt der Erstellung noch ausstehend; nach bestätigter Übernahme dieses Dokumentationspakets Zähler 3/4, nach bestätigter neuer Gesamtsicherung 0/4. Quellarchive keine produktiven DB-Sicherungen.

### Verbindliche nächste Aufgaben
| Schritt | Aufgabe | Status |
|---|---|---|
| 1–6 | Datensicherheit, Sync, Kontolöschung, Emulatorpraxis | abgeschlossen im vereinbarten Umfang |
| 7 | Google Play | technisch abgeschlossen, echte Tests in 12 |
| 8 | Paddle | technisch abgeschlossen, Rechtsprüfung in 10 und echte Sandbox in 12 |
| 9 | Monitoring V2 | technisch abgeschlossen; disabled |
| 10.1 | Bestandsaufnahme Recht | abgeschlossen |
| 10.2 | Impressum DE/EN | technisch fertig; offene IDs/Kontaktprüfung |
| 10.3 | Urheberrecht DE/EN | abgeschlossen im Prüfumfang |
| 10.4 | Bildnachweise, Quellen, Lizenzen, Google-Button | abgeschlossen im Prüfumfang |
| 10.5 | Haftungshinweise | nächster fachlicher Einstieg |
| 10 weitere Seiten | Verbraucherinformationen, Premium, Erstattung, Widerruf, Kündigung, AGB, Datenschutz, Abgleich und Rechtsprüfung | offen |
| 11 | Restfunktionen v1.2 | offen |
| 12 | Releaseprüfungen | offen |
| 13 | Veröffentlichung | nur nach Freigabe |

Praktische Google-Anmeldung / echte Registrierung von neuem Google-Konto, Android und Google-Reauth in Schritt 12. Web-Kontoauswahl und Abbruch bestätigt; nichts davon als erfolgreich erstelltes oder angemeldetes Konto zählen. Weitere echte Play/Paddle/Monitoring-Prüfungen bleiben wie dokumentiert offen.
Schritt 11: zusätzlich rechtliche Seitenfuß-Version 1.0.0 bei Entwicklung 1.2.1+13, globale Diff-Whitespace-Bereinigung web/premium/index.html, Katalog-Arbeitsdateien/Backup-Assets prüfen ohne ungefragtes Löschen. Umfang der 452 historischen fehlenden Dichten in v1.2/v1.3 ausdrücklich klären; übrige ursprüngliche Aufgaben erhalten. Admin-Oberfläche bleibt nur Deutsch. Reguläre App und Rechtstexte DE/EN.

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


### Historischer Fortsetzungsplan vor 10.9 (durch aktuelle Fortschreibung ersetzt)

| Schritt | Aufgabe | Status |
|---|---|---|
| 1–6 | Sicherheit, Sync, Kontolöschung und Emulatorpraxis | abgeschlossen im vereinbarten Umfang |
| 7 | Google Play | technisch abgeschlossen; reale Tests in 12 |
| 8 | Paddle | technisch abgeschlossen; offene Rechtsprüfung und Sandbox in 12 |
| 9 | Monitoring V2 | technisch abgeschlossen, disabled |
| 10.1 | Bestandsaufnahme | abgeschlossen |
| 10.2 | Impressum DE/EN | technisch fertig; offene Kontakt-/ID-Prüfung |
| 10.3 | Urheberrecht DE/EN | abgeschlossen im Prüfumfang |
| 10.4 | Bildnachweise, Quellen/Lizenzen, Google-Anmeldung | abgeschlossen im Prüfumfang |
| 10.5 | Haftungshinweise | abgeschlossen im Prüfumfang |
| 10.6 | Verbraucherinformationen | abgeschlossen im Prüfumfang |
| 10.7 | Premium & Abonnement | abgeschlossen im Prüfumfang |
| 10.8 | Rückerstattungsrichtlinie inklusive 10.8.1 Navigation | abgeschlossen im Prüfumfang |
| Sicherung | Dokumentationsübernahme, danach 761er TAR.GZ | inzwischen bestätigt |
| 10.9 | Widerrufsbelehrung und Widerrufsfunktion | damaliger nächster fachlicher Schritt; aktueller Teilstand siehe Dokumentende |
| 10.10 | Kündigungszugang und -anforderungen | offen |
| 10.11 | Nutzungsbedingungen/AGB | offen |
| 10.12 | Datenschutzerklärung DE/EN | offen, bewusst letzter umfangreicher Text |
| 10.13 | Rechtlicher Gesamtabgleich App/Web/Provider | offen |
| 10.14 | Abschlussregression, Dokumentation und Sicherung | offen |
| 11 | Restfunktionen v1.2 | offen |
| 12 | Releaseprüfungen, reale Kauf-/Provider-/Gerätetests | offen |
| 13 | Veröffentlichung | nur nach Freigabe |

Schritt 11/12/13 bleiben vollständig erhalten (einschließlich Versionsanzeige im Rechtsseitenfuß, 16-KB-Kompatibilität, xNn-Link, Farbpunkte, Katalogumfang/452 Dichten, Git-Abgleich und Freigabegrenzen). Die frühere gezielte Whitespace-Problematik in web/premium/index.html ist im betroffenen Dateibereich durch die vollständige Überarbeitung in 10.7 und Diff-Check erledigt; globaler Diff-Check nicht erneut bestätigt. Keine abgeschlossenen Bereiche ohne konkreten neuen Fehler erneut aufrollen.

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

### Historischer Arbeitsplan nach der 844er-Sicherung (durch aktuelle Fortschreibung ergänzt)

| Schritt | Aufgabe | Status |
|---|---|---|
| 1–6 | Sicherheit, Sync, Kontolöschung und Emulatorpraxis | abgeschlossen im vereinbarten Prüfumfang |
| 7 | Google Play | technisch abgeschlossen; reale Tests in 12 |
| 8 | Paddle | technisch abgeschlossen; offene Rechtsprüfung und Sandbox in 12 |
| 9 | Monitoring V2 | technisch abgeschlossen, disabled |
| 10.1–10.8.1 | Bestandsaufnahme, Impressum, Urheberrecht, Bildnachweise, Google-Anmeldung, Haftung, Verbraucherinformationen, Premium, Refund und Navigation | abgeschlossen im jeweiligen Prüfumfang; frühere Freigabevorbehalte erhalten |
| 10.9.1 | Widerrufsbelehrung DE/EN | abgeschlossen im Prüfumfang |
| 10.9.2 | Hervorgehobener Zugangsweg und Anbieterwahl | abgeschlossen im Prüfumfang |
| 10.9.3.1 | Validierung, Empfangslogik, Nachrichtentexte | abgeschlossen im Prüfumfang |
| 10.9.3.2 | Firestore-Repository und Missbrauchszähler | abgeschlossen im Prüfumfang |
| Sicherung | Drei Dokumente übernehmen, danach neue 844er-TAR.GZ | inzwischen bestätigt, danach 0/4 |
| 10.9.3.3 | STRATO-Versandadapter und persistente Eingangsbestätigung/Zustellzustände | nächster fachlicher Schritt nach bestätigter Sicherung |
| 10.9.3 – weitere Teilpakete | Öffentlicher HTTPS-Endpunkt, sichere Vertrauensgrenze, begleitender Missbrauchs-/Kostenschutz, Bereinigung/Aufbewahrung, DE/EN-Formular (zweistufig), eigener Link in Anbieterwahl, Fehler-/Retry-/E2E-Prüfung | offen; kein produktiver Betrieb bis zur Freigabe |
| 10.10 | Kündigungszugang und Anforderungen | offen |
| 10.11 | Nutzungsbedingungen/AGB | offen |
| 10.12 | Datenschutzerklärung DE/EN | offen, bewusst letzter umfangreicher Text |
| 10.13 | Rechtlicher Gesamtabgleich App/Web/Provider | offen |
| 10.14 | Abschlussregression, Dokumentation und Sicherung | offen |
| 11 | Restfunktionen v1.2 | offen |
| 12 | Releaseprüfungen, reale Kauf-/Provider-/Gerätetests | offen |
| 13 | Veröffentlichung | nur nach Freigabe |

### Arbeitsauftrag für die eigene Funktion

- Bestehende Verkäuferlinks nicht erneut umarbeiten ohne Bedarf. Nur für unmittelbar mit FilaLog geschlossene Verträge eigene Funktion ergänzen; keine eigene Erstattung an Paddle-/Play-Verkäufer auslösen. Keine automatische Beendigung, Löschung oder Entitlement-Änderung durch Widerrufseinreichung.
- Nächste kleine Backend-Etappe: Versand über bestehendes STRATO-Postfach, feste Absenderadresse und getrennte Empfänger-/Supportzustände; keine generische Mailrelay-Funktion. Geeignete wartbare SMTP-Bibliothek prüfen (z. B. Nodemailer, keine eigene SMTP-Implementierung); Paket-/Lockfile-Änderung erst nach gesonderter Nutzerfreigabe. In der Testumgebung Mock-Transport, kein echter Versand. Realer Test nur mit Freigabe, Testempfänger und geprüften Kosten-/Versandgrenzen.
- Unverzügliche Eingangsbestätigung auf dauerhaftem Datenträger mit Erklärung, Eingangsdatum/-uhrzeit und Vorgang als Ziel. Zuerst dauerhaft akzeptieren; idempotente Zustellzustände, begrenzte Wiederholungen/Fehlerbehandlung, kein stiller Verlust und keine falsche Versandmeldung. SMTP-Timeout/unklarer Versand darf nicht als bestätigte Zustellung dargestellt werden. Kein dauerhaft laufender Dienst und keine unkontrollierten Wiederholungen; Ausfall-/Wiederaufnahmeverfahren konkret testen.
- Öffentliche Funktion und Bestätigungsfunktion ohne unnötige Barrieren; kein Zwang zur FilaLog-Anmeldung, Formular fragt nur Name, Vertragsidentifikation und elektronischen Bestätigungsweg. Servervalidierung, kleine Body-Größe, nur erforderliche Methoden/Content-Type, keine untrusted Weiterleitungsheader als vertrauenswürdige Quell-IP ungeprüft verwenden, keine Rückgabe fremder Erklärungen/PII, sinnvolle Anfragen-/Versandlimits und Kostenkontrolle. Rate-Limits dürfen nicht heimlich eine gültige Erklärung als empfangen ausgeben; alternative Erklärungswege und Zumutbarkeit vor Freigabe beurteilen.
- Vor öffentlichem Betrieb Abbau veralteter HMAC-Zähler mit begrenztem Aufwand, kein aktiviertes kostenpflichtiges TTL ohne ausdrückliche Freigabe; konkrete Aufbewahrungsfristen für Erklärungen/Bestätigungen, Postfach und Logs klären. Die ersten beiden Module nutzen keine Roh-IP als Dokumentfeld, technische Logs der Plattform separat prüfen.
- Vor 10.14 Rechtsabgleich in 10.13 einschließlich der offenen direkten FilaLog-Vertrags-/§ 312 Abs. 1a BGB-Frage, Nachweis einer ordnungsgemäßen Widerrufsbelehrung/Bestätigung, tatsächlicher Providervertragsrolle, Sichtbarkeit/Erreichbarkeit und Sprach-/Theme-/Geräte-Prüfung. Praktische echte Providerabläufe in 12, keine echten Käufe, Widerrufe, Rückerstattungen oder produktive Änderungen ungefragt auslösen.

Bisherige Freigabevorbehalte (Kontakt-/Telefon-/ID-Angaben, deutsche Jahresabos/Paddle nach Erstlaufzeit, Rechnung/Bestätigung, tatsächliche Google- und Paddle-Zahlungsabläufe, Datenflüsse und Datenschutz, Versionsanzeige, 16-KB-Kompatibilität, xNn-Link, Farbpunkte und Katalog/452 Dichten) vollständig erhalten. Keine bereits abgeschlossenen Bereiche ohne konkreten neuen Fehler erneut aufrollen.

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

### Verbindliche Fortsetzung nach der bestätigten 951er-Sicherung

| Schritt | Aufgabe | Status |
|---|---|---|
| 1–9 | Sicherheit, Sync, Kontolöschung, Google Play Billing, Paddle, Monitoring | Im vereinbarten technischen Prüfumfang abgeschlossen; reale Anbieter-/Releaseprüfungen in 12, Monitoring disabled |
| 10.1–10.8.1 | Rechtstexte bis Refund einschließlich Navigation | Im jeweiligen Prüfumfang abgeschlossen; alle bisherigen Rechtsvorbehalte gelten |
| 10.9.1–10.9.3.6 | Widerrufsbelehrung, öffentliche Anbieterwahl, Backendkern, Speicherung, SMTP-Adapter, HTTP-Controller, Wartungslogik, IP-unabhängiger Schutzmodus | Im bestätigten Prüfumfang abgeschlossen |
| Sicherung | Drei vollständige Dokumente übernehmen; danach 951er-TAR.GZ | Jetzt fällig; erst danach 0/4 |
| 10.9.3.7 | DE/EN-Formular und Benutzerführung für unmittelbar mit FilaLog geschlossene Verträge | Nächster fachlicher Schritt |
| 10.9.3.8 (anschließend, bei Bedarf in Teilpaketen) | Kontrollierte Firebase-/Hosting-Anbindung, abgesicherter Testpfad ohne reale Erklärungen/E-Mails, Konfiguration und End-to-End-/Fehlerszenarien | Offen; Freigabegrenzen beachten |
| 10.9 Abschluss | Gesamtabgleich Widerruf und praktikable Wiederaufnahme/Operatorverfahren, Aufbewahrung und verlässliche Bestätigung, ggf. praktische Produktionsnachweise separat in 12 | Offen, keine automatische Produktivfreigabe |
| 10.10 | Kündigungszugang und Anforderungen | Offen |
| 10.11 | Nutzungsbedingungen/AGB | Offen |
| 10.12 | Datenschutzerklärung DE/EN | Offen, bewusst letzter umfangreicher Rechtstext |
| 10.13 | Rechtlicher Gesamtabgleich App/Web/Provider | Offen |
| 10.14 | Abschlussregression, Dokumentation und Sicherung | Offen |
| 11 | Restfunktionen v1.2 | Offen |
| 12 | Releaseprüfungen, reale Kauf-/Provider-/Gerätetests einschließlich 16-KB-Kompatibilität | Offen |
| 13 | Veröffentlichung | Nur nach Freigabe |

**Arbeitsauftrag Formular:** Zweistufig, deutlich und öffentlich ohne FilaLog-Login zugänglich, in Deutsch und Englisch, barrierearm, mobil/desktop, passend zur bestehenden Anbieterwahl. Erforderlich sind Name, Vertrag/Vertragsteil und elektronische Bestätigungsadresse; keine zusätzliche Pflicht zu Order-ID, Begründung, Registrierung, Passwort oder Zahlungsdaten. Eindeutige Bestätigungsfunktion, keine Übermittlung allein durch Öffnen des Links. UUID und bestätigte Eingabe bei unklarer Antwort stabil halten, nicht automatisch mit neuer UUID erneut absenden; keine PII in URL, query string oder dauerhaftem lokalen Speicher, keine unkontrollierten Retry-Schleifen. Empfang mit serverseitiger Vorgangs-ID und Zeitstempel verständlich darstellen, getrennt vom Mailversandstatus, bei Fehler/nicht bestätigtem Empfang klare Alternativen E-Mail/Brief, keine falsche Bestätigung. Belastbare Schnittstellentests mit Mock/Emulator; keine Live-Erklärung ohne Freigabe. Bestehende Paddle-/Google-Links und bisherige Flutter-/Web-Navigation nicht unnötig umbauen. Erst echten funktionsfähigen und geprüften Endpunkt als öffentliche produktive Funktion verlinken; keine irreführende Demo oder vermeintlich schon live geschaltete Bestätigungsfunktion.

**Noch zwingend vor Aktivierung:** Genaue öffentliche Routing-/Hosting-Konfiguration und IAM, Node-24-/Functions-Laufzeit, eine einzige öffentliche Route; IP-unabhängigen Modus als vorgeschlagene Alternative fachlich beurteilen, Grenzwerte bei echter Nutzung/Angriffen, Verfügbarkeit und Kosten prüfen. Keine nötige kostenpflichtige Komponente ohne Entscheidung. Secret-Verwaltung und STRATO-Verbindung mit freigegebenem Test, SPF/DKIM/DMARC, SMTP-Limits und tatsächlichen Bestätigungsempfang inkl. Bounce-/Ausfallpfad prüfen. Interne Wiederherstellung/Operator-Sichtung und Bereinigung verlässlich ausführen können, nicht bloß auf erneute Anfrage eines Verbrauchers warten; kein stiller Verlust, keine automatische unklare Re-Sendung. Aufbewahrung und Recht auf Auskunft/Löschung, getrennte Datenflüsse/Support-Postfach klären. Alle bisherigen Rechts-, Kontakt-, Jahresabo-, Preis-/Checkout-, Katalog-, Versions-, xNn-, Farbpunkt-, 16-KB- und Release-Freigabevorbehalte erhalten. Kein unnötiges Wiederaufrollen abgeschlossener Bereiche.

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

### Verbindliche weitere Reihenfolge

| Schritt | Aufgabe | Stand nach diesem Paket |
|---|---|---|
| 10.1–10.8 | Vorherige Rechtspakete | Im früher bestätigten Prüfumfang abgeschlossen |
| 10.9 | Widerruf, Anbieterwege, direktes Formular, Backend, isolierter End-to-End-Test, Firebase-Vorbereitung | Entwicklungs-/Emulator-Prüfumfang abgeschlossen; tatsächliche Aktivierung und Freigabe zwingend offen |
| 10.10 | Kündigungszugang App/Web DE/EN | Technisch abgeschlossen; tatsächliche Anbieterwege und rechtliche Eignung noch offen |
| Sicherung | Drei Dokumente übernehmen/prüfen, 1012er-TAR.GZ | Jetzt fällig; erst nach bestätigtem Archiv 0/4 |
| 10.11 | Nutzungsbedingungen/AGB DE/EN | Nächster fachlicher Schritt nach Sicherung |
| 10.12 | Datenschutzerklärung DE/EN | Letzter umfangreicher Rechtstext, auf fortgeschriebener technischer Dokumentation aufbauen |
| 10.13 | Rechtlicher Gesamtabgleich App/Web/Provider | Offen, einschließlich gesetzlicher Kündigungs-/Widerrufsfunktion, tatsächlicher Vertragspartner und Kontaktpflichten |
| 10.14 | Abschlussprüfung Recht, Dokumentation und Sicherung | Offen, technische und echte Freigaben nicht vermischen |
| 11 | Restfunktionen gemäß verbindlicher v1.2-Roadmap | Unverändert offen |
| 12 | Releaseprüfungen, reale Anbieter-/Geräte-/Laufzeitprüfung | Offen; unten genannte Freigabepunkte zwingend abarbeiten |
| 13 | Veröffentlichung v1.2 | Nur nach Freigabe |

**Kein Abdriften:** Keine weiteren isolierten Widerrufs-Testarchitekturen, zusätzliche Kündigungs-API oder Erweiterungen außerhalb der verbindlichen Aufgaben ohne konkreten neuen Fehler/Bedarf und Zustimmung. Bereits bestätigte Schritte nicht ohne Anlass wiederholen. 10.11 auf die bestehenden Nutzungsbedingungen und tatsächlichen Leistungs-/Vertragsbedingungen beschränken, keine erfundenen AGB-Zusagen. Die frühere 10.9-Aufgabe wird nicht als vollständig produktiv erledigt bezeichnet: offene Pflichtpunkte werden verbindlich in 10.13 (rechtlicher Abgleich) und 12 (kontrollierte Umsetzung/Nachweis) wiederaufgenommen, nicht übersprungen.

**Freigabesperre vor Veröffentlichung:** tatsächliche Anbieterrollen/Erreichbarkeit und Bestätigung von Kündigungen sowie Widerrufen, rechtliche Anforderungen und AGB/Datenschutz entsprechend abgleichen; genau eine öffentliche Widerrufsroute, Gate/Secrets/IAM/Hosting/Export/Link und echte Laufzeit kontrolliert verbinden; Betrieb, tatsächliche unverzügliche Bestätigung inkl. Datum/Uhrzeit/Inhalt auf dauerhaftem Datenträger, STRATO-Versand/Bounce/Operator, verlässliche Wiederaufnahme/Reinigung und Aufbewahrung, alternative Wege bei Störung, Kapazität/Kosten/Missbrauch prüfen. Kein echter Versand, Secret-Setup, Deployment oder Aktivierung ohne ausdrückliche Freigabe. Bestehende Release-Tests (Paddle/Play, Android/16-KB, Web, Restfunktionen usw.) und weitere bereits dokumentierte Freigabepunkte bleiben unverändert bestehen. Nur das vorhandene STRATO-Postfach, Ziel keine zusätzlichen Fixkosten; keine Nullkosten-Garantie. Keine pauschale juristische Freigabe.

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

### Verbindliche Fortsetzung nach der bestätigten Gesamtsicherung

| Schritt | Aufgabe | Aktueller Stand |
|---|---|---|
| 10.1–10.8 | Vorherige Rechtspakete | Im früher bestätigten Umfang abgeschlossen |
| 10.9 | Widerruf inkl. eigenem vorbereiteten Formular/Backend | Entwicklung und Emulator abgeschlossen; produktive Anbindung und Freigabe offen |
| 10.10 | Kündigungszugang | Technisch abgeschlossen; konkrete Anbieter-Eignung offen |
| 10.11 | Nutzungsbedingungen/AGB DE/EN | Technisch und in praktischem Textprüfumfang abgeschlossen |
| 10.12 | Datenschutzerklärung DE/EN | Technisch und in praktischem Textprüfumfang abgeschlossen |
| 10.13 | Gesamtabgleich | Technisch und in dokumentiertem Inhaltsprüfumfang abgeschlossen; verbindliche offene Freigabecheckliste |
| 10.14 | Abschlussregression, Dokumentation und Gesamtsicherung | Regression bestanden; vier Dokumente übernehmen/prüfen und 1042er-Archiv bestätigen |
| 11 | Verbleibende Funktionen v1.2 | Nächster Arbeitsbereich, noch nicht begonnen |
| 12 | Abschließende Release-Prüfung | Offen, einschließlich verbindlicher Freigabenachweise |
| 13 | Veröffentlichung v1.2 | Erst nach Freigabe |

Schritt 11 unverändert in dieser Reihenfolge: 11.1 fehlende 452 Materialdichten bearbeiten (Umfang anhand aktueller Kataloggrundlage verifizieren); 11.2 Katalogdaten/Quellenlizenzen prüfen; 11.3 Versionsanzeige; 11.4 Splashscreen-Version; 11.5 xNn-Herstellerlink; 11.6 Farbpunkte Druckkostenrechner; 11.7 Dropdown Historie-Tab; 11.8 Backup-Import/-Export absichern; 11.9 vier bekannte Analyzer-Infos; 11.10 DE/EN-Abschlussprüfung. Keine vorgezogene Umsetzung anderer Funktionen; Katalog-/Quellenentscheidungen anhand der vorhandenen Planung und tatsächlichen Ausgangsdaten treffen, nicht frei erfinden. Alte Footer-Version 1.0.0 bleibt dem bestehenden Versionsfix zugeordnet.

Alle in `docs/LEGAL_RELEASE_CHECK.md` festgehaltenen Rechts-/Kontakt-/Steuerangaben-, Vertrags-, AGB-/vorvertraglichen Informations-, Datenschutz-, Endgeräte-/SDK-, tatsächlichen Verkäufer-, Jahresabo-, Kündigungs-/Widerrufs-, Aufbewahrungs-, STRATO-, Kosten-/Verfügbarkeits- und Provider-/Store-Freigabepunkte bleiben verbindlich. Offene Punkte nicht durch Abschluss des Entwicklungsabschnitts als erledigt behandeln. Erforderliche Korrekturen und Nachweise vor Veröffentlichung durchführen; möglicherweise schon die Live-Version betreffende Befunde zeitnah mit dem Betreiber klären. Keine Produktivaktivierung, Secrets, zusätzliche Dienste, Git-Änderungen, Deployments, SDK-Updates oder Monitoring-V2-Aktivierung ohne ausdrückliche Freigabe. Die übrigen Schritte 12 und 13 bleiben unverändert.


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
