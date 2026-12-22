# FilaLog – Katalogherkunft, Quellen und Auslieferungsumfang

Stand: 22.12.2026 | Schritt 11.2 | Technische Bestandsaufnahme und bestätigte Asset-Abgrenzung; keine juristische Freigabe.

## 1. Gegenstand und Betreiberangabe

FilaLog verwendet einen eigenständig zusammengestellten und weiterbearbeiteten Filamentkatalog. Der Betreiber hat am 21.12.2026 bestätigt, dass er den überwiegenden Teil seines selbst erstellten Katalogs anhand von Informationen auf den Originalseiten der Hersteller recherchiert hat. Zusätzlich wurden Daten aus SpoolmanDB übernommen und in die eigene Zusammenstellung eingearbeitet. Diese Aussage ist eine Betreiberangabe, kein lückenloser, zeilenbezogener Herkunftsnachweis. Sichtbare Hersteller- und Produktbezeichnungen dienen der Produktzuordnung; sie sollen keine Herstellerpartnerschaft behaupten.

Dieses Dokument betrifft den vorhandenen Katalog für v1.2. Die Recherche der 452 offenen Dichten und eine Erweiterung der Masterdatenbank hat der Betreiber ausdrücklich auf v1.3 verschoben. Keine Ergänzung, automatische Schätzung oder Korrektur von Dichtewerten, Produktnamen, Farbwerten oder sonstigen Katalogdaten in Schritt 11.2.

## 2. Abgeglichener Projektstand

Untersucht wurde die Projektsicherung vom 17.12.2026 (700 fortgeschriebene Prüfungen) einschließlich darin enthaltener Katalog-Arbeitsdateien, des aktiven CSV-Katalogs und des Flutter-Quellcodes. Der Betreiber hat am 21.12. im aktuellen Firebase-Studio-Projekt die identischen SHA256-Prüfsummen für CSV, Lizenz und bisherige pubspec.yaml sowie dieselben Asset-Referenzen bestätigt. Der letzte Gesamtprojektstand nach 10.14 umfasst 1042 Prüfungen und die bestätigte 81-MB-Projektsicherung; diese Bestandsaufnahme selbst ist keine weitere Gesamtregression.

| Datei | SHA256 vor diesem Paket |
|---|---|
| assets/data/filament_catalog.csv | f3791720e3f71b71ae12a9e2b9cc840af1fedbaeb7cb24bfa82b37aa6516b674 |
| assets/data/SPOOLMANDB_LICENSE.txt | 0e32583112190cdace7fcba056c3ccadc1e4952b6fa0f6210c8e6faa8048411e |
| pubspec.yaml | 62c804cd62eadbe5f9f4fc2ce43a607d09c335bb40635acab20f0073877d2b35 |

Der CSV-Katalog enthält 9089 nichtleere Datenzeilen und 37 unterschiedliche Herstellerbezeichnungen. Alle Zeilen besitzen sechs durch Semikolon getrennte Spalten (Brand, Material, Variant, Color, Hex, Density). 8637 Zeilen haben einen syntaktisch positiven endlichen Dichtewert, 452 ein leeres Dichtefeld (270 unterschiedliche Hersteller-/Material-/Variantengruppen und 32 Herstellerbezeichnungen). Das ist eine Zählung, keine fachliche Validierung aller Dichten, Farbwerte, Produktidentitäten oder Rohdaten.

## 3. Herkunftsspuren in vorhandenen Arbeitsdateien

| Vorhandene Datei unter tools/filament_density/ | Befund |
|---|---|
| filalog_catalog_reference_complete.json | 8517 historische Referenzeinträge, fünf Katalogfelder, keine separate Quellenangabe pro Eintrag |
| filalog_catalog_37_combined.json | 28146 historische Arbeitsdatensätze; 7849 mit Source=FilaLog und leerem OriginalData, 20297 mit nichtleerem OriginalData aus dem Community-Abgleich |
| filalog_catalog_prepared.json / filalog_catalog_matched.json | jeweils 20297 historische Datensätze mit CommunityId und OriginalData; die Matched-Datei enthält zusätzlich Angaben zum Abgleich mit der Referenz |
| filalog_community_gesamt_v3.json | 51114 historische Arbeitsdatensätze mit OriginalData |
| spoolmandb/ | 67 lokale JSON-Dateien mit Hersteller-/Produktinformationen dieser Arbeitsquelle |
| manufacturer_density_research.json | 82 historische Recherchepositionen; 25 mit Hersteller-Quelltyp und URL, 57 ohne URL. Quellen wurden für diese Fortschreibung nicht erneut einzeln geöffnet; vorhandene Angaben sind keine erneute Verifizierung aller konkreten Werte. |

Ein orientierender Abgleich des aktuellen CSV anhand der vier normalisierten Felder Hersteller, Material, Variante und Farbe (Kleinschreibung und Leerraum) ergibt 6589 Zeilen mit Namensübereinstimmung in der historischen vollständigen FilaLog-Referenz. Im anderen, kombinierten historischen Arbeitsbestand sind 4801 aktuelle Zeilen nur unter der Kennzeichnung FilaLog, 734 nur unter Datensätzen mit OriginalData, 1220 unter beiden und 2334 unter keiner der beiden Gruppen des Abgleichs auffindbar. Diese vier Zahlen sind ein Namensabgleich und summieren sich auf 9089; **sie beweisen weder die ursprüngliche Herkunft noch den prozentualen Anteil übernommener Inhalte**. Produktvarianten, Übersetzungen, bereits zusammengeführte Quellen, unterschiedliche Farben und Hexwerte sowie Wiederholungen können die Zuordnung beeinflussen. Eine Übereinstimmung ist keine Lizenzfreigabe. Die Arbeitsdateien sind unterschiedliche historische Bearbeitungsstände, nicht der ausgelieferte Katalog.

Die vorhandenen Herstellerinformationen, Recherchedateien und Arbeitsstände belegen, dass FilaLog eine eigene Bearbeitungs-/Zusammenstellungsarbeit ausführt und daneben Community-Daten verarbeitet; die Aussage des Betreibers zu den hauptsächlich verwendeten Original-Herstellerseiten ist gesondert kenntlich gemacht. Ein vollständig belegtes Quellverzeichnis je Produkt und Feld ist aktuell nicht vorhanden. Keine fiktiven URLs oder Berechtigungen ergänzen. Für künftige Katalogweiterentwicklung v1.3 empfiehlt sich ein fortlaufender Quellennachweis (Hersteller-/Produkt-/Datenblatt-URL, Abrufdatum, Feld, Herkunft/Zuordnung, Lizenz/Erlaubnis und Entscheidung). Keine Massenrecherche für v1.2 begonnen.

## 4. SpoolmanDB: vorhandener Lizenznachweis

Quellprojekt: https://github.com/Donkie/SpoolmanDB
Lizenz: https://github.com/Donkie/SpoolmanDB/blob/main/LICENSE

Die am 21.12.2026 erneut eingesehenen öffentlichen Repository- und Lizenzseiten weisen das Projekt als MIT-lizenziert aus. Der Copyright-Vermerk nennt 2024 Donkie. Die MIT-Lizenz gewährt weitreichende Nutzungs-, Bearbeitungs- und Verbreitungsrechte unter der Voraussetzung, den ursprünglichen Copyright- und Erlaubnisvermerk in Kopien bzw. wesentlichen Teilen beizubehalten. Die vom Betreiber bestätigte Lizenzdatei ist im geprüften Quellstand wortgleich mit dem vollständig in der App darstellbaren Lizenztext in lib/legal/widgets/spoolman_license_notice.dart. Inhalt und Rechteinhaberangabe stimmen mit der öffentlich angezeigten MIT-Lizenz überein; eine erneute externe Byte-für-Byte-Prüfung einer historisch bestimmten Repository-Revision wurde nicht vorgenommen. Exakte Revision/Abrufdatum der ursprünglich übernommenen Daten bleiben zu belegen.

Die bereits überarbeiteten Bildnachweise DE/EN (Einstellungen, lib/legal/image_credits_page.dart und ARB-Schlüssel imageCreditsCatalogContent, imageCreditsCatalogSource, imageCreditsMitTitle) nennen das Quellprojekt und die Lizenz, enthalten beide Quelllinks und zeigen den vollständigen ursprünglichen MIT-Hinweis in einem aufklappbaren Abschnitt. Die Datei assets/data/SPOOLMANDB_LICENSE.txt wird weiterhin ausdrücklich als Asset eingebunden. Der bestehende Test test/legal/image_credits_page_test.dart deckt DE/EN und die Gleichheit von gebündeltem und angezeigtem Lizenztext ab.

Dies ist keine pauschale Feststellung zu Rechten an allen Daten Dritter, allen Beiträgen oder zu eigenständigen Herstellerbildern/Logos, Marken, externen Datenbanken oder Nutzungsbedingungen von Hersteller-Websites. Die anwaltliche Bewertung der konkreten Herkunft, Rechte und Lizenzbedingungen bleibt erforderlich.

## 5. Auslieferungsumfang der App

Bisher ist in pubspec.yaml das gesamte flache Verzeichnis assets/data/ als Flutter-Asset angegeben. Der aktuelle Nutzer-Dateilistennachweis enthält 12 Dateien. Die Code-Suche des Betreibers in lib und test bestätigt: beide katalogbezogenen Lesewege nutzen assets/data/filament_catalog.csv; der bestehende Lizenztest nutzt assets/data/SPOOLMANDB_LICENSE.txt. Das lokale Werkzeug lib/tools/generate_hex.dart liest ebenfalls den aktiven CSV und schreibt filament_catalog_with_hex.csv als Arbeitsausgabe, nicht als in der App gelesene Eingabe. In der geprüften Dateiliste sind keine weiteren laufzeitbezogenen Katalog-Asset-Referenzen sichtbar. Verbleibende indirekte Referenzen und der endgültige Release-Bundle-Inhalt werden durch den neuen Manifesttest und die späteren Releaseprüfungen kontrolliert.

Vorbereitete vollständige pubspec.yaml ersetzt ausschließlich die Verzeichnisfreigabe durch:
- assets/data/filament_catalog.csv
- assets/data/SPOOLMANDB_LICENSE.txt

Die übrigen Asset-Bereiche, Version 1.2.1+13, SDK-Anforderung sowie sämtliche Abhängigkeiten und Versionen bleiben unverändert. Kein Eingriff in App-Services, CSV, Lizenztext, ARB, Bilder oder Arbeitsdateien. Der neue Test test/legal/catalog_assets_test.dart soll über Flutter AssetManifest den tatsächlichen Test-Bundle-Umfang unter assets/data/ abgleichen und den aktiven CSV-Header laden. Technischer API-Nachweis (21.12.2026):
- https://api.flutter.dev/flutter/services/AssetManifest/loadFromAssetBundle.html
- https://api.flutter.dev/flutter/services/AssetManifest/listAssets.html

Die folgenden 10 Dateien bleiben unverändert auf dem Datenträger als ältere Arbeits-, Export- oder Sicherungsstände erhalten, werden nach erfolgreicher Übernahme nicht mehr durch die Flutter-Asset-Verzeichnisfreigabe eingebunden: FilaLog_v1_2_37_Hersteller.xlsx, filament_catalog_backup.csv, filament_catalog_bereinigt.csv, filament_catalog.json, filament_catalog_Neu.csv, filament_catalog_v1_1_alt.csv, filament_catalog_v1_1_backup_20261104.csv, filament_catalog_v1_2_test.csv, filament_catalog_with_hex.csv, filaments.json. Zusammen mit den zwei aktiven Dateien etwa 3,2 MB im bestehenden Projektverzeichnis laut Nutzerterminal; die Änderung dient der klaren Auslieferungsabgrenzung, nicht der Freigabe von Speicherplatz auf /home. Keine Datei entfernen, umbenennen, verschieben oder unaufgefordert aus Git löschen. Quellarchive können diese Arbeitsdateien weiterhin enthalten.

## 6. Offene Punkte und Rechtsprüfung

Die rechtliche Freigabecheckliste (docs/LEGAL_RELEASE_CHECK.md) bleibt verbindlich. Für die Anwaltspaket-Vorbereitung insbesondere klären:
- Eigene Zusammenstellung und überwiegend direkt recherchierte Herstellerinformationen laut Betreiber: soweit vorhanden Belege der konkreten Quellen, Rechte/Erlaubnisse und etwaige Bedingungen; keine pauschale Behauptung, öffentlich sichtbare Daten seien frei verwertbar.
- SpoolmanDB: Umfang und konkrete Quelle/Revision der übernommenen Daten, Bedingungen und etwaige Rechte Dritter; vorhandenen Lizenzhinweis und Quelllink erhalten.
- Datenbankherstellerrechte, Vervielfältigung und Nutzung wesentlicher sowie ggf. systematisch entnommener Teile nach §§ 87a ff. UrhG; vorhandene Markennennungen und deren konkrete Darstellung nach §§ 14, 23 MarkenG. Quellen für die Fragen: https://www.gesetze-im-internet.de/urhg/__87b.html und https://www.gesetze-im-internet.de/markeng/__23.html (eingesehen 21.12.2026). Keine pauschale Eigentums-/Schutzrechts- oder Lizenzfreiheitsbehauptung aus der technischen Bestandsaufnahme ableiten.
- Bei relevanten Befunden zur bereits öffentlich zugänglichen Live-Version Handlungsbedarf zeitnah klären. Keine voreilige Veröffentlichung der Entwicklungsversion.
- Die 452 Dichten und vertiefte Datenrecherche bleiben v1.3; bislang bekannte relevante Rechte-/Lizenzfragen zur tatsächlich ausgelieferten v1.2 dürfen nicht dadurch verschoben oder übersehen werden.
- Anwaltspaket mit diesem Dokument, vorhandenen Quellen-/Bildnachweisen, Rechtstexten DE/EN, technischer Datenverarbeitungsbeschreibung und klaren offenen Fragen vorbereiten; keine kostenpflichtige Beauftragung oder Weitergabe ohne Betreiberentscheidung.

## 7. Prüfung und Übernahme

Der aktuelle Nutzerabgleich (Dateiliste, drei SHA256-Werte und Code-Referenzen) war erfolgreich. Die neue Asset-Konfiguration wurde im bereitgestellten Paket gegenüber der bestätigten Original-pubspec geprüft und ist für die manuelle Projektübernahme vorbereitet. Der bestehende Lizenztest und der neue Flutter-Manifesttest müssen im Firebase-Studio-Projekt ausgeführt werden. Im Arbeitsbereich des Assistenten ist keine Flutter-Toolchain vorhanden. Keine erfolgreiche Flutter-Ausführung oder produktive Bundle-/Hosting-Freigabe behauptet. Keine Zusatzabhängigkeit und kein neuer Build, keine produktive Daten-/Dateilöschung, kein Deployment, keine Git- oder SDK-Änderung. Nach erfolgreicher Übernahme Prüfstand bei der nächsten Dokumentationsfortschreibung aktualisieren.


## 8. Bestätigter Nachlauf und Roadmap 22.12.2026

Am 21.12. nach manueller Übernahme bestätigt: CSV und Lizenz SHA256 OK; Analyzer 0 Fehler/0 Warnungen/4 bekannte Infos; 4/4 Tests (1 neuer Assetmanifesttest, 3 Wiederholungen), Diff-Check OK; 1043 Prüfungen, Sicherungszähler 1/4. Die früher als ausstehend beschriebenen gezielten Prüfungen sind erledigt. Keine vorhandene Katalogdatei gelöscht. Historischer Stand nach Versionsschritten: 1057 (946 + 111), Zähler 3/4. Prüfung des tatsächlichen Release-Bundles und rechtliche Quellen-/Lizenzprüfung bleiben offen.

Nachbestellfunktion (11.5, früher xNn-Link) ausdrücklich erst v1.3: zentrale Zuordnung überprüfter Hersteller- und Materialproduktseiten, z. B. SUNLU PLA unabhängig von der Farbe, aus der Filament-Bearbeitungs-/Detailseite zur externen Bestellung. Keine 9089 separaten Farb-URLs erforderlich; Varianten nur bei Bedarf differenzieren. Keine frei erfundenen oder ungeprüften Links; Pflege/Quellennachweise, Umgang mit fehlenden oder geänderten URLs, optionale individuelle Produktlinks und Datenschutz-/Linkhinweise bei späterer Planung klären. Keine neue Umsetzung für v1.2. 452 fehlende Dichten bleiben ebenfalls v1.3. Bereits vorhandene Farbpunkte im Kostenrechner unverändert.

Aktueller bestätigter fachlicher Stand nach JSON-Backup-Prüfung 11.8.1: 1070 (959 automatisiert/technisch + 111 praktisch), Sicherungszähler nach bestätigter Gesamtsicherung 0/4. Katalog und Lizenzbestand wurden in diesem Schritt nicht geändert; die Nachbestelllinks und 452 Materialdichten bleiben v1.3. Die neu für v1.2.1 geplante responsive Navigation ändert daran nichts.

## 9. Sicherung und künftige Katalog-/Lizenzpflege

Die vom Betreiber am 22.12.2026 übermittelten Terminalausgaben bestätigen die Übernahme/Prüfung der Stand-Zeilen in DATA_PROCESSING.md, ROADMAP.md und TEST_STATUS.md und den Diff-Check für docs/. Anschließend wurde die Projektsicherung `FilaLog_FirebaseStudio_Schritt_11_8_1_1070Pruefungen_OK_2026-12-22.tar.gz` erfolgreich erzeugt: 81 MB, GZIP OK, TAR OK, SHA256 `b897d6ac4aebd32b2a46c83f63ce9690b301c94cc1e00fb4dd90fb7557483ec8`. Vorher 447 MB frei, danach 366 MB frei auf /home (98 % belegt). Sicherungszähler jetzt 0/4; Prüfstand unverändert 1070 (959 automatisiert/technisch + 111 praktisch). Die Ausgabe belegt die Archivintegritätsprüfungen, keinen Auszug der einzelnen Dateinamen oder eine Wiederherstellungsprobe. Diese Fortschreibung entsteht erst nach dem Archiv und ist daher nicht als darin enthalten bestätigt. Kein zusätzliches Archiv allein wegen der Dokumentationsfortschreibung erforderlich. Kein neuer Git-Commit/Push, keine Bereinigung, kein Deployment, kein SDK-Update und keine produktive Datenänderung durchgeführt. Nächster fachlicher Schritt: 11.8.2.

V1.3: bisherige 452 fehlende Dichten anhand des tatsächlichen Bestands verifizieren, Masterdatenbank, Barcode/GTIN-Zuordnung, Leer-/Restspulengewichte und Hersteller-/Materiallinks pflegen. Neue öffentliche Produktwebseite verwendet eigene FilaLog-Texte und eigene oder nachweislich zulässige Screenshots, Grafiken, Logos und Store-Materialien; keine fremden Beispieloberflächen kopieren. Quellen-/Lizenzprüfung vor Übernahme, vor und nach jedem Release sowie bei geänderten Anbieterbedingungen; Beleg, Umfang, Herkunft, Version, Lizenz-/Attributionsanforderungen und tatsächlich ausgelieferte Dateien dokumentieren. Optionale externe Barcode-/Drucker-APIs und Anbieter in V1.3/V2.0 erst nach eigener Prüfung von Nutzungsbedingungen, erlaubten Daten, Datenschutz und Kosten anbinden. Vor V1.2.1 Git-Sicherung und kontrollierte Speicherbereinigung als 12.0.1/12.0.2 geplant; Katalog-/Lizenz-/Arbeitsdateien nicht ungeprüft löschen oder committen. Bestehender Katalog unverändert, rechtliche Freigabe noch offen.
