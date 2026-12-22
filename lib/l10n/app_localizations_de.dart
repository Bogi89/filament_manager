// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get dashboard => 'Dashboard';

  @override
  String get filament => 'Filament';

  @override
  String get filaments => 'Filamente';

  @override
  String get cost => 'Kosten';

  @override
  String get history => 'Historie';

  @override
  String get statistics => 'Statistik';

  @override
  String get settings => 'Einstellungen';

  @override
  String get design => 'Design';

  @override
  String get language => 'Sprache';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get system => 'System';

  @override
  String get german => 'Deutsch';

  @override
  String get english => 'Englisch';

  @override
  String get critical => 'Kritisch';

  @override
  String criticalFilaments(int count) {
    return '$count Filament(e) kritisch';
  }

  @override
  String get filter => 'Filter';

  @override
  String get all => 'Alle';

  @override
  String get close => 'Schließen';

  @override
  String get searchFilament => 'Filament suchen...';

  @override
  String get manufacturer => 'Hersteller';

  @override
  String get material => 'Material';

  @override
  String get editFilament => 'Filament bearbeiten';

  @override
  String get variant => 'Variante';

  @override
  String get color => 'Farbe';

  @override
  String get diameter => 'Durchmesser';

  @override
  String get materialDensity => 'Materialdichte (g/cm³)';

  @override
  String get optional => 'Optional';

  @override
  String get price => 'Preis';

  @override
  String get colorBlack => 'Schwarz';

  @override
  String get colorWhite => 'Weiß';

  @override
  String get colorGray => 'Grau';

  @override
  String get colorRed => 'Rot';

  @override
  String get colorGreen => 'Grün';

  @override
  String get colorBlue => 'Blau';

  @override
  String get colorYellow => 'Gelb';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPurple => 'Lila';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorBrown => 'Braun';

  @override
  String get colorTurquoise => 'Türkis';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorSilver => 'Silber';

  @override
  String get colorBronze => 'Bronze';

  @override
  String get colorCopper => 'Kupfer';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorCream => 'Creme';

  @override
  String get colorCyan => 'Cyan';

  @override
  String get colorMagenta => 'Magenta';

  @override
  String get colorAnthracite => 'Anthrazit';

  @override
  String get colorGraphite => 'Graphit';

  @override
  String get colorKhaki => 'Khaki';

  @override
  String get colorOlive => 'Oliv';

  @override
  String get colorLime => 'Limette';

  @override
  String get colorTeal => 'Blaugrün';

  @override
  String get colorBurgundy => 'Burgunderrot';

  @override
  String get colorTerracotta => 'Terrakotta';

  @override
  String get colorPeach => 'Pfirsich';

  @override
  String get colorApricot => 'Aprikose';

  @override
  String get colorLavender => 'Lavendel';

  @override
  String get colorClear => 'Klar';

  @override
  String get colorTransparent => 'Transparent';

  @override
  String get colorNatural => 'Natur';

  @override
  String get colorDarkBlue => 'Dunkelblau';

  @override
  String get colorLightBlue => 'Hellblau';

  @override
  String get colorDarkGreen => 'Dunkelgrün';

  @override
  String get colorLightGreen => 'Hellgrün';

  @override
  String get colorDarkRed => 'Dunkelrot';

  @override
  String get colorLightRed => 'Hellrot';

  @override
  String get colorDarkGray => 'Dunkelgrau';

  @override
  String get colorLightGray => 'Hellgrau';

  @override
  String get colorDarkBrown => 'Dunkelbraun';

  @override
  String get colorLightBrown => 'Hellbraun';

  @override
  String get colorDarkOrange => 'Dunkelorange';

  @override
  String get colorLightOrange => 'Hellorange';

  @override
  String get remainingWeight => 'Restgewicht';

  @override
  String get editRemainingWeight => 'Restgewicht ändern';

  @override
  String get remainingWeightGrams => 'Restgewicht (g)';

  @override
  String get spools => 'Spulen';

  @override
  String get storageLocation => 'Lagerort';

  @override
  String get storagePosition => 'Position / Fach';

  @override
  String storagePlaceCount(int count) {
    return '$count Lagerplätze';
  }

  @override
  String get spool => 'Spule';

  @override
  String get editSpool => 'Spule bearbeiten';

  @override
  String get weight => 'Gewicht';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get deleteLastSpool => 'Letzte Spule löschen';

  @override
  String get deleteSpool => 'Spule löschen';

  @override
  String get delete => 'Löschen';

  @override
  String get deletePrintJob => 'Druckauftrag löschen';

  @override
  String get deletePrintJobConfirm => 'Möchtest du diesen Druckauftrag wirklich löschen?';

  @override
  String get insufficientFilamentStock => 'Nicht genügend Filamentbestand für diese Änderung.';

  @override
  String get newSpool => 'Neue Spule';

  @override
  String get addSpool => 'Spule hinzufügen';

  @override
  String get selectMaterial => 'Material auswählen';

  @override
  String get nozzle => 'Nozzle';

  @override
  String get bed => 'Bed';

  @override
  String spoolNumber(int number) {
    return 'Spule $number';
  }

  @override
  String remainingWeightOfTotal(int remainingWeight, int totalWeight) {
    return '$remainingWeight g von $totalWeight g';
  }

  @override
  String get deleteAndRemoveFilament => 'Löschen & Filament entfernen';

  @override
  String get deleteFilamentTitle => 'Filament löschen?';

  @override
  String get deleteFilamentConfirmation => 'Möchtest du dieses Filament wirklich löschen?';

  @override
  String get deleteLastSpoolWarning => 'Dieses Filament enthält danach keine Spulen mehr.\n\nFilament komplett löschen?';

  @override
  String deleteSpoolConfirmation(int number) {
    return 'Spule $number wirklich löschen?';
  }

  @override
  String get sort => 'Sortieren';

  @override
  String get sortByMaterial => 'Nach Material';

  @override
  String get sortByRemainingWeight => 'Nach Restgewicht';

  @override
  String get sortByName => 'Nach Name';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get warningFilament => 'Filament-Überwachung';

  @override
  String warningBelow(String percent) {
    return 'Warnung unter $percent %';
  }

  @override
  String get backup => 'Backup';

  @override
  String get backupExport => 'Backup exportieren';

  @override
  String get backupImport => 'Backup importieren';

  @override
  String get backupSaveDialog => 'Backup speichern';

  @override
  String get backupCreated => 'Backup gespeichert.';

  @override
  String get backupLoaded => 'Backup erfolgreich wiederhergestellt.';

  @override
  String get backupLoadError => 'Die Sicherungsdatei konnte nicht gelesen werden.';

  @override
  String get backupDescription => 'Sichert Filamente, Spulen und Druckaufträge als JSON-Datei. Beim Import wird der aktuelle Bestand vollständig ersetzt. Kontodaten und App-Einstellungen sind nicht enthalten.';

  @override
  String get backupBrowserDownload => 'Der Download wurde an den Browser übergeben. Prüfe, ob die Sicherungsdatei gespeichert wurde.';

  @override
  String get backupExportError => 'Das Backup konnte nicht exportiert werden. Prüfe den Bestand und den verfügbaren Speicherplatz.';

  @override
  String get backupUnavailable => 'Backup momentan nicht verfügbar. Warte, bis der Bestand und die Anmeldung wieder bereit sind. Bei einem Synchronisierungsfehler lade den Bestand erneut.';

  @override
  String get backupWorking => 'Backup wird verarbeitet …';

  @override
  String get backupReplaceTitle => 'Bestand vollständig ersetzen?';

  @override
  String get backupReplaceWarning => 'Dieser Import ersetzt alle aktuellen Filamente, Spulen und Druckaufträge. Die Bestände werden nicht zusammengeführt. Auch eine leere Sicherung ersetzt den vorhandenen Bestand.';

  @override
  String backupCurrentCounts(int filamentCount, int jobCount) {
    return 'Aktuell: $filamentCount Filamente, $jobCount Druckaufträge.';
  }

  @override
  String backupIncomingCounts(int filamentCount, int jobCount) {
    return 'Sicherung: $filamentCount Filamente, $jobCount Druckaufträge.';
  }

  @override
  String get backupExportBeforeReplace => 'Erstelle vor dem Ersetzen ein aktuelles Backup. Der Import kann nicht einfach rückgängig gemacht werden.';

  @override
  String get backupReplaceAction => 'Bestand ersetzen';

  @override
  String get backupFileSizeError => 'Die Sicherungsdatei ist zu groß. Es sind höchstens 10 MiB pro Datei erlaubt.';

  @override
  String get backupInvalidFile => 'Ungültige oder beschädigte Sicherungsdatei. Dein Bestand wurde nicht geändert.';

  @override
  String get backupCloudSizeError => 'Die Sicherung ist für den Cloud-Bestand zu groß. Der Import wurde vor dem Speichern abgebrochen.';

  @override
  String get backupRestoreNotConfirmed => 'Die Wiederherstellung konnte nicht bestätigt werden. Prüfe deine Anmeldung und den Bestand. Bei einem Cloud-Fehler kann noch eine Synchronisierung ausstehen. Importiere die Datei nicht erneut, bevor der Bestand geprüft wurde.';

  @override
  String get support => 'Support';

  @override
  String get errorReportSubject => 'Fehlerbericht FilaLog';

  @override
  String get sendFeedback => 'Feedback senden';

  @override
  String get reportError => 'Fehler melden';

  @override
  String get rateApp => 'App bewerten';

  @override
  String get contact => 'Kontakt';

  @override
  String get contactSubject => 'Support FilaLog';

  @override
  String get help => 'Hilfe';

  @override
  String get firstSteps => 'Erste Schritte';

  @override
  String get addFilament => 'Filament hinzufügen';

  @override
  String get createPrintJob => 'Druckauftrag erstellen';

  @override
  String get understandStatistics => 'Statistiken verstehen';

  @override
  String get backupAndRestore => 'Backup & Wiederherstellung';

  @override
  String get helpFirstStepsTitle => 'Erste Schritte';

  @override
  String get helpFirstStepsIntroduction => 'Willkommen bei FilaLog. Diese Anleitung hilft dir beim Einstieg und erklärt die wichtigsten Funktionen der App.';

  @override
  String get helpFirstStepsFilamentTitle => '1. Filament hinzufügen';

  @override
  String get helpFirstStepsFilamentContent => 'Lege zunächst dein erstes Filament an. Alle weiteren Funktionen bauen auf deinen Filamentbestand auf.';

  @override
  String get helpFirstStepsPrintTitle => '2. Druckauftrag erstellen';

  @override
  String get helpFirstStepsPrintContent => 'Erstelle anschließend einen Druckauftrag. Der Filamentverbrauch wird automatisch berechnet und vom Bestand abgezogen.';

  @override
  String get helpFirstStepsStatisticsTitle => '3. Statistiken nutzen';

  @override
  String get helpFirstStepsStatisticsContent => 'Im Statistikbereich erhältst du einen Überblick über deinen Verbrauch, deine Kosten und deine Druckhistorie.';

  @override
  String get helpFirstStepsBackupTitle => '4. Backup erstellen';

  @override
  String get helpFirstStepsBackupContent => 'Erstelle regelmäßig ein Backup deiner Daten, damit dein Filamentbestand und deine Druckhistorie jederzeit gesichert sind.';

  @override
  String get helpFirstStepsTip => 'Tipp: Beginne mit wenigen Filamenten. So lernst du die App schnell kennen und behältst jederzeit den Überblick.';

  @override
  String get helpAddFilamentTitle => 'Filament hinzufügen';

  @override
  String get helpAddFilamentIntroduction => 'Auf dieser Seite erfährst du, wie du ein neues Filament korrekt anlegst und welche Informationen dafür benötigt werden.';

  @override
  String get helpAddFilamentNewTitle => 'Neues Filament anlegen';

  @override
  String get helpAddFilamentNewContent => 'Öffne den Filamentbereich und tippe auf die Schaltfläche zum Hinzufügen eines neuen Filaments.';

  @override
  String get helpAddFilamentSelectTitle => 'Filament auswählen';

  @override
  String get helpAddFilamentSelectContent => 'Wähle Hersteller, Material, Variante und Farbe aus. Viele Werte werden automatisch aus dem Filamentkatalog übernommen.';

  @override
  String get helpAddFilamentSettingsTitle => 'Druckeinstellungen';

  @override
  String get helpAddFilamentSettingsContent => 'Kontrolliere Durchmesser sowie Düsen- und Betttemperatur. Diese Werte werden abhängig vom Material automatisch vorgeschlagen.';

  @override
  String get helpAddFilamentStockTitle => 'Bestand und Kosten';

  @override
  String get helpAddFilamentStockContent => 'Lege das Spulengewicht, den aktuellen Bestand und den Kaufpreis fest. Diese Angaben werden später für Kostenberechnung und Lagerverwaltung verwendet.';

  @override
  String get helpAddFilamentTip => 'Tipp: Nutze möglichst den integrierten Filamentkatalog. Dadurch werden viele Eingaben automatisch ausgefüllt und Eingabefehler vermieden.';

  @override
  String get helpPrintJobTitle => 'Druckauftrag erstellen';

  @override
  String get helpPrintJobIntroduction => 'Mit einem Druckauftrag dokumentierst du deine Drucke und der Filamentverbrauch wird automatisch berechnet.';

  @override
  String get helpPrintJobNewTitle => 'Neuen Druckauftrag erstellen';

  @override
  String get helpPrintJobNewContent => 'Öffne den Bereich \"Historie\" und lege einen neuen Druckauftrag an.';

  @override
  String get helpPrintJobFilamentTitle => 'Filament auswählen';

  @override
  String get helpPrintJobFilamentContent => 'Wähle das verwendete Filament aus deinem Bestand aus. Nur vorhandene Filamente können verwendet werden.';

  @override
  String get helpPrintJobUsageTitle => 'Verbrauch eingeben';

  @override
  String get helpPrintJobUsageContent => 'Gib an, wie viele Gramm Filament verbraucht wurden. Der Bestand wird anschließend automatisch aktualisiert.';

  @override
  String get helpPrintJobInfoTitle => 'Druckinformationen';

  @override
  String get helpPrintJobInfoContent => 'Optional kannst du Druckdauer, Drucker, Notizen oder weitere Informationen speichern, um später den Überblick zu behalten.';

  @override
  String get helpPrintJobTip => 'Tipp: Trage deine Druckaufträge möglichst direkt nach dem Druck ein. So bleiben Bestand und Statistiken immer aktuell.';

  @override
  String get helpStatisticsTitle => 'Statistiken verstehen';

  @override
  String get helpStatisticsIntroduction => 'Die Statistik zeigt dir eine Übersicht über deinen Filamentverbrauch, deine Druckaufträge und die entstandenen Kosten.';

  @override
  String get helpStatisticsUsageTitle => 'Verbrauch';

  @override
  String get helpStatisticsUsageContent => 'Hier siehst du, wie viel Filament insgesamt verbraucht wurde und welche Materialien am häufigsten verwendet werden.';

  @override
  String get helpStatisticsCostsTitle => 'Kosten';

  @override
  String get helpStatisticsCostsContent => 'Die Kostenübersicht berechnet deine Materialkosten anhand des hinterlegten Filamentpreises und des tatsächlichen Verbrauchs.';

  @override
  String get helpStatisticsHistoryTitle => 'Druckhistorie';

  @override
  String get helpStatisticsHistoryContent => 'Alle abgeschlossenen Druckaufträge fließen automatisch in deine Statistiken ein.';

  @override
  String get helpStatisticsAnalysisTitle => 'Auswertungen';

  @override
  String get helpStatisticsAnalysisContent => 'Nutze die Diagramme und Übersichten, um Verbrauch, Kosten und Materialeinsatz langfristig auszuwerten.';

  @override
  String get helpStatisticsTip => 'Tipp: Je vollständiger deine Druckaufträge gepflegt sind, desto genauer werden die Statistiken.';

  @override
  String get helpBackupTitle => 'Backup & Wiederherstellung';

  @override
  String get helpBackupIntroduction => 'Mit einem Backup kannst du deine Filamente, Spulen und Druckaufträge sichern. Kontodaten und App-Einstellungen sind nicht enthalten.';

  @override
  String get helpBackupCreateTitle => 'Backup erstellen';

  @override
  String get helpBackupCreateContent => 'Exportiere regelmäßig eine JSON-Datei. Im Browser prüfe nach dem Export, ob die Datei tatsächlich heruntergeladen wurde.';

  @override
  String get helpBackupRestoreTitle => 'Backup wiederherstellen';

  @override
  String get helpBackupRestoreContent => 'Wähle eine Sicherungsdatei aus. FilaLog prüft die Datei und zeigt die Anzahl der vorhandenen und zu importierenden Filamente und Druckaufträge. Erst nach deiner Bestätigung wird der aktuelle Bestand ersetzt – auch durch eine leere Sicherung. Erstelle vorher ein aktuelles Backup.';

  @override
  String get helpBackupFileTitle => 'Sicherungsdatei';

  @override
  String get helpBackupFileContent => 'Bewahre deine Sicherungsdatei an einem geschützten Ort auf. Sie kann persönliche Lagerorte, Projektnamen oder Kosten enthalten. Teile sie nur bewusst mit anderen.';

  @override
  String get helpBackupRegularTitle => 'Regelmäßig sichern';

  @override
  String get helpBackupRegularContent => 'Erstelle besonders vor größeren Änderungen oder App-Updates ein aktuelles Backup.';

  @override
  String get helpBackupTip => 'Tipp: Bewahre mehrere aktuelle Sicherungen getrennt auf. Eine beschädigte Datei kann nicht wiederhergestellt werden. Für Cloud-Konten gilt zusätzlich eine Größenbegrenzung.';

  @override
  String get whatsNew => 'Was ist neu';

  @override
  String get version12 => 'Version 1.2';

  @override
  String get version12Description => 'Neue Funktionen und Verbesserungen';

  @override
  String get whatsNewVersion120 => 'Version 1.2.0';

  @override
  String get whatsNewVersion120Content => '• Materialdichte wird automatisch aus dem Filamentkatalog übernommen und kann manuell angepasst werden\n• Erweiterter Druckkostenrechner mit zusätzlichen Kostenpositionen\n• Mehrere Spulen mit individuellen Gewichten und Preisen direkt beim Hinzufügen eines Filaments anlegen\n• Gezielte Spulenauswahl bei Druckaufträgen mit mehreren Spulen\n• Filament- und Spulenanzahl werden getrennt angezeigt\n• Verbesserte Farbdarstellung im Druckkostenrechner\n• Technische Optimierungen und Verbesserungen der Android-Kompatibilität';

  @override
  String get version11 => 'Version 1.1';

  @override
  String get version11Description => 'Neue Funktionen und Verbesserungen';

  @override
  String get whatsNewVersion111 => 'Version 1.1.1';

  @override
  String get whatsNewVersion111Content => '• Lagerorte werden in der Filamentübersicht jetzt vollständig angezeigt\n• Verbesserte Darstellung der Lagerorte bei einzelnen Spulen\n• Kleinere Verbesserungen an der Filamentverwaltung';

  @override
  String get whatsNewVersion110 => 'Version 1.1.0';

  @override
  String get whatsNewVersion110Content => '• Neue Filamentmaterialien und passende Spulenbilder\n• Verbesserte automatische Temperaturempfehlungen\n• Lagerorte für Filamente hinzufügen und bearbeiten\n• Verbesserte Filamentverwaltung und Farbdarstellung\n• Aktualisierter Filamentkatalog mit korrigierten Farbcodes\n• Fehlerbehebungen und Stabilitätsverbesserungen';

  @override
  String get version10 => 'Version 1.0';

  @override
  String get firstOfficialRelease => 'Erstes offizielles Release';

  @override
  String get versionHistory => 'Versionsverlauf';

  @override
  String get whatsNewIntroduction => 'Hier findest du die Neuerungen und Verbesserungen jeder Version von FilaLog.';

  @override
  String get whatsNewVersion100 => 'Version 1.0.0';

  @override
  String get whatsNewVersion100Content => '• Erste offizielle Veröffentlichung\n• Filamentverwaltung\n• Druckhistorie\n• Kostenberechnung\n• Statistiken\n• Backup & Wiederherstellung\n• Benutzerkonto\n• Gastmodus\n• Hilfebereich\n• Rechtliche Informationen';

  @override
  String get whatsNewTip => 'Neue Funktionen werden nach jedem Update hier ergänzt. So behältst du jederzeit den Überblick über alle Änderungen.';

  @override
  String get legal => 'Rechtliches';

  @override
  String get legalLastUpdated => 'Letzte Aktualisierung';

  @override
  String get legalLastUpdatedValue => 'August 2026';

  @override
  String get legalAllRightsReserved => 'Alle Rechte vorbehalten.';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get privacyPolicyUpdated => '18.12.2026';

  @override
  String get privacyPolicyResponsible => 'Verantwortlicher und Geltungsbereich';

  @override
  String get privacyPolicyResponsibleLabel => 'Verantwortlich für FilaLog';

  @override
  String get privacyPolicyResponsibleName => 'Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Deutschland.';

  @override
  String get privacyPolicyContact => 'Kontakt';

  @override
  String get privacyPolicyContactMissing => 'support@filalog.de. Diese Erklärung betrifft FilaLog im Web (filalog.de) und als Android-App einschließlich Gastmodus, Benutzerkonto, Premium und der öffentlichen Informationsseiten.';

  @override
  String get privacyPolicyTechnicalTitle => 'Technischer Betrieb und Sicherheit';

  @override
  String get privacyPolicyHostingTitle => 'Hosting und Zugriffe';

  @override
  String get privacyPolicyHostingContent => 'Beim Aufruf der Website und bei Netzwerkzugriffen der App werden insbesondere IP-Adresse, Zeitpunkt, angeforderte Ressourcen, Browser- bzw. Geräteinformationen und technische Antwort- oder Fehlerdaten durch die beteiligten Dienste verarbeitet. Firebase Hosting, Authentication, Cloud Firestore und Cloud Functions stellen die Website, Anmeldung, Synchronisierung und Backend-Funktionen bereit. Zwecke sind die Bereitstellung, Fehlerbehebung, Stabilität und Abwehr von Missbrauch. Rechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO, soweit für die angeforderte Leistung erforderlich, im Übrigen lit. f für das berechtigte Interesse an einem sicheren und zuverlässigen Betrieb.';

  @override
  String get privacyPolicyAppCheckTitle => 'App Check und Sicherheitsprüfungen';

  @override
  String get privacyPolicyAppCheckContent => 'Firebase App Check dient dem Schutz der Backend-Dienste vor unberechtigten Zugriffen. Je nach Plattform und aktiver Konfiguration kommen reCAPTCHA im Web und Google Play Integrity unter Android zum Einsatz. Dabei werden technische App- und Geräteinformationen, Integritätsnachweise, IP-Adressen und Prüftoken verarbeitet. Dies dient der Sicherheit und Missbrauchsabwehr (Art. 6 Abs. 1 lit. f DSGVO). Soweit ein Zugriff auf das Endgerät erfolgt, gilt die Ausnahme des § 25 Abs. 2 TDDDG nur, wenn er für den ausdrücklich gewünschten Dienst unbedingt erforderlich ist.';

  @override
  String get privacyPolicyExternalResourcesTitle => 'Externe technische Ressourcen';

  @override
  String get privacyPolicyExternalResourcesContent => 'Die Web-App lädt technische Bibliotheken der Google-/Firebase-Dienste sowie das Zahlungs-SDK von Paddle. Das Paddle-SDK kann bereits beim Aufruf der App geladen werden, nicht erst beim Kauf. Verbindungsdaten werden dabei an die jeweiligen Anbieter übertragen; deren Software kann auch auf Browser-Speicher zugreifen. Eine bloße Öffnung der Seite ist keine Einwilligung in optionale Analyse oder andere nicht erforderliche Endgerätezugriffe. Soweit solche Verarbeitungen einer Einwilligung bedürfen, dürfen sie erst nach wirksamer Einwilligung erfolgen (Art. 6 Abs. 1 lit. a DSGVO und § 25 Abs. 1 TDDDG).';

  @override
  String get privacyPolicyStoredDataTitle => 'Lokale Daten, Gastmodus und Einstellungen';

  @override
  String get privacyPolicyLocalDataTitle => 'Bestand und Druckaufträge';

  @override
  String get privacyPolicyLocalDataContent => 'FilaLog speichert deine eingegebenen Filament- und Spulendaten, z. B. Material, Hersteller, Farbe, Dichte, Gewichte, Preise, Lagerpositionen und Drucktemperaturen, sowie Druckaufträge, Projektnamen, Verbrauchs-, Kalkulations- und Kostendaten lokal in der App bzw. im Browser. Freitext kann personenbezogene Daten enthalten. Gib nur die benötigten Informationen ein. Bei Nutzung eines Benutzerkontos werden Bestandsdaten zusätzlich wie unten beschrieben synchronisiert. Die Verarbeitung dient den gewünschten Verwaltungs- und Berechnungsfunktionen (Art. 6 Abs. 1 lit. b DSGVO).';

  @override
  String get privacyPolicyGuestModeTitle => 'Gastmodus und Testphase';

  @override
  String get privacyPolicyGuestModeContent => 'Der Gastmodus ist ohne Registrierung nutzbar; Gastbestände werden lokal verwaltet. Auch dabei können technische Netzwerkdaten verarbeitet werden. Beginn und bisherige Nutzung der kostenlosen Testphase werden lokal gespeichert, um die Zugangsberechtigung festzustellen. Bei Registrierung kann der bisherige Testbeginn in das Konto übernommen werden. Die Testinformation kann über das Ende der Testphase hinaus gespeichert bleiben, um die bereits genutzte Testphase zu berücksichtigen. Zwecke sind die Bereitstellung der Testphase und Vermeidung von Mehrfachnutzung (Art. 6 Abs. 1 lit. b bzw. lit. f DSGVO).';

  @override
  String get privacyPolicyDeviceStorageTitle => 'Endgerätespeicher und Sicherungen';

  @override
  String get privacyPolicyDeviceStorageContent => 'Die App verwendet lokale Speicher für Bestandsdaten, Einstellungen (z. B. Sprache und Design), Sitzungen, Testinformationen und lokale Sicherungen bei der Synchronisierung. Auf den Informationsseiten kann die gewählte Sprache im Browser gespeichert werden. Für die ausdrücklich gewünschten Funktionen unbedingt erforderliche Zugriffe auf Endgerätespeicher erfolgen nach § 25 Abs. 2 TDDDG; eine ggf. erforderliche Einwilligung in andere Zugriffe richtet sich nach § 25 Abs. 1 TDDDG. Die weitere personenbezogene Verarbeitung erfolgt für die gewünschte Leistung nach Art. 6 Abs. 1 lit. b DSGVO bzw. für notwendige Sicherheitszwecke nach lit. f. Exportierte Sicherungsdateien verwaltest du selbst. Lokale Daten bleiben grundsätzlich bis zur vorgesehenen Bereinigung, Änderung oder Löschung über App, Browser oder Gerät gespeichert.';

  @override
  String get privacyPolicyAccountTitle => 'Benutzerkonto und Synchronisierung';

  @override
  String get privacyPolicyUserAccountTitle => 'Registrierung und Anmeldung';

  @override
  String get privacyPolicyUserAccountContent => 'Firebase Authentication verarbeitet die Kontokennung (UID), E-Mail-Adresse, Anmeldemethode, Verifizierungsstatus, Erstellungs- und Anmeldeinformationen sowie Sitzungstoken. Bei E-Mail-Anmeldung wird dein Passwort zur Authentifizierung an Firebase Authentication übermittelt. FilaLog führt keine eigene Passwortdatenbank. Die Daten sind für das Konto, die E-Mail-Verifizierung, sichere Anmeldung, Wiederanmeldung und Zugangsprüfung erforderlich (Art. 6 Abs. 1 lit. b DSGVO; Sicherheitsverarbeitung lit. f).';

  @override
  String get privacyPolicyGoogleSignInTitle => 'Optionale Google-Anmeldung';

  @override
  String get privacyPolicyGoogleSignInContent => 'Wenn du Google zur Anmeldung oder Registrierung auswählst, wird die Authentifizierung über Google und Firebase abgewickelt. Je nach gewährten Berechtigungen werden Google-Kontokennung, E-Mail-Adresse, bereitgestellte Basisprofilinformationen und Anmeldetoken verarbeitet. Dein Google-Passwort erhält FilaLog nicht. Die Daten dienen der von dir gewählten Anmeldung und Kontoverknüpfung (Art. 6 Abs. 1 lit. b DSGVO). Die eigene Verarbeitung durch Google richtet sich nach dessen Datenschutzerklärung. Du kannst stattdessen die E-Mail-Anmeldung verwenden.';

  @override
  String get privacyPolicySyncTitle => 'Cloud-Synchronisierung';

  @override
  String get privacyPolicySyncContent => 'Bei einem registrierten Konto werden Filament-, Spulen- und Druckauftragsdaten deiner UID zugeordnet und in Cloud Firestore gespeichert, damit sie auf unterstützten Geräten verfügbar sind. Vorhandene Gastdaten können bei der Kontoerstellung übernommen werden. Lokale kontobezogene Sicherungen und ausstehende Änderungen helfen bei vorübergehenden Verbindungsproblemen und Wiederanmeldung. Die Daten dienen der Vertragsdurchführung (Art. 6 Abs. 1 lit. b DSGVO). Ohne die erforderlichen Konto- und Bestandsinformationen sind Kontofunktionen bzw. Synchronisierung nicht möglich; die lokale Gastnutzung bleibt im Rahmen der verfügbaren Nutzungsberechtigung möglich.';

  @override
  String get privacyPolicyPremiumTitle => 'Premium, Zahlungen und Vertragsverwaltung';

  @override
  String get privacyPolicyPaddleTitle => 'Web-Abonnements über Paddle';

  @override
  String get privacyPolicyPaddleContent => 'Web-Käufe erfolgen über Paddle als Wiederverkäufer (Merchant of Record). Paddle verarbeitet insbesondere Kauf-, Zahlungs-, Rechnungs-, Kontakt- und Transaktionsdaten für den eigenen Kaufvertrag. FilaLog erhält bzw. verarbeitet zur Zuordnung und Prüfung Checkout-Referenzen, UID-bezogene Zuordnungen, Kauf- und Abo-Kennungen, Tarif, Betrag, Währung, Status, Laufzeitdaten und Erstattungsinformationen. Eine Checkout-Referenz ist zeitlich begrenzt gültig; ihr Ablauf ist nicht gleichbedeutend mit ihrer sofortigen Löschung. Maßgeblich für Paddle als Verkäufer sind die Angaben im Checkout und seine Datenschutzinformationen.';

  @override
  String get privacyPolicyGooglePlayTitle => 'Android-Abonnements über Google Play';

  @override
  String get privacyPolicyGooglePlayContent => 'Bei Android-Käufen verarbeitet Google Play die Kauf- und Zahlungsdaten nach den jeweils geltenden Store-Bedingungen. Für die Zuordnung zum FilaLog-Konto werden insbesondere eine abgeleitete Kontokennung, Kauftoken zur serverseitigen Prüfung, Kauf- und Abo-Informationen, Tarif und Laufzeit verarbeitet. Serverdaten verwenden auch Hashwerte von Kauftoken. Statusmeldungen von Google ermöglichen die Prüfung von Verlängerungen, Kündigungen und Änderungen der Nutzungsberechtigung. Der konkrete Verkäufer ergibt sich aus dem Kaufvorgang. Hashwerte und Kaufkennungen sind nicht automatisch anonym.';

  @override
  String get privacyPolicyPaymentPurposeTitle => 'Freischaltung und Kaufnachweise';

  @override
  String get privacyPolicyPaymentPurposeContent => 'FilaLog verwendet diese Daten zur Freischaltung, Wiederherstellung und Prüfung von Premium, zur Bearbeitung kaufbezogener Anliegen und zur Erkennung von Fehlzuordnungen oder Missbrauch. Rechtsgrundlagen sind Art. 6 Abs. 1 lit. b DSGVO für die Vertragsleistung, lit. f für sichere und nachvollziehbare Kaufzuordnungen sowie lit. c, soweit gesetzliche Aufbewahrungspflichten bestehen. Kaufstatistiken können auch Beträge, Status, Erstattungen und Anbieterkennungen enthalten. Zahlungsdaten gibst du beim jeweiligen Anbieter ein, nicht in einem eigenen Zahlungsformular von FilaLog. Neue Käufe werden über Paddle bzw. Google Play angeboten; PayPal ist kein aktueller Kaufweg.';

  @override
  String get privacyPolicyMonitoringTitle => 'Betriebsdaten und Nutzungsstatistik';

  @override
  String get privacyPolicyHistoricalStatsTitle => 'Bisherige Betriebs- und Statistikdaten';

  @override
  String get privacyPolicyHistoricalStatsContent => 'Für Betrieb, Fehleranalyse und Weiterentwicklung können vorhandene Konto-, Bestands- und Kaufdaten zu zusammengefassten Zahlen ausgewertet werden (Art. 6 Abs. 1 lit. f DSGVO, soweit diese Verarbeitung erforderlich ist und deine Interessen nicht überwiegen). Frühere App-Versionen erfassten auch Gastkennungen, App-Starts und Nutzungszustände. Ältere serverseitige Datensätze können weiterhin vorhanden sein; sie sind nicht allein wegen einer technischen Kennung anonym. Die neue App-Version verwendet die früheren Gast-Tracking-Aufrufe nicht mehr zur Speicherung neuer Statistikdaten. Dies bedeutet keine automatische Löschung historischer Daten.';

  @override
  String get privacyPolicyMonitoringV2Title => 'Vorbereitetes, noch deaktiviertes Monitoring';

  @override
  String get privacyPolicyMonitoringV2Content => 'Das neue Monitoring V2 ist in dieser Version vorbereitet, aber deaktiviert. Bei einer späteren Freigabe soll es Ereignisse wie App-Starts, Seitenaufrufe und Funktionsaktionen mit Ereigniskennung, Plattform und ggf. Seitenname zu Tageszählern zusammenfassen. Es ist nicht für individuelle Nutzungsprofile oder dauerhafte Gastkennungen vorgesehen. Bei angemeldeten Anfragen kann serverseitig die UID für Zugangs- und Löschprüfungen verwendet werden. Die geplanten Tageszähler enthalten keine UID; zur Erkennung doppelter Ereignisse ist ein Hash mit 48 Stunden Ablaufzeit vorgesehen. Das ist keine Garantie einer tatsächlichen Löschung nach genau 48 Stunden. Vor einer Aktivierung werden die tatsächlichen Verarbeitungen und Rechtsgrundlagen konkretisiert und erforderliche Einwilligungen eingeholt. Technische Betriebsprotokolle sind davon unabhängig.';

  @override
  String get privacyPolicyQuestionsTitle => 'Support, Kündigung und Widerruf';

  @override
  String get privacyPolicyQuestionsContactTitle => 'Kontakt per E-Mail oder Brief';

  @override
  String get privacyPolicyQuestionsContactContent => 'Wenn du FilaLog kontaktierst, verarbeiten wir deine E-Mail-Adresse bzw. Kontaktdaten, Nachricht, freiwillig übermittelte Angaben und ggf. Vorgangs- oder Kaufkennungen. Das bestehende Postfach support@filalog.de wird über STRATO betrieben. Zwecke sind die Bearbeitung deiner Anfrage sowie ggf. Vertragsverwaltung, die Wahrung gesetzlicher Rechte und der Nachweis der Kommunikation. Rechtsgrundlagen sind Art. 6 Abs. 1 lit. b DSGVO für vertragsbezogene Anfragen, lit. c bei rechtlichen Pflichten und lit. f für sonstige berechtigte Support- und Nachweisinteressen. Bitte sende keine Passwörter oder vollständigen Zahlungsdaten. Bei Nutzung der Kündigungs- oder Widerrufswege der Verkäufer gelten deren Datenschutzinformationen.';

  @override
  String get privacyPolicyDirectWithdrawalTitle => 'Vorbereitetes direktes Widerrufsformular';

  @override
  String get privacyPolicyDirectWithdrawalContent => 'Das zusätzliche elektronische FilaLog-Widerrufsformular ist noch nicht freigegeben. Bei späterer Freigabe sind Name, Vertrag oder Vertragsteil, Bestätigungs-E-Mail, Sprache, Vorgangsnummer, Erklärung und serverseitiger Eingangszeitpunkt für die Bearbeitung und den Nachweis vorgesehen. Die Erklärung und getrennte Versandzustände sollen in Firestore gespeichert und eine Bestätigung sowie eine interne Benachrichtigung über das bestehende STRATO-Postfach versendet werden. Zur Vermeidung von Mehrfachübermittlungen und Missbrauch sind ein Erklärungs-Fingerprint, ein pseudonymer Empfängerschlüssel und Empfänger-/Gesamtzähler vorgesehen, keine Speicherung der Roh-IP in diesen Zählern. Infrastrukturprotokolle können unabhängig davon IP-Adressen enthalten. Vor Aktivierung werden insbesondere die konkreten Rechtsgrundlagen, Empfänger und Aufbewahrung festgelegt; vorgesehen sind gesetzliche Pflichten und Vertragsabwicklung sowie notwendiger Missbrauchs- und Nachweisschutz (Art. 6 Abs. 1 lit. c, b bzw. f DSGVO). Bis dahin verwenden Verbraucher die verfügbaren Anbieterwege oder für direkte FilaLog-Verträge E-Mail bzw. Brief.';

  @override
  String get privacyPolicyRecipientsTitle => 'Empfänger und internationale Datenverarbeitung';

  @override
  String get privacyPolicyNoSharingTitle => 'Dienstleister und weitere Empfänger';

  @override
  String get privacyPolicyNoSharingContent => 'Firebase-/Google-Cloud-Dienste (Google) werden zur technischen Bereitstellung eingesetzt, STRATO GmbH für das E-Mail-Postfach. Soweit sie Daten in unserem Auftrag verarbeiten, gelten die einschlägigen Auftragsverarbeitungsanforderungen nach Art. 28 DSGVO. Google kann für eigene Dienstedaten und die Google-Anmeldung auch selbst verantwortlich sein. Paddle und Google Play verarbeiten Kauf- und Zahlungsdaten insbesondere für ihre eigenen Abwicklungs- und Vertragspflichten. Die konkrete Anbieter- und Verkäufergesellschaft ergibt sich aus den jeweiligen Vertragsinformationen. Weitere Empfänger kommen insbesondere bei gesetzlichen Auskunftspflichten oder notwendiger Geltendmachung und Abwehr von Rechtsansprüchen in Betracht.';

  @override
  String get privacyPolicyRegionsTitle => 'Speicherorte und Übermittlungen';

  @override
  String get privacyPolicyRegionsContent => 'Die FilaLog-Firestore-Datenbank liegt in der europäischen Multi-Region eur3; die Backend-Functions sind für die Region europe-west1 eingerichtet. Das bedeutet nicht, dass alle Daten ausschließlich in der EU verarbeitet werden. Nach Angaben von Firebase wird Authentication in den USA betrieben. Andere Infrastruktur-, Hosting-, Support- und Zahlungsdienste können ebenfalls Daten außerhalb des EWR verarbeiten. Bei Übermittlungen, für die Kapitel V DSGVO gilt, sind die jeweils anwendbaren Angemessenheitsbeschlüsse (etwa das EU-US Data Privacy Framework für entsprechend zertifizierte Empfänger) oder geeignete Garantien wie EU-Standardvertragsklauseln maßgeblich. Informationen zu den konkret einschlägigen Garantien und ggf. eine Kopie kannst du über support@filalog.de anfragen.';

  @override
  String get privacyPolicyProviderPrivacyTitle => 'Datenschutzinformationen der Anbieter';

  @override
  String get privacyPolicyProviderPrivacyContent => 'Weitere Informationen: Firebase – https://firebase.google.com/support/privacy; Google (einschließlich Google-Anmeldung und Google Play) – https://policies.google.com/privacy?hl=de; Paddle – https://www.paddle.com/legal/privacy; STRATO – https://www.strato.de/datenschutz/. Die Anbieter erläutern dort ihre eigenen Datenverarbeitungen, Rechte und ggf. internationale Übermittlungen.';

  @override
  String get privacyPolicyRetentionTitle => 'Aufbewahrung und Kontolöschung';

  @override
  String get privacyPolicyRetentionGeneralTitle => 'Speicherdauer';

  @override
  String get privacyPolicyRetentionGeneralContent => 'Konto- und Bestandsdaten werden grundsätzlich für die Dauer der Kontonutzung benötigt. Andere Daten richten sich nach dem jeweiligen Zweck: solange die Test- oder Kaufberechtigung nachvollzogen, eine Anfrage oder Vertragsangelegenheit bearbeitet, ein Sicherheitsvorfall untersucht oder eine rechtliche Pflicht erfüllt werden muss. Bei erforderlicher Nachweisführung oder Rechtsverteidigung können Daten bis zum Wegfall des Nachweiszwecks bzw. bis zum Ablauf einschlägiger gesetzlicher Aufbewahrungs- oder Verjährungsfristen gespeichert bleiben. Die Löschung von Anbieter-Backups und Infrastrukturprotokollen erfolgt nach den einschlägigen Speicher- und Löschregeln der jeweiligen Dienste. Firebase nennt für Authentication IP-Protokolle von einigen Wochen und für Hosting IP-Daten von einigen Monaten; das sind keine pauschalen Fristen für alle FilaLog-Daten.';

  @override
  String get privacyPolicyAccountDeletionTitle => 'Löschung deines FilaLog-Kontos';

  @override
  String get privacyPolicyAccountDeletionContent => 'Du kannst dein Konto über die vorgesehene Löschfunktion nach erneuter Authentifizierung löschen. Das Verfahren ist darauf ausgelegt, das Firebase-Anmeldekonto, zugeordnete Cloud-Bestände, Druckaufträge, Kauf-/Abo-Zuordnungen und eindeutig kontobezogene Monitoring-Daten zu entfernen. Bei Störungen kann die Löschung über einen Wiederaufnahmeprozess fortgesetzt werden. Lokale kontobezogene Cloud-Sicherungen werden nach bestätigt abgeschlossener Löschung bereinigt; selbst exportierte Sicherungen, andere Kontensicherungen oder unabhängige Gastdaten und Einstellungen können erhalten bleiben. Das Abo beim Verkäufer wird durch Kontolöschung nicht automatisch beendet. Du kannst dich unabhängig davon auch direkt an support@filalog.de wenden.';

  @override
  String get privacyPolicyRemainingDataTitle => 'Daten, die nach Kontolöschung verbleiben können';

  @override
  String get privacyPolicyRemainingDataContent => 'Technische Lösch-Nachweise mit Kontokennung, Status und Zeitangaben schützen vor einer unbeabsichtigten Wiederanlage und ermöglichen die sichere Bestätigung bzw. Wiederaufnahme. Kaufstatistikdaten können ohne direkte UID-Zuordnung erhalten bleiben, enthalten aber ggf. weiterhin zuordenbare Transaktionskennungen. Nicht zuverlässig dem Konto zuordenbare ältere Gaststatistiken sowie zusammengefasste Zähler werden nicht automatisch durch die Kontolöschung entfernt. Erforderliche Kauf-, Support- und Vertragsnachweise, insbesondere für gesetzliche Pflichten oder Rechtsansprüche, bleiben zweckgebunden gespeichert (Art. 6 Abs. 1 lit. c bzw. f DSGVO). Diese Daten sind nicht allein wegen der Entfernung der UID oder eines Hashwerts anonym. Daten beim jeweiligen Verkäufer, dessen Backups und sonstige eigenständige Datenverarbeitungen werden nicht automatisch mitgelöscht. Weitere Löschanfragen kannst du über den Support stellen.';

  @override
  String get privacyPolicyRightsTitle => 'Deine Rechte und Kontakt zur Aufsicht';

  @override
  String get privacyPolicyRightsLabel => 'Auskunft, Berichtigung, Löschung und weitere Rechte';

  @override
  String get privacyPolicyRightsContent => 'Du hast nach Maßgabe der DSGVO das Recht auf Auskunft (Art. 15), Berichtigung (Art. 16), Löschung (Art. 17), Einschränkung (Art. 18) und Datenübertragbarkeit (Art. 20). Soweit eine Verarbeitung auf einer Einwilligung beruht, kannst du diese jederzeit mit Wirkung für die Zukunft widerrufen; die Rechtmäßigkeit der vorherigen Verarbeitung bleibt unberührt. Für die Ausübung deiner Rechte genügt eine Anfrage an support@filalog.de. Zum Schutz deiner Daten kann ein angemessener Identitätsnachweis erforderlich sein.';

  @override
  String get privacyPolicyObjectionTitle => 'Widerspruchsrecht (Art. 21 DSGVO)';

  @override
  String get privacyPolicyObjectionContent => 'Du kannst aus Gründen, die sich aus deiner besonderen Situation ergeben, jederzeit gegen eine Verarbeitung auf Grundlage von Art. 6 Abs. 1 lit. f DSGVO Widerspruch einlegen. Die Verarbeitung wird dann eingestellt, es sei denn, zwingende schutzwürdige Gründe überwiegen oder sie dient der Geltendmachung, Ausübung oder Verteidigung von Rechtsansprüchen. Gegen eine Verarbeitung für Direktwerbung besteht ein jederzeitiges Widerspruchsrecht ohne Begründung.';

  @override
  String get privacyPolicyAutomatedAccessTitle => 'Bereitstellung und automatische Zugangsprüfung';

  @override
  String get privacyPolicyAutomatedAccessContent => 'Die erforderlichen Konto-, Test- und Kaufdaten werden automatisiert genutzt, um die vereinbarte Nutzungsberechtigung zu prüfen und den Zugang zu gewähren oder zu beschränken. Ohne diese Angaben können die jeweils angeforderten Konto- oder Premium-Funktionen nicht bereitgestellt werden. Diese Prüfung beruht auf Nutzungsstatus und Kaufnachweisen, nicht auf einem individuellen Werbe- oder Verhaltensprofil. Bei einer aus deiner Sicht fehlerhaften Zugangsentscheidung oder wenn du eine Überprüfung durch eine Person wünschst, wende dich an support@filalog.de. Freiwillige Angaben und nicht erforderliche Einwilligungen sind keine Voraussetzung für die Nutzung notwendiger Funktionen.';

  @override
  String get privacyPolicyComplaintTitle => 'Beschwerderecht';

  @override
  String get privacyPolicyComplaintContent => 'Du hast nach Art. 77 DSGVO das Recht, dich bei einer Datenschutzaufsichtsbehörde zu beschweren, insbesondere an deinem gewöhnlichen Aufenthaltsort, Arbeitsplatz oder am Ort eines vermuteten Verstoßes. Für den Sitz von FilaLog kommt insbesondere die Landesbeauftragte für Datenschutz und Informationsfreiheit Nordrhein-Westfalen (LDI NRW), https://www.ldi.nrw.de/, in Betracht.';

  @override
  String get termsOfService => 'Nutzungsbedingungen';

  @override
  String get termsOfServiceScope => 'Anbieter und Geltungsbereich';

  @override
  String get termsOfServiceProviderTitle => 'Anbieter';

  @override
  String get termsOfServiceProviderContent => 'FilaLog wird von Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Deutschland, angeboten. Du erreichst FilaLog unter support@filalog.de.';

  @override
  String get termsOfServiceAppUsageTitle => 'Leistungsumfang';

  @override
  String get termsOfServiceAppUsageContent => 'FilaLog unterstützt dich bei der Verwaltung von Filamenten, Spulen und Druckaufträgen, der Bestandsauswertung und der Druckkostenberechnung. Mit einem registrierten FilaLog-Konto kannst du deine Bestandsdaten zwischen den unterstützten Plattformen synchronisieren. Maßgeblich ist der vereinbarte Leistungsumfang.';

  @override
  String get termsOfServiceAgreementTitle => 'Geltung der Bedingungen';

  @override
  String get termsOfServiceAgreementContent => 'Diese Bedingungen regeln die Nutzung von FilaLog, soweit sie wirksam vereinbart wurden. Das bloße Öffnen der App oder dieser Seite gilt nicht als gesonderte Zustimmung zu neuen oder geänderten Vertragsbedingungen. Gesetzliche Rechte und wirksam vereinbarte individuelle Abreden haben Vorrang. Für Käufe über Paddle oder Google Play gelten zusätzlich die jeweiligen Kaufbedingungen.';

  @override
  String get termsOfServiceMembership => 'Testphase, Premium und Vertragsbeendigung';

  @override
  String get termsOfServiceTrialTitle => 'Kostenloser Test';

  @override
  String get termsOfServiceTrialContent => 'Neue berechtigte Nutzer können FilaLog sieben Tage kostenlos testen, auch im Gastmodus. Eine bereits genutzte Testphase kann bei der Registrierung berücksichtigt werden. Der Test wird nicht automatisch kostenpflichtig. Nach Ablauf benötigst du für die weitere reguläre Nutzung eine gültige Premium- oder sonstige Nutzungsberechtigung.';

  @override
  String get termsOfServicePurchaseTitle => 'Kauf und Freischaltung';

  @override
  String get termsOfServicePurchaseContent => 'Ein kostenpflichtiges Abonnement entsteht erst durch einen gesonderten bestätigten Kauf. Bei Web-Käufen verkauft Paddle den Zugang als Wiederverkäufer; Android-Käufe über das Abrechnungssystem von Google Play richten sich nach den dortigen Kaufbedingungen. FilaLog bleibt Anbieter der Anwendung. Die Verkäuferangaben, der Gesamtpreis, die Abrechnungsperiode und die Kaufbedingungen ergeben sich aus dem jeweiligen Kaufvorgang. Premium wird dem zugehörigen FilaLog-Konto nach Prüfung der Kaufdaten zugeordnet.';

  @override
  String get termsOfServiceDurationTitle => 'Laufzeit und Verlängerung';

  @override
  String get termsOfServiceDurationContent => 'Je nach Plattform und Tarif ist eine monatliche oder jährliche Abrechnung möglich. Abonnements können sich gemäß dem Kaufvertrag und dem anwendbaren Recht automatisch verlängern. Zwingende gesetzliche Rechte, insbesondere gegebenenfalls das Recht auf Kündigung mit kürzerer Frist nach Ablauf der Erstlaufzeit, bleiben unberührt. Weitere Tarifinformationen findest du unter „Premium & Abonnement“.';

  @override
  String get termsOfServiceCancellationTitle => 'Kündigung, Widerruf und Erstattung';

  @override
  String get termsOfServiceCancellationContent => 'Verwalte Web-Abonnements über Paddle und Android-Abonnements über Google Play. Die Kündigung zum Ende des bezahlten Zeitraums verhindert in der Regel weitere automatische Verlängerungen. Gesetzliche frühere Beendigungszeitpunkte bleiben unberührt. Widerruf und Rückerstattung sind davon zu unterscheiden. Nutze die jeweiligen Informationen und Zugänge zu Kündigung, Widerruf und Rückerstattung. Das Öffnen eines Links allein erklärt weder eine Kündigung noch einen Widerruf.';

  @override
  String get termsOfServiceUserObligations => 'Konto, Daten und zulässige Nutzung';

  @override
  String get termsOfServiceAccountTitle => 'Benutzerkonto';

  @override
  String get termsOfServiceAccountContent => 'Schütze die Zugangsdaten zu deinem Konto. Wenn du eine unbefugte Nutzung vermutest, wende dich an den Support. Bestandsdaten im Gastmodus werden lokal verwaltet; bei der Registrierung können vorhandene Gastdaten in das Konto übernommen werden.';

  @override
  String get termsOfServiceResponsibilityTitle => 'Eigene Angaben und Datensicherung';

  @override
  String get termsOfServiceResponsibilityContent => 'Achte auf zutreffende Eingaben, insbesondere bei Gewichten, Preisen, Materialdaten und Druckaufträgen. Berechnungen beruhen auf den gespeicherten Werten und können vom tatsächlichen Verbrauch oder den tatsächlichen Kosten abweichen. Nutze die verfügbaren Sicherungsmöglichkeiten für wichtige eigene Daten. Die gesetzlichen Pflichten von FilaLog und deine Ansprüche bei Mängeln bleiben unberührt.';

  @override
  String get termsOfServiceMisuseTitle => 'Zulässige Nutzung';

  @override
  String get termsOfServiceMisuseContent => 'Verwende FilaLog rechtmäßig. Du darfst insbesondere keine fremden Konten ohne Berechtigung nutzen, Zugangsbeschränkungen zu fremden Daten umgehen oder die Sicherheit und den Betrieb der Anwendung absichtlich beeinträchtigen. Gesetzlich erlaubte Handlungen bleiben zulässig.';

  @override
  String get termsOfServiceDeletionTitle => 'Konto löschen';

  @override
  String get termsOfServiceDeletionContent => 'Du kannst dein FilaLog-Konto über die dafür vorgesehene Funktion löschen. Sichere benötigte eigene Daten vorher. Die Kontolöschung oder Deinstallation beendet ein kostenpflichtiges Abonnement nicht automatisch; kündige dieses gesondert beim Verkäufer, wenn du weitere Verlängerungen verhindern möchtest. Dein Recht auf Kontolöschung wird dadurch nicht eingeschränkt. Einzelheiten zur Datenverarbeitung und Aufbewahrung stehen in der Datenschutzerklärung.';

  @override
  String get termsOfServiceLicensesRights => 'Lizenzen und Nutzungsrechte';

  @override
  String get termsOfServiceCopyrightTitle => 'Nutzungsrecht an FilaLog';

  @override
  String get termsOfServiceCopyrightContent => 'Du darfst FilaLog im Umfang deiner wirksamen Nutzungsberechtigung für deine eigenen Zwecke nutzen. Rechte an eigenen Bestandteilen von FilaLog und Rechte Dritter bleiben bei den jeweiligen Rechteinhabern. Rechte an Herstellerangaben, Marken und externen Datenquellen werden nicht pauschal als Eigentum von FilaLog beansprucht.';

  @override
  String get termsOfServiceNoDistributionTitle => 'Vervielfältigung und Lizenzen';

  @override
  String get termsOfServiceNoDistributionContent => 'Die Vervielfältigung, Bearbeitung und Verbreitung geschützter Bestandteile bedarf einer Erlaubnis, soweit sie nicht bereits gesetzlich oder nach einer Lizenz zulässig ist. Insbesondere bleiben gesetzliche Befugnisse zur Nutzung von Computerprogrammen und die Lizenzen von Open-Source-Komponenten unberührt.';

  @override
  String get termsOfServiceUserDataTitle => 'Deine eigenen Inhalte';

  @override
  String get termsOfServiceUserDataContent => 'Bestehende Rechte an deinen selbst eingegebenen Inhalten verbleiben bei den jeweiligen Rechteinhabern. FilaLog beansprucht daran keine ausschließlichen Urheberrechte. Die Verarbeitung deiner Eingaben dient der Bereitstellung der vereinbarten Funktionen und den in der Datenschutzerklärung beschriebenen Zwecken; deine Daten werden durch diese Bedingungen nicht zu einer frei verwertbaren Lizenz für FilaLog.';

  @override
  String get termsOfServiceChanges => 'Aktualisierungen und Verbraucherrechte';

  @override
  String get termsOfServiceUpdatesTitle => 'Änderungen von Leistung und Bedingungen';

  @override
  String get termsOfServiceUpdatesContent => 'Erforderliche Aktualisierungen einschließlich Sicherheitsaktualisierungen richten sich nach den gesetzlichen Pflichten. Darüber hinausgehende Änderungen digitaler Leistungen sind nur unter den anwendbaren gesetzlichen und vertraglichen Voraussetzungen zulässig. Änderungen dieser Nutzungsbedingungen werden nicht allein durch Veröffentlichung oder weitere Nutzung verbindlich. Soweit eine Zustimmung erforderlich ist, muss diese wirksam eingeholt werden.';

  @override
  String get termsOfServiceConsumerRightsTitle => 'Gesetzliche Rechte bei digitalen Produkten';

  @override
  String get termsOfServiceConsumerRightsContent => 'Deine gesetzlichen Verbraucherrechte bei unterbliebener Bereitstellung, Mängeln, erforderlichen Aktualisierungen und Änderungen bleiben unberührt. Soweit die gesetzlichen Voraussetzungen erfüllt sind, kommen insbesondere Nacherfüllung, Preisminderung, Vertragsbeendigung und Schadensersatz in Betracht. Diese Rechte werden durch die Testphase oder die Nutzung eines unentgeltlichen Vertrags nicht pauschal ausgeschlossen.';

  @override
  String get termsOfServiceFinalProvisions => 'Haftung, Kontakt und geltendes Recht';

  @override
  String get termsOfServiceLiabilityTitle => 'Haftung und Kalkulationshinweise';

  @override
  String get termsOfServiceLiabilityContent => 'Die Haftung richtet sich nach den gesetzlichen Vorschriften. FilaLog bietet Verwaltung und Kalkulationshilfen, steuert aber keinen 3D-Drucker und prüft nicht die Eignung von Material oder Bauteilen für einen bestimmten Einsatz. Beachte die aktuellen Herstellerangaben. Diese Hinweise schließen keine gesetzliche Haftung oder gesetzlichen Mängelrechte aus.';

  @override
  String get termsOfServiceSupportTitle => 'Support und weitere Informationen';

  @override
  String get termsOfServiceSupportContent => 'Bei Fragen zur App, zum Konto oder zur Premium-Freischaltung wende dich an support@filalog.de. Für kaufbezogene Fragen stehen dir außerdem die Kontakte des jeweiligen Verkäufers zur Verfügung. Sende keine Passwörter oder vollständigen Zahlungsdaten. Weitere Informationen findest du unter Premium & Abonnement, Datenschutz, Widerruf und Rückerstattung.';

  @override
  String get termsOfServiceApplicableLawTitle => 'Geltendes Recht';

  @override
  String get termsOfServiceApplicableLawContent => 'Für unmittelbar mit FilaLog geschlossene Verträge gilt deutsches Recht, soweit eine solche Rechtswahl zulässig ist. Als Verbraucher verlierst du dadurch nicht den Schutz zwingender Bestimmungen des Rechts, das ohne diese Rechtswahl anwendbar wäre, insbesondere des Rechts deines gewöhnlichen Aufenthalts, soweit die gesetzlichen Voraussetzungen vorliegen. Für Kaufverträge mit anderen Verkäufern gelten deren wirksam vereinbarte Bedingungen und das anwendbare Recht.';

  @override
  String get imprint => 'Impressum';

  @override
  String get imprintUpdated => '16.12.2026';

  @override
  String get imprintLegalBasis => 'Anbieterkennzeichnung gemäß § 5 Digitale-Dienste-Gesetz (DDG).';

  @override
  String get imprintTaxStatusLabel => 'Umsatzsteuerliche Einordnung';

  @override
  String get imprintTaxStatusValue => 'Kleinunternehmer gemäß § 19 UStG.';

  @override
  String get imprintDisputeTitle => 'Verbraucherstreitbeilegung';

  @override
  String get imprintDisputeContent => 'Ich bin weder verpflichtet noch bereit, an Streitbeilegungsverfahren vor einer Verbraucherschlichtungsstelle teilzunehmen. Die gesetzlichen Informationspflichten im konkreten Streitfall gemäß § 37 VSBG bleiben unberührt.';

  @override
  String get imprintProviderDetailsTitle => 'Angaben zum Anbieter';

  @override
  String get imprintAppNameLabel => 'App-Name';

  @override
  String get imprintAppNameValue => 'FilaLog';

  @override
  String get imprintDeveloperLabel => 'Inhaber';

  @override
  String get imprintDeveloperValue => 'Robin Pniok';

  @override
  String get imprintAddressLabel => 'Anschrift';

  @override
  String get imprintAddressValue => 'Diebesweg 8b\n58507 Lüdenscheid\nDeutschland';

  @override
  String get imprintContactTitle => 'Kontakt';

  @override
  String get imprintEmailLabel => 'E-Mail';

  @override
  String get imprintEmailValue => 'support@filalog.de';

  @override
  String get imprintWebsiteLabel => 'Website';

  @override
  String get imprintWebsiteValue => 'https://filalog.de';

  @override
  String get imprintCompanyInformationTitle => 'Unternehmensinformationen';

  @override
  String get imprintCompanyFormLabel => 'Unternehmensform';

  @override
  String get imprintCompanyFormValue => 'Einzelunternehmen';

  @override
  String get imprintBusinessPurposeLabel => 'Unternehmensgegenstand';

  @override
  String get imprintBusinessPurposeValue => 'Entwicklung und Bereitstellung von FilaLog als Webanwendung und Android-App zur Verwaltung von 3D-Druck-Filamenten und Spulen, zur Druckkostenberechnung, Verwaltung von Druckaufträgen und Bestandsauswertung sowie zur Cloud-Synchronisierung für registrierte Konten.';

  @override
  String get imprintLegalNotesTitle => 'Rechtliche Hinweise';

  @override
  String get imprintLiabilityLabel => 'Haftung';

  @override
  String get imprintLiabilityContent => 'Weitere Informationen findest du auf der Seite „Haftung“.';

  @override
  String get imprintCopyrightLabel => 'Urheberrecht';

  @override
  String get imprintCopyrightContent => 'Weitere Informationen findest du auf der Seite „Urheberrecht“.';

  @override
  String get premiumSubscription => 'Premium & Abonnement';

  @override
  String get premiumMembershipTitle => 'Premium und Testphase';

  @override
  String get premiumTitle => 'Leistungsumfang';

  @override
  String get premiumContent => 'FilaLog unterstützt dich bei der Filament- und Spulenverwaltung, der Bestandsauswertung, der Druckkostenberechnung und der Dokumentation von Druckaufträgen. Mit einem registrierten FilaLog-Konto kannst du deine Bestandsdaten zwischen den unterstützten Plattformen synchronisieren. Premium berechtigt zur weiteren regulären Nutzung von FilaLog entsprechend dem vereinbarten Leistungsumfang.';

  @override
  String get premiumSevenDayTrialTitle => 'Kostenloser 7-Tage-Test';

  @override
  String get premiumSevenDayTrialContent => 'Neue berechtigte Nutzer können FilaLog sieben Tage kostenlos testen, auch ohne Registrierung im Gastmodus. Eine zuvor genutzte Testphase kann bei der Registrierung berücksichtigt werden. Der FilaLog-Test ist kein kostenpflichtiges Abonnement und wandelt sich nicht automatisch in ein solches um.';

  @override
  String get premiumAfterTrialTitle => 'Nutzung nach der Testphase';

  @override
  String get premiumAfterTrialContent => 'Wenn dein kostenloser Testzeitraum abgelaufen ist, ist für die weitere reguläre Nutzung eine gültige Premium- oder sonstige Nutzungsberechtigung erforderlich. Ein kostenpflichtiges Abonnement entsteht erst durch einen gesonderten bestätigten Kauf.';

  @override
  String get premiumBillingTitle => 'Tarife und Abrechnung';

  @override
  String get premiumWebPlanTitle => 'Web-Version über Paddle';

  @override
  String get premiumWebPlanContent => 'Vorgesehener Preis in Deutschland: 19,99 € pro Jahr, rechnerisch etwa 1,67 € pro Monat. Der Jahresbetrag wird als Jahreszahlung abgerechnet; der rechnerische Monatsbetrag ist kein eigener monatlicher Tarif für die Web-Version.';

  @override
  String get premiumAndroidPlanTitle => 'Android über Google Play';

  @override
  String get premiumAndroidPlanContent => 'Vorgesehene Preise in Deutschland: 2,49 € pro Monat oder 19,99 € pro Jahr (rechnerisch etwa 1,67 € pro Monat bei Jahreszahlung). Je nach Land, Währung oder Angebot können die tatsächlich verfügbaren Tarife und Preise abweichen.';

  @override
  String get premiumTotalPriceTitle => 'Gesamtpreis und Zahlungsmittel';

  @override
  String get premiumTotalPriceContent => 'Prüfe vor dem Kauf den tatsächlich angezeigten Gesamtpreis einschließlich anfallender Steuern, die Abrechnungsperiode, die Zahlungsmittel und die Kaufbedingungen des Verkäufers. Bei einem wiederkehrenden Tarif fallen die vereinbarten Kosten je Abrechnungsperiode an, solange das Abonnement besteht.';

  @override
  String get premiumPurchaseTitle => 'Kauf und Freischaltung';

  @override
  String get premiumPaymentProcessingTitle => 'Verkäufer und Kaufweg';

  @override
  String get premiumPaymentProcessingContent => 'Beim Web-Kauf verkauft Paddle den Zugang als Wiederverkäufer (Merchant of Record). Android-Käufe über das Abrechnungssystem von Google Play richten sich nach den Google-Play-Bedingungen. Im Europäischen Wirtschaftsraum ist dabei Google Commerce Limited der Kaufvertragspartner. FilaLog bleibt Anbieter der Anwendung. Die maßgeblichen Verkäufer- und Kaufangaben findest du in deinen Kaufunterlagen.';

  @override
  String get premiumActivationTitle => 'Zuordnung zum FilaLog-Konto';

  @override
  String get premiumActivationContent => 'Melde dich vor dem Kauf mit dem FilaLog-Konto an, dem Premium zugeordnet werden soll. Die Freischaltung erfolgt nach Prüfung der Kauf- und Abonnementdaten. Die dem Konto zugeordnete Berechtigung wird beim Zugriff über die unterstützten Plattformen berücksichtigt. Bei einer fehlenden Freischaltung wende dich bitte mit der Bestell-ID oder dem Kaufbeleg an den Support. Sende keine vollständigen Zahlungsdaten.';

  @override
  String get premiumRestorationTitle => 'Bestehende Käufe und Kaufbelege';

  @override
  String get premiumRestorationContent => 'Wenn bereits ein gültiges Google-Play-Abonnement vorhanden ist, kannst du in der Android-App die Funktion „Käufe wiederherstellen“ nutzen. Verwende dabei das betreffende Google-Play-Konto und das zugehörige FilaLog-Konto. Web-Abonnements werden anhand ihrer Zuordnung zum FilaLog-Konto geprüft. Bewahre die Kaufbestätigung des Verkäufers auf und kaufe nicht erneut, nur weil die Freischaltung verzögert ist. Bei Zuordnungsproblemen oder nach einer Kontolöschung hilft dir der Support bei der Klärung.';

  @override
  String get premiumMembershipTermsTitle => 'Laufzeit und Verlängerung';

  @override
  String get premiumDurationTitle => 'Abrechnungszeitraum und automatische Verlängerung';

  @override
  String get premiumDurationContent => 'Je nach Tarif wird Premium monatlich oder jährlich abgerechnet. Ein Abonnement kann sich automatisch kostenpflichtig verlängern, wenn es nicht beendet wurde. Die tatsächliche Laufzeit, der Verlängerungszeitpunkt und die Bedingungen richten sich nach dem Kaufvertrag und dem anwendbaren Recht. Zwingende gesetzliche Rechte, insbesondere gegebenenfalls das Recht auf Beendigung mit kürzerer Frist nach Ablauf einer Erstlaufzeit, bleiben bestehen.';

  @override
  String get premiumPaymentStatusTitle => 'Ausbleibende Zahlung und Ablauf';

  @override
  String get premiumPaymentStatusContent => 'Bei Zahlungsproblemen, einem abgelaufenen Abonnement oder einer wirksamen Vertragsbeendigung kann sich die Nutzungsberechtigung entsprechend dem tatsächlichen Abonnementstatus ändern. Prüfe bei Zahlungsproblemen die Informationen des Verkäufers. Soweit noch eine gültige Berechtigung besteht, soll diese berücksichtigt werden. Die Information über Änderungen der Preise und Vertragsbedingungen richtet sich nach den anwendbaren gesetzlichen und vertraglichen Vorgaben.';

  @override
  String get premiumCancellationSectionTitle => 'Kündigung und Abonnementverwaltung';

  @override
  String get premiumCancellationTitle => 'Abonnement beenden';

  @override
  String get premiumCancellationContent => 'Web-Abonnements verwaltest du über Paddle, Android-Abonnements über die Google-Play-Abonnementverwaltung. Eine reguläre Kündigung über den Verkäufer verhindert in der Regel weitere automatische Verlängerungen. Der Zugriff bleibt bei einer Kündigung zum Ende des bezahlten Zeitraums bis zu dessen Ablauf bestehen, soweit die Nutzungsberechtigung gültig ist. Gesetzlich vorgesehene frühere Beendigungszeitpunkte bleiben unberührt.';

  @override
  String get premiumGoogleEarlyCancellationTitle => 'Besondere Kündigungsmöglichkeit bei Google Play';

  @override
  String get premiumGoogleEarlyCancellationContent => 'Google Play bietet berechtigten Nutzern in Deutschland nach Ablauf der ursprünglichen Abonnementlaufzeit bei Abrechnungszeiträumen von mehr als einem Monat für ab dem 1. März 2022 abgeschlossene Abonnements eine Möglichkeit zur sofortigen Kündigung mit anteiliger Erstattung an. Prüfe diese Option in der Google-Play-Abonnementverwaltung und den dortigen Erstattungsinformationen. Bei einer sofortigen Beendigung endet die zugehörige Nutzungsberechtigung. Gesetzliche Ansprüche bleiben unberührt.';

  @override
  String get premiumPaddleEarlyCancellationTitle => 'Frühere Vertragsbeendigung bei Paddle';

  @override
  String get premiumPaddleEarlyCancellationContent => 'Wenn du über Paddle ein Abonnement abgeschlossen hast und eine frühere Vertragsbeendigung oder eine mögliche anteilige Erstattung beanspruchen möchtest, kannst du dich an den Paddle-Käufersupport wenden. Bei Unterstützung zur Zuordnung deines Abonnements hilft dir auch der FilaLog-Support. Gesetzliche Beendigungs- und Erstattungsrechte bleiben unberührt.';

  @override
  String get premiumDeletionTitle => 'Kontolöschung und Deinstallation';

  @override
  String get premiumDeletionContent => 'Die Löschung deines FilaLog-Kontos sowie die Deinstallation der App kündigen ein bestehendes Abonnement nicht automatisch. Verhindere weitere kostenpflichtige Verlängerungen durch eine separate Kündigung beim Verkäufer. Dein Recht, das FilaLog-Konto zu löschen, wird dadurch nicht eingeschränkt.';

  @override
  String get premiumRightsTitle => 'Verbraucherrechte und Hilfe';

  @override
  String get premiumRefundTitle => 'Widerruf und Rückerstattungen';

  @override
  String get premiumRefundContent => 'Widerruf, Kündigung und Rückerstattung sind unterschiedliche Vorgänge. Eine Kündigung führt nicht in jedem Fall automatisch zu einer Rückerstattung. Maßgeblich sind die gesetzlichen Ansprüche und die zusätzlichen Erstattungsverfahren des Verkäufers. Weitere Informationen findest du in der Widerrufsbelehrung und den Rückerstattungsinformationen. Deine gesetzlichen Rechte bleiben unberührt.';

  @override
  String get premiumUpdatesTitle => 'Digitale Leistungen und Aktualisierungen';

  @override
  String get premiumUpdatesContent => 'Die gesetzlichen Verbraucherrechte bei digitalen Produkten, insbesondere bei Mängeln, unterbliebener Bereitstellung und erforderlichen Aktualisierungen einschließlich Sicherheitsaktualisierungen, bleiben bestehen. Änderungen einer dauerhaft bereitgestellten digitalen Leistung richten sich nach den gesetzlichen Voraussetzungen und den anwendbaren Vertragsbedingungen.';

  @override
  String get premiumSupportTitle => 'Kontakt bei Fragen zum Abonnement';

  @override
  String get premiumSupportContent => 'Für Fragen zu Zahlungen, Rechnungen, Kündigungen und Erstattungen wende dich an den Verkäufer. Paddle-Käufersupport: help@paddle.com oder paddle.net. Google-Play-Hilfe: support.google.com/googleplay. Bei Fragen zu FilaLog, zur Freischaltung und zur Kontozuordnung kannst du dich an support@filalog.de wenden.';

  @override
  String get withdrawal => 'Widerrufsbelehrung';

  @override
  String get withdrawalExerciseTitle => 'Widerruf erklären';

  @override
  String get withdrawalDeclarationTitle => 'Eindeutige Erklärung';

  @override
  String get withdrawalDeclarationContent => 'Wenn dir ein gesetzliches Widerrufsrecht zusteht, kannst du den Vertrag ohne Angabe von Gründen widerrufen. Teile deinen Entschluss der für diesen Vertrag verantwortlichen Vertragspartei eindeutig mit, beispielsweise per E-Mail oder Brief. Du kannst auch die dafür vorgesehene elektronische Widerrufsfunktion nutzen, soweit sie für deinen Vertrag verfügbar ist. Eine Rückerstattungsanfrage oder gewöhnliche Abonnementkündigung ist nicht automatisch ein Widerruf.';

  @override
  String get withdrawalElectronicTitle => 'Elektronischer Widerruf';

  @override
  String get withdrawalElectronicContent => 'Bei einem elektronischen Widerruf gibst du die Angaben zur Person, zum betreffenden Vertrag und zum elektronischen Empfang der Bestätigung an oder bestätigst diese. Erst das Absenden deiner Widerrufserklärung über die Bestätigungsfunktion übermittelt sie. Bei Nutzung der gesetzlichen elektronischen Widerrufsfunktion erhältst du unverzüglich eine Eingangsbestätigung auf einem dauerhaften Datenträger mit dem Inhalt der Erklärung sowie Datum und Uhrzeit des Eingangs. Das bloße Öffnen eines Links erklärt noch keinen Widerruf.';

  @override
  String get withdrawalChannelsTitle => 'Vertragspartner und Widerrufswege';

  @override
  String get withdrawalPaddleTitle => 'Web-Abonnement über Paddle';

  @override
  String get withdrawalPaddleContent => 'Paddle ist Wiederverkäufer (Merchant of Record). Für Käufe aus Deutschland ist nach den Paddle-Käuferbedingungen Paddle.com Market Limited, 30 Old Bailey, London, EC4M 7AU, Vereinigtes Königreich, Kaufvertragspartner. Für berechtigte EU-Transaktionen beschreibt Paddle eine Widerrufsfunktion im Kundenportal während der Widerrufsfrist. Öffne das Portal über den Link in deinem Kaufbeleg oder paddle.net und wähle die Widerrufsoption, sofern sie angezeigt wird. Du kannst deinen Widerruf auch eindeutig gegenüber dem Verkäufer erklären, etwa über help@paddle.com. Für andere Länder beachte den Verkäufer in deinem Kaufbeleg.';

  @override
  String get withdrawalGoogleTitle => 'Android-Abonnement über Google Play';

  @override
  String get withdrawalGoogleContent => 'Bei Käufen über das Google-Play-Abrechnungssystem ist im Europäischen Wirtschaftsraum Google Commerce Limited, Gordon House, Barrow Street, Dublin 4, Irland, Kaufvertragspartner. Google Play informiert über den Widerruf digitaler Dienste und die Erstattungsverfahren. Verwende das Google-Konto des Kaufs und die Bestell-ID. Erkläre ausdrücklich deinen Widerruf gegenüber dem Verkäufer über dessen Widerrufswege oder durch eine andere eindeutige Erklärung. Google Play stellt für digitale Dienste ein Widerrufsformular bereit. Verwende das verlinkte Formular oder die Google-Play-Hilfe, falls das Formular nicht erreichbar ist. Das Öffnen eines Links übermittelt noch keinen Widerruf. Die Angaben zum konkreten Verkäufer findest du in deinen Kaufunterlagen.';

  @override
  String get withdrawalFilaLogTitle => 'Verträge unmittelbar mit FilaLog';

  @override
  String get withdrawalFilaLogContent => 'FilaLog wird von Robin Pniok, Diebesweg 8b, 58507 Lüdenscheid, Deutschland, bereitgestellt. Soweit ein Vertrag unmittelbar mit FilaLog besteht und dir dafür ein Widerrufsrecht zusteht, kannst du deinen Widerruf an diese Anschrift oder support@filalog.de richten. Bei einem über Paddle oder Google Play geschlossenen Kaufvertrag wende dich für den Widerruf des Kaufs an den betreffenden Verkäufer. FilaLog unterstützt dich bei Fragen zur Zuordnung.';

  @override
  String get withdrawalAccessAction => 'Vertrag widerrufen';

  @override
  String get withdrawalAccessDescription => 'Wähle den Anbieter, bei dem du den Vertrag abgeschlossen hast. Für den Zugang über FilaLog musst du dich nicht anmelden. Beim jeweiligen Anbieter kann eine Anmeldung oder Identifizierung des Kaufs erforderlich sein. Das Öffnen eines Links übermittelt noch keinen Widerruf.';

  @override
  String get withdrawalGoogleFormLink => 'Google Play – Widerrufsformular öffnen';

  @override
  String get withdrawalOwnContactHint => 'Für unmittelbar mit FilaLog geschlossene Verträge kannst du eine eindeutige Widerrufserklärung per E-Mail oder Brief abgeben. Der E-Mail-Link ist kein elektronisches Bestätigungsformular.';

  @override
  String get withdrawalRightTitle => 'Widerrufsrecht und Frist';

  @override
  String get withdrawalPeriodTitle => 'Widerrufsfrist';

  @override
  String get withdrawalPeriodContent => 'Bei Fernabsatzverträgen über Dienstleistungen oder nicht auf einem körperlichen Datenträger bereitgestellte digitale Inhalte beträgt die reguläre gesetzliche Widerrufsfrist für Verbraucher 14 Tage ab Vertragsschluss. Sie beginnt nicht vor der gesetzlich erforderlichen Unterrichtung über das Widerrufsrecht. Bei unterbliebener ordnungsgemäßer Belehrung kann sie sich nach den gesetzlichen Vorschriften verlängern.';

  @override
  String get withdrawalDeadlineTitle => 'Wahrung der Frist';

  @override
  String get withdrawalDeadlineContent => 'Zur Wahrung der Widerrufsfrist genügt die rechtzeitige Absendung deiner eindeutigen Widerrufserklärung an den verantwortlichen Vertragspartner. Bei Nutzung der gesetzlichen elektronischen Widerrufsfunktion genügt das Absenden über die Bestätigungsfunktion vor Ablauf der Frist. Bewahre die Erklärung und die Eingangsbestätigung auf.';

  @override
  String get withdrawalTrialTitle => 'Kostenloser 7-Tage-Test';

  @override
  String get withdrawalTrialContent => 'Der kostenlose FilaLog-Test begründet kein kostenpflichtiges Abonnement und wird nicht automatisch in ein solches umgewandelt. Ein kostenpflichtiger Vertrag entsteht erst durch einen gesonderten bestätigten Kauf. Etwaige gesetzliche Widerrufsrechte für einen unentgeltlichen Vertrag bleiben unberührt.';

  @override
  String get withdrawalPremiumTitle => 'Digitale Leistungen und Leistungsbeginn';

  @override
  String get withdrawalDigitalServiceTitle => 'Art der Leistung';

  @override
  String get withdrawalDigitalServiceContent => 'FilaLog bietet digitale Funktionen zur Verwaltung und Auswertung von Filamenten sowie Druckaufträgen; mit einem registrierten Konto ist eine Cloud-Synchronisierung möglich. Für das Widerrufsrecht gelten unterschiedliche Voraussetzungen bei digitalen Dienstleistungen und digitalen Inhalten. Die rechtliche Einordnung richtet sich nach dem konkreten Vertragsgegenstand und nicht allein nach der Bezeichnung einer App oder eines Abonnements.';

  @override
  String get withdrawalEarlyExpiryTitle => 'Digitale Dienstleistungen';

  @override
  String get withdrawalEarlyExpiryContent => 'Bei einer entgeltlichen Dienstleistung erlischt das gesetzliche Widerrufsrecht vorzeitig wegen der Leistungserbringung nur bei vollständiger Erbringung und Erfüllung der dafür vorgeschriebenen gesetzlichen Voraussetzungen, insbesondere der erforderlichen ausdrücklichen Zustimmung zum vorzeitigen Beginn und der Bestätigung der Kenntnis vom Erlöschen bei vollständiger Vertragserfüllung. Die bloße Freischaltung einer laufenden Dienstleistung führt nicht allein zum Verlust des Widerrufsrechts.';

  @override
  String get withdrawalDigitalContentTitle => 'Nicht körperliche digitale Inhalte';

  @override
  String get withdrawalDigitalContentContent => 'Bei entgeltlichen digitalen Inhalten, die nicht auf einem körperlichen Datenträger bereitgestellt werden, kann das Widerrufsrecht mit dem Beginn der Vertragserfüllung erlöschen, wenn die dafür vorgeschriebenen gesetzlichen Voraussetzungen vorliegen. Dazu gehören die erforderliche ausdrückliche Zustimmung zum vorzeitigen Beginn, die Bestätigung der Kenntnis vom dadurch eintretenden Verlust des Widerrufsrechts und die gesetzlich erforderliche Vertragsbestätigung. Ein pauschaler Verzicht wird hier nicht unterstellt.';

  @override
  String get withdrawalConsequencesTitle => 'Folgen eines wirksamen Widerrufs';

  @override
  String get withdrawalRepaymentTitle => 'Rückzahlung';

  @override
  String get withdrawalRepaymentContent => 'Nach einem wirksamen Widerruf sind erhaltene Zahlungen nach den gesetzlichen Vorgaben grundsätzlich spätestens binnen 14 Tagen ab Eingang der Widerrufserklärung zurückzuzahlen. Für die Rückzahlung ist grundsätzlich dasselbe Zahlungsmittel zu verwenden, außer es wurde ausdrücklich etwas anderes vereinbart und dir entstehen dadurch keine Kosten. Maßgeblich sind der konkrete Vertrag und die gesetzlichen Vorschriften.';

  @override
  String get withdrawalCompensationTitle => 'Wertersatz bei Dienstleistungen';

  @override
  String get withdrawalCompensationContent => 'Hast du ausdrücklich verlangt, dass eine entgeltliche Dienstleistung vor Ablauf der Widerrufsfrist beginnt, kann bei einem Widerruf unter den gesetzlichen Voraussetzungen ein angemessener Betrag für die bis dahin erbrachte Leistung geschuldet sein. Dies setzt insbesondere die gesetzlich erforderliche vorherige Information voraus. Günstigere Bedingungen und zwingende Verbraucherrechte bleiben unberührt.';

  @override
  String get withdrawalAccessTitle => 'Premium-Zugang und Konto';

  @override
  String get withdrawalAccessContent => 'Ein wirksamer Widerruf eines Premium-Vertrags kann die zugehörige Nutzungsberechtigung beenden. Andere weiterhin gültige Berechtigungen bleiben unberührt. Ein Widerruf ist nicht mit der Löschung deines FilaLog-Kontos gleichzusetzen. Die gesetzlichen Rechte hinsichtlich deiner Daten und bereitgestellter Inhalte bleiben bestehen.';

  @override
  String get withdrawalModelSectionTitle => 'Muster-Widerrufsformular';

  @override
  String get withdrawalModelTitle => 'Freiwillig nutzbare Vorlage';

  @override
  String get withdrawalModelContent => 'An: [Name und Anschrift oder E-Mail-Adresse des zuständigen Vertragspartners]\nHiermit widerrufe ich den von mir abgeschlossenen Vertrag über folgende Dienstleistung bzw. digitale Leistung: [Vertrag bezeichnen]\nBestellt am / Vertrag geschlossen am: [Datum]\nName: [Name des Verbrauchers]\nAnschrift: [Anschrift des Verbrauchers]\nUnterschrift (nur bei Mitteilung auf Papier):\nDatum:\n\nDu kannst diese Vorlage verwenden, musst es aber nicht. Sende die ausgefüllte Erklärung an den zuständigen Vertragspartner.';

  @override
  String get withdrawalInformationTitle => 'Weitere Informationen';

  @override
  String get withdrawalPurchaseInfoTitle => 'Kaufunterlagen und Unterstützung';

  @override
  String get withdrawalPurchaseInfoContent => 'Beachte die für deinen Kauf geltenden Vertragsunterlagen und die Widerrufsinformationen des Verkäufers. Bei Schwierigkeiten mit dem Widerrufsweg oder der Kaufzuordnung kannst du dich auch an support@filalog.de wenden. Halte die Bestell- oder Transaktions-ID bereit. Sende keine Passwörter oder vollständigen Zahlungsdaten. Deine gesetzlichen Rechte werden durch diese Hinweise nicht eingeschränkt.';

  @override
  String get withdrawalPaddleLink => 'Paddle-Kundenportal öffnen';

  @override
  String get withdrawalGoogleLink => 'Google Play – Widerrufsinformationen';

  @override
  String get withdrawalEmailLink => 'E-Mail an FilaLog öffnen';

  @override
  String get withdrawalLinkError => 'Der Link konnte nicht geöffnet werden. Nutze bitte die angegebene Kontaktadresse oder die Kaufunterlagen.';

  @override
  String get withdrawalReasonTitle => 'Ohne Angabe von Gründen';

  @override
  String get withdrawalReasonContent => 'Der Widerruf kann innerhalb der gesetzlichen Widerrufsfrist ohne Angabe von Gründen erfolgen.';

  @override
  String get refundPolicy => 'Rückerstattungsrichtlinie';

  @override
  String get refundGeneralTitle => 'Grundlagen und Erstattungsansprüche';

  @override
  String get refundScopeTitle => 'Gesetzliche und freiwillige Rückerstattungen';

  @override
  String get refundScopeContent => 'Rückerstattungen für FilaLog Premium richten sich nach dem jeweils anwendbaren Recht, den beim Kauf geltenden Vereinbarungen und den zusätzlichen Erstattungsverfahren des Verkäufers. Gesetzliche Ansprüche sind von freiwilligen Kulanzleistungen zu unterscheiden. Diese Richtlinie schränkt weder zwingende Verbraucherrechte noch bereits wirksam vereinbarte günstigere Bedingungen ein.';

  @override
  String get refundTrialTitle => 'Kostenloser 7-Tage-Test';

  @override
  String get refundTrialContent => 'Der kostenlose FilaLog-Test löst keine Zahlung aus und wird nicht automatisch in ein kostenpflichtiges Abonnement umgewandelt. Eine Rückerstattung setzt grundsätzlich eine Zahlung voraus. Bei einer unerwarteten Abbuchung prüfe, ob ein gesonderter kostenpflichtiger Kauf vorliegt.';

  @override
  String get refundWebTitle => 'Web-Version über Paddle';

  @override
  String get refundWebRequestTitle => 'Rückerstattung beantragen';

  @override
  String get refundWebRequestContent => 'Bei Web-Abonnements ist Paddle Wiederverkäufer (Merchant of Record). Wende dich für einen Erstattungsantrag an paddle.net oder nutze den Support-Link in deinem Kaufbeleg. Bei Fragen zu FilaLog oder zur Zuordnung des Kaufs hilft dir support@filalog.de.';

  @override
  String get refundWebDiscretionaryTitle => 'Erstattungsanfragen innerhalb von 14 Tagen';

  @override
  String get refundWebDiscretionaryContent => 'Du kannst innerhalb von 14 Tagen nach der jeweiligen Paddle-Transaktion eine freiwillige Rückerstattung beantragen. Eine Anfrage innerhalb dieser Frist allein garantiert keine Erstattung. Paddle prüft freiwillige Anfragen im Einzelfall und kann eine vollständige oder anteilige Rückerstattung gewähren oder die Anfrage ablehnen. Die beim Kauf geltenden Bedingungen und deine gesetzlichen Ansprüche bleiben unberührt; für gesetzliche Ansprüche gelten die jeweiligen gesetzlichen Fristen.';

  @override
  String get refundAndroidTitle => 'Android über Google Play';

  @override
  String get refundAndroidRequestTitle => 'Erstattung über Google Play beantragen';

  @override
  String get refundAndroidRequestContent => 'Bei Käufen über die Android-App und das Google-Play-Abrechnungssystem kannst du eine Erstattungsanfrage über die Google-Play-Hilfe stellen. Verwende das Google-Konto, mit dem du gekauft hast, und den zugehörigen Kaufbeleg. Informationen und Antragswege findest du unter support.google.com/googleplay.';

  @override
  String get refundAndroidTermsTitle => 'Voraussetzungen und Fristen';

  @override
  String get refundAndroidTermsContent => 'Google Play unterscheidet unter anderem zwischen digitalen Inhalten und digitalen Dienstleistungen und berücksichtigt je nach Erstattungsgrund den Zeitpunkt des Kaufs. Ob ein gesetzlicher Erstattungsanspruch besteht oder eine freiwillige Erstattung möglich ist, richtet sich nach dem konkreten Kauf, dem anwendbaren Recht und den Anbieterbedingungen. Eine pauschale Erstattungszusage oder ein pauschaler Ausschluss des Widerrufsrechts erfolgt hier nicht.';

  @override
  String get refundCancellationTitle => 'Kündigung und anteilige Erstattung';

  @override
  String get refundOrdinaryCancellationTitle => 'Reguläre Abonnementkündigung';

  @override
  String get refundOrdinaryCancellationContent => 'Eine Kündigung zum Ende des bezahlten Zeitraums verhindert in der Regel weitere automatische Verlängerungen. Sie führt nicht allein deshalb zur Rückzahlung bereits gezahlter Beträge. Gesetzliche Rechte auf frühere Vertragsbeendigung oder anteilige Erstattung bleiben bestehen. Die Löschung des FilaLog-Kontos oder die Deinstallation der App kündigt ein bestehendes Abonnement nicht automatisch und löst keine automatische Rückerstattung aus.';

  @override
  String get refundGooglePartialTitle => 'Besondere Erstattungsoption bei Google Play';

  @override
  String get refundGooglePartialContent => 'Für berechtigte Nutzer in Deutschland bietet Google Play eine sofortige Kündigung mit anteiliger Erstattung an, wenn das Abonnement am oder nach dem 1. März 2022 abgeschlossen wurde, der Abrechnungszeitraum länger als ein Monat ist und die ursprüngliche Abonnementlaufzeit bereits abgelaufen ist. Prüfe die Option in deiner Google-Play-Abonnementverwaltung. Die zugehörige Nutzungsberechtigung endet bei sofortiger Beendigung. Das gesetzliche Widerrufsrecht bleibt unberührt.';

  @override
  String get refundPaddlePartialTitle => 'Frühere Vertragsbeendigung bei Paddle';

  @override
  String get refundPaddlePartialContent => 'Wenn du bei einem Web-Abonnement eine frühere Beendigung oder anteilige Rückerstattung beanspruchen möchtest, wende dich an den Paddle-Käufersupport. Bei Zuordnungsproblemen hilft auch der FilaLog-Support. Eine gesetzlich geschuldete Erstattung hängt nicht von einer freiwilligen Kulanzentscheidung ab.';

  @override
  String get refundRightsTitle => 'Gesetzliche Verbraucherrechte';

  @override
  String get refundWithdrawalTitle => 'Widerruf';

  @override
  String get refundWithdrawalContent => 'Bei Fernabsatzverträgen besteht für Verbraucher grundsätzlich ein gesetzliches Widerrufsrecht. Die reguläre Widerrufsfrist beträgt bei den einschlägigen Verträgen 14 Tage. Fristbeginn, mögliche Ausnahmen, Voraussetzungen eines vorzeitigen Leistungsbeginns und die Erstattungsfolgen richten sich nach dem anwendbaren Recht. Einzelheiten findest du in der separaten Widerrufsbelehrung und den Informationen des Verkäufers. Die freiwillige Erstattungsanfrage ist kein Ersatz für die Ausübung des Widerrufsrechts.';

  @override
  String get refundDefectsTitle => 'Nichtbereitstellung und Mängel';

  @override
  String get refundDefectsContent => 'Wenn FilaLog nicht vertragsgemäß bereitgestellt wird oder Mängel aufweist, können Verbraucher nach den anwendbaren gesetzlichen Vorschriften Ansprüche haben. Dazu gehören je nach Voraussetzungen die Bereitstellung oder Nacherfüllung, eine Preisminderung, die Beendigung des Vertrages sowie weitere gesetzliche Ansprüche. Bei einer wirksamen Minderung oder Vertragsbeendigung können Rückzahlungen geschuldet sein. Diese Rechte sind nicht auf die freiwillige 14-Tage-Antragsfrist begrenzt.';

  @override
  String get refundProcessingTitle => 'Bearbeitung und Auswirkungen';

  @override
  String get refundPaymentTitle => 'Erstattungsbetrag und Auszahlung';

  @override
  String get refundPaymentContent => 'Je nach Rechtsgrund kann eine vollständige oder anteilige Rückerstattung geschuldet sein. Bei freiwilligen Erstattungen richtet sich der Betrag nach der Entscheidung des Verkäufers. Die Auszahlung erfolgt über den jeweiligen Verkäufer. Für gesetzlich geschuldete Erstattungen gelten die gesetzlichen Fristen und Vorgaben zum Zahlungsmittel. Informationen zu freiwilligen Erstattungen und ihrem Bearbeitungsstatus erhältst du beim Verkäufer; die Zeit bis zur Gutschrift kann auch vom Zahlungsweg abhängen.';

  @override
  String get refundEntitlementTitle => 'Auswirkung auf Premium';

  @override
  String get refundEntitlementContent => 'Eine Rückerstattung kann mit der Beendigung oder Änderung des zugehörigen Abonnements verbunden sein. FilaLog berücksichtigt bei der Berechtigungsprüfung den tatsächlichen Abonnementstatus; eine andere weiterhin gültige Nutzungsberechtigung bleibt davon unberührt. Prüfe nach einer Erstattung, ob dein Abonnement wie beabsichtigt beendet wurde, wenn du keine weitere Verlängerung möchtest.';

  @override
  String get refundSupportTitle => 'Fragen und Unterstützung';

  @override
  String get refundContactTitle => 'Hilfe beim Kauf oder bei einer Erstattung';

  @override
  String get refundContactContent => 'Paddle: paddle.net oder help@paddle.com. Google Play: support.google.com/googleplay. FilaLog: support@filalog.de bei technischen Problemen, fehlender Freischaltung oder Fragen zum Dienst. Wende dich zur Geltendmachung gesetzlicher Ansprüche an die jeweils verantwortliche Vertragspartei. Deine gesetzlichen Rechte werden durch diese Hinweise nicht eingeschränkt.';

  @override
  String get refundReceiptTitle => 'Angaben zur Zuordnung';

  @override
  String get refundReceiptContent => 'Halte für Rückfragen die Bestell- oder Transaktions-ID und gegebenenfalls das Kaufdatum bereit. Beschreibe das Anliegen so, dass der konkrete Kauf oder Fehler zugeordnet werden kann. Sende keine Passwörter, vollständigen Karten- oder sonstigen vollständigen Zahlungsdaten. Bewahre Kaufbelege und Erstattungsbestätigungen auf.';

  @override
  String get consumerInformation => 'Verbraucherinformationen';

  @override
  String get consumerProviderTitle => 'Anbieter und Vertragspartner';

  @override
  String get consumerResponsibleTitle => 'Anbieter der FilaLog-Anwendung';

  @override
  String get consumerContactTitle => 'Kontakt für Fragen und Beschwerden';

  @override
  String get consumerContactContent => 'Bei Fragen zur Anwendung, bei technischen Problemen oder Beschwerden kannst du dich an den FilaLog-Support wenden. Die Anschrift des Anbieters steht oben und im Impressum. Bei Anliegen zu Käufen wende dich auch an den jeweiligen Verkäufer.';

  @override
  String get consumerPaddleTitle => 'Kauf über Paddle (Web)';

  @override
  String get consumerPaddleContent => 'Beim Web-Abonnement verkauft Paddle den Zugang als Wiederverkäufer (Merchant of Record); FilaLog wird vom Anbieter der Anwendung bereitgestellt. Für Käufe aus Deutschland ist nach den Paddle-Käuferbedingungen Paddle.com Market Limited, 30 Old Bailey, London, EC4M 7AU, Vereinigtes Königreich, Kaufvertragspartner. Bei Käufen aus anderen Ländern kann eine andere Paddle-Gesellschaft zuständig sein. Die für deinen Kauf geltenden Angaben findest du in den Käuferbedingungen und den Kaufunterlagen. Kauf- und Zahlungshilfe: help@paddle.com oder paddle.net.';

  @override
  String get consumerGooglePlayTitle => 'Kauf über Google Play (Android)';

  @override
  String get consumerGooglePlayContent => 'Bei einem Kauf über das Abrechnungssystem von Google Play richtet sich der Kaufvertrag nach den Google-Play-Bedingungen. Im Europäischen Wirtschaftsraum ist dies für die über dieses Abrechnungssystem angebotenen digitalen Produkte Google Commerce Limited, Gordon House, Barrow Street, Dublin 4, Irland. FilaLog bleibt Anbieter der Anwendung. Die für deinen Kauf maßgeblichen Angaben stehen im Kaufdialog und Kaufbeleg. Kaufhilfe: support.google.com/googleplay.';

  @override
  String get consumerProductTitle => 'Leistungsumfang und Testphase';

  @override
  String get consumerFeaturesTitle => 'Digitale Dienstleistung';

  @override
  String get consumerFeaturesContent => 'FilaLog ist eine Anwendung zur Verwaltung von Filamenten und einzelnen Spulen, Bestands- und Verbrauchsauswertung, Druckkostenermittlung und Dokumentation von Druckaufträgen. Registrierte Nutzer können ihre Bestandsdaten mit der Cloud synchronisieren. Der Leistungsumfang umfasst keine Lieferung von Filament, Druckern oder anderen physischen Produkten.';

  @override
  String get consumerTrialTitle => 'Kostenloser 7-Tage-Test';

  @override
  String get consumerTrialContent => 'Neue berechtigte Nutzer können FilaLog sieben Tage kostenlos testen, auch im Gastmodus. Eine bereits genutzte Testphase kann bei der Registrierung berücksichtigt werden. Der FilaLog-Test startet kein kostenpflichtiges Abonnement. Nach Ablauf der Testphase ist für die weitere reguläre Nutzung Premium erforderlich, sofern nicht bereits eine gültige Nutzungsberechtigung besteht. Erst ein gesonderter kostenpflichtiger Kauf löst eine Zahlung aus.';

  @override
  String get consumerCompatibilityTitle => 'Technische Voraussetzungen';

  @override
  String get consumerEnvironmentTitle => 'Geräte, Browser und Verbindung';

  @override
  String get consumerEnvironmentContent => 'FilaLog wird als Webanwendung und Android-App angeboten. Für Android ist ein Gerät erforderlich, das im Google Play Store als mit der App kompatibel angezeigt wird. Die Webversion benötigt einen geeigneten aktuellen Browser mit JavaScript und funktionsfähigem Webspeicher. Eine Internetverbindung ist insbesondere für Anmeldung, Cloud-Synchronisierung, Abonnementkauf und die Online-Prüfung der Nutzungsberechtigung erforderlich. Eine eigenständige iOS-App wird derzeit nicht angeboten.';

  @override
  String get consumerAccessTitle => 'Zugang und Datenformate';

  @override
  String get consumerAccessContent => 'Die Testphase kann ohne registriertes Konto genutzt werden. Für Premium benötigst du ein angemeldetes FilaLog-Konto, dem der Kauf zugeordnet werden kann. Der Kauf über Google Play setzt zusätzlich den Zugang zum Google-Play-Abrechnungssystem voraus. Die Nutzung ist an eine gültige Test- oder Premium-Berechtigung gebunden. Filamente und Druckaufträge können über die Backup-Funktion im JSON-Format gesichert und in FilaLog importiert werden. FilaLog steuert keine Drucker und setzt keine Verbindung zu einem bestimmten Druckermodell voraus.';

  @override
  String get consumerPricingTitle => 'Preise und Abrechnung';

  @override
  String get consumerPremiumTitle => 'Premium-Tarife';

  @override
  String get consumerPremiumContent => 'Vorgesehene Preise in Deutschland: Web-Jahresabo über Paddle: 19,99 € pro Jahr (rechnerisch ca. 1,67 € pro Monat). Android über Google Play: 2,49 € pro Monat oder 19,99 € pro Jahr (rechnerisch ca. 1,67 € pro Monat). Bei einem Jahresabo wird der Jahresbetrag abgerechnet, nicht der rechnerische Monatsbetrag. Je nach Land, Währung und Angebot können die im Kaufdialog angegebenen Preise abweichen. Prüfe vor dem Abschluss den dort angezeigten Gesamtpreis einschließlich anfallender Steuern und die Abrechnungsperiode.';

  @override
  String get consumerPaymentTitle => 'Zahlung und Freischaltung';

  @override
  String get consumerPaymentContent => 'Die verfügbaren Zahlungsmittel und die Kaufdetails findest du im jeweiligen Kaufdialog von Paddle oder Google Play. FilaLog ordnet das Abonnement deinem angemeldeten Konto zu. Der Premium-Zugang wird nach erfolgreicher Prüfung der Kauf- und Abonnementdaten freigeschaltet. Falls die Freischaltung nicht erfolgt, wende dich bitte an den Support.';

  @override
  String get consumerContractTitle => 'Bestellung und Vertragsunterlagen';

  @override
  String get consumerContractConclusionTitle => 'Bestellablauf';

  @override
  String get consumerContractConclusionContent => 'Melde dich bei FilaLog an, wähle den auf deiner Plattform verfügbaren Premium-Tarif und öffne den Kaufdialog. Prüfe dort Tarif, Preis, Zahlungsart und die Vertragsbedingungen. Eine kostenpflichtige Bestellung erfolgt erst durch die abschließende Bestätigung im Kaufdialog. Der Vertragsschluss richtet sich nach den Bedingungen des jeweiligen Verkäufers und den gesetzlichen Voraussetzungen. Allein das Öffnen des Kaufdialogs schließt kein kostenpflichtiges Abonnement ab.';

  @override
  String get consumerCorrectionTitle => 'Eingaben und Vertragssprache';

  @override
  String get consumerCorrectionContent => 'Überprüfe deine Auswahl und Eingaben vor der abschließenden Bestätigung. Solange du die Bestellung noch nicht verbindlich abgegeben hast, kannst du den Kaufdialog abbrechen, bei Bedarf deine Angaben korrigieren und den Kauf erneut starten. Die FilaLog-Oberfläche und diese Hinweise sind auf Deutsch und Englisch verfügbar. Die im Kaufdialog verfügbaren Vertragssprachen richten sich nach dem jeweiligen Verkäufer.';

  @override
  String get consumerConfirmationTitle => 'Kaufbestätigung und Vertragsunterlagen';

  @override
  String get consumerConfirmationContent => 'Die Kaufbestätigung und Belege werden vom jeweiligen Verkäufer bereitgestellt. Bei Paddle erfolgt die Bestätigung insbesondere per E-Mail; bei Google Play findest du Kaufbelege auch im Bestellverlauf deines Google-Kontos. Bewahre die Kaufbestätigung und die beim Kauf geltenden Vertragsbedingungen auf. FilaLog stellt keine eigene vollständige Kaufvertragshistorie bereit. Deine gesetzlichen Rechte auf Vertragsbestätigung und Zugang zu Vertragsunterlagen bleiben unberührt.';

  @override
  String get consumerSubscriptionTitle => 'Vertragsdauer und Vertragsbeendigung';

  @override
  String get consumerRenewalTitle => 'Laufzeit und Verlängerung';

  @override
  String get consumerRenewalContent => 'Premium wird als Abonnement mit monatlicher oder jährlicher Abrechnung angeboten, abhängig vom Kaufweg. Ein nicht gekündigtes Abonnement kann sich automatisch kostenpflichtig verlängern. Beachte die im Kaufdialog angegebenen Laufzeiten und Kündigungsbedingungen. Zwingende gesetzliche Kündigungsrechte, einschließlich gegebenenfalls kürzerer Kündigungsfristen, bleiben bestehen.';

  @override
  String get consumerCancellationTitle => 'Kündigung und Kontolöschung';

  @override
  String get consumerCancellationContent => 'Die Verwaltung des Abonnements erfolgt beim jeweiligen Verkäufer: bei Web-Käufen über das Paddle-Kundenportal, bei Android-Käufen über die Google-Play-Abonnementverwaltung. Die Löschung des FilaLog-Kontos beendet ein bestehendes Abonnement nicht automatisch. Kündige es separat, wenn du weitere Verlängerungen verhindern möchtest. Die gesetzlichen Kündigungsrechte und dein Recht auf Kontolöschung bleiben unberührt.';

  @override
  String get consumerSupportTitle => 'Verbraucherrechte und Unterstützung';

  @override
  String get consumerWithdrawalTitle => 'Widerruf und Rückerstattung';

  @override
  String get consumerWithdrawalContent => 'Verbrauchern steht bei Fernabsatzverträgen grundsätzlich ein gesetzliches Widerrufsrecht zu. Voraussetzungen, Frist, Ausübung und etwaige Folgen eines vorzeitigen Leistungsbeginns richten sich nach dem anwendbaren Recht. Widerruf, Kündigung und Rückerstattung sind unterschiedliche Vorgänge. Weitere Informationen findest du in der Widerrufsbelehrung, in den Rückerstattungsinformationen und den Kaufunterlagen des Verkäufers. Gesetzliche Ansprüche werden durch dessen freiwillige Erstattungsbedingungen nicht eingeschränkt.';

  @override
  String get consumerDefectsTitle => 'Gesetzliche Mängelrechte und Aktualisierungen';

  @override
  String get consumerDefectsContent => 'Für digitale Produkte bestehen bei Vorliegen der gesetzlichen Voraussetzungen Ansprüche auf vertragsgemäße Bereitstellung, erforderliche Aktualisierungen einschließlich Sicherheitsaktualisierungen sowie Rechte bei Mängeln. Je nach Voraussetzungen kommen beispielsweise Nacherfüllung, Preisminderung, Vertragsbeendigung oder Schadensersatz in Betracht. Diese Rechte werden durch die Verbraucherinformationen nicht eingeschränkt.';

  @override
  String get consumerHelpTitle => 'Hilfe bei einem Problem';

  @override
  String get consumerHelpContent => 'Bei Fragen zur Anwendung oder technischen Problemen hilft dir der FilaLog-Support. Für Fragen zu einer Zahlung oder einem Vertragsschluss informiere auch den jeweiligen Verkäufer. Du kannst dich mit einer Beschwerde an die für deinen Anspruch verantwortliche Stelle wenden. Die Kontaktwege stehen oben. Hinweise zur außergerichtlichen Streitbeilegung für den FilaLog-Anbieter findest du im Impressum.';

  @override
  String get liability => 'Haftung';

  @override
  String get liabilityTitle => 'Haftung';

  @override
  String get liabilityContentTitle => 'Filament- und Bestandsdaten';

  @override
  String get liabilityCatalogTitle => 'Katalog- und Materialangaben';

  @override
  String get liabilityCatalogContent => 'Der Filamentkatalog enthält unter anderem Hersteller- und Produktangaben, Materialdichten und Drucktemperaturen. Diese Werte können je nach Produkt, Materialzusammensetzung, Charge und Datenquelle abweichen oder sich ändern. Prüfe deshalb bei der Auswahl und Verwendung eines Filaments die aktuellen produktspezifischen Herstellerangaben. Katalogwerte ersetzen keine Prüfung am konkreten Material.';

  @override
  String get liabilityStockTitle => 'Restgewicht und Verbrauch';

  @override
  String get liabilityStockContent => 'FilaLog verwaltet Filamente, einzelne Spulen und Druckaufträge anhand der gespeicherten Angaben. Berechnete Restgewichte und Verbrauchswerte können vom tatsächlich vorhandenen Material abweichen, zum Beispiel durch Wiegeabweichungen, Fehldrucke, Materialabfall oder nicht erfassten Verbrauch. Prüfe bei Bedarf den tatsächlichen Bestand durch Wiegen und berücksichtige dabei das Leerspulengewicht.';

  @override
  String get liabilityCalculationTitle => 'Druckkosten und Kalkulation';

  @override
  String get liabilityCostEstimateTitle => 'Berechnungsgrundlagen';

  @override
  String get liabilityCostEstimateContent => 'Der Druckkostenrechner verwendet deine Eingaben und die ausgewählten Berechnungsgrundlagen, zum Beispiel Materialmenge, Dichte, Spulenpreis, Druckdauer, Leistungsaufnahme, Strompreis und optionale Zusatzkosten. Die Ergebnisse dienen der Planung und sind abhängig von diesen Werten. Tatsächlicher Material- und Energieverbrauch sowie weitere Kosten können davon abweichen.';

  @override
  String get liabilityPricingTitle => 'Verkaufspreis und Gewinn';

  @override
  String get liabilityPricingContent => 'Berechnete Verkaufspreise, Gebühren, Umsatzsteuerbeträge und Gewinne sind Kalkulationshilfen auf Grundlage der eingegebenen Werte. Sie sind keine Zusage eines tatsächlichen Gewinns und keine Steuer- oder Unternehmensberatung. Prüfe vor betrieblichen Entscheidungen die tatsächlichen Kosten, Gebühren und die für dich geltenden steuerlichen Anforderungen.';

  @override
  String get liabilityUsageTitle => '3D-Druck und Sicherheit';

  @override
  String get liabilityGeneralInformationTitle => 'Bestimmungsgemäße Nutzung von FilaLog';

  @override
  String get liabilityGeneralInformationContent => 'FilaLog unterstützt dich bei der Filament- und Bestandsverwaltung, Druckkostenberechnung und Dokumentation von Druckaufträgen. Die Anwendung steuert deinen 3D-Drucker nicht und prüft nicht, ob ein Druckverfahren, Material oder fertiges Bauteil für einen bestimmten Einsatz sicher oder geeignet ist.';

  @override
  String get liabilityPrintSafetyTitle => 'Herstellervorgaben und Druckbedingungen';

  @override
  String get liabilityPrintSafetyContent => 'Beachte beim 3D-Druck die Bedienungs- und Sicherheitshinweise der Drucker- und Materialhersteller, insbesondere zu Temperaturen, Belüftung und sicherem Betrieb. Geeignete Einstellungen hängen vom konkreten Drucker, Material und Einsatz ab. FilaLog ersetzt keine Sicherheitsprüfung, keine Materialprüfung und keine fachliche Beurteilung sicherheitsrelevanter Bauteile.';

  @override
  String get liabilityDataTitle => 'Verfügbarkeit und Datensicherung';

  @override
  String get liabilityAvailabilityTitle => 'Lokale Daten und Synchronisierung';

  @override
  String get liabilityAvailabilityContent => 'Je nach Nutzung werden Daten lokal gespeichert und bei registrierten Konten mit Cloud-Diensten synchronisiert. Die Synchronisierung kann beispielsweise durch fehlende Internetverbindung, technische Störungen oder Wartungsarbeiten verzögert oder unterbrochen werden. Prüfe bei einer Störung, ob deine Änderungen gespeichert und nach Wiederherstellung der Verbindung synchronisiert wurden. Die gesetzlichen und vertraglichen Leistungspflichten bleiben unberührt.';

  @override
  String get liabilityBackupTitle => 'Eigene Datensicherungen';

  @override
  String get liabilityBackupContent => 'Es empfiehlt sich, die Backup-Exportfunktion regelmäßig zu nutzen, insbesondere vor einem Gerätewechsel, einer Neuinstallation oder größeren Änderungen am Datenbestand. Bewahre die Sicherungsdateien an einem sicheren Ort auf und prüfe sie bei Bedarf. Diese Empfehlung schränkt weder die Pflichten des Anbieters noch deine gesetzlichen Ansprüche bei einem Datenverlust ein.';

  @override
  String get liabilityExternalContentTitle => 'Externe Inhalte';

  @override
  String get liabilityExternalLinksTitle => 'Links und externe Dienste';

  @override
  String get liabilityExternalLinksContent => 'FilaLog kann auf Webseiten von Herstellern und anderen Anbietern verweisen. Die jeweiligen Betreiber stellen ihre eigenen Inhalte bereit und können diese ändern. Ein Link bedeutet nicht automatisch, dass FilaLog sämtliche dort dargestellten Aussagen übernimmt. Die gesetzliche Verantwortung des Anbieters für eigene Leistungen und den Umgang mit externen Inhalten und Diensten bleibt bestehen.';

  @override
  String get liabilityLegalTitle => 'Haftung und gesetzliche Ansprüche';

  @override
  String get liabilityScopeTitle => 'Gesetzlicher Haftungsumfang';

  @override
  String get liabilityScopeContent => 'Die Haftung richtet sich nach den anwendbaren gesetzlichen Vorschriften. Diese Hinweise enthalten keinen Haftungsausschluss und keine Beschränkung von Schadensersatzansprüchen. Insbesondere bleiben Ansprüche wegen Vorsatzes, grober Fahrlässigkeit, Verletzung von Leben, Körper oder Gesundheit sowie aufgrund sonstiger zwingender Haftungsvorschriften unberührt.';

  @override
  String get liabilityConsumerRightsTitle => 'Verbraucherrechte bei digitalen Produkten';

  @override
  String get liabilityConsumerRightsContent => 'Deine gesetzlichen Verbraucherrechte bleiben unberührt. Soweit die Vorschriften für digitale Produkte anwendbar sind, gilt dies insbesondere für Ansprüche bei unterbliebener Bereitstellung, bei Mängeln und hinsichtlich vorgeschriebener Aktualisierungen. Bei Vorliegen der gesetzlichen Voraussetzungen kommen unter anderem Nacherfüllung, Preisminderung, Vertragsbeendigung oder Schadensersatz in Betracht.';

  @override
  String get copyright => 'Urheberrecht';

  @override
  String get copyrightRightsTitle => 'Urheberrechte';

  @override
  String get copyrightAppTitle => 'App';

  @override
  String get copyrightAppContent => 'Die von mir entwickelten Bestandteile von FilaLog, insbesondere der eigene Programmcode, sind nach Maßgabe der §§ 69a ff. UrhG geschützt. Rechte Dritter bleiben unberührt.';

  @override
  String get copyrightUsageTitle => 'Nutzung';

  @override
  String get copyrightUsageContent => 'Die Nutzung der App richtet sich nach den Nutzungsbedingungen und den geltenden gesetzlichen Vorschriften. Vervielfältigung, Bearbeitung und Verbreitung geschützter Bestandteile bedürfen einer Erlaubnis, soweit sie nicht gesetzlich oder durch eine Lizenz gestattet sind. Insbesondere bleiben die gesetzlichen Befugnisse nach §§ 69d und 69e UrhG unberührt.';

  @override
  String get copyrightGraphicsContentTitle => 'Grafiken & Inhalte';

  @override
  String get copyrightOwnContentTitle => 'Eigene Inhalte';

  @override
  String get copyrightOwnContentContent => 'Eigene Texte, Grafiken, Logos und Gestaltungselemente sind geschützt, soweit die gesetzlichen Voraussetzungen, insbesondere nach § 2 UrhG, erfüllt sind.';

  @override
  String get copyrightThirdPartyTitle => 'Drittanbieter';

  @override
  String get copyrightThirdPartyContent => 'Rechte an Inhalten Dritter verbleiben bei den jeweiligen Rechteinhabern. Für deren Nutzung gelten die jeweiligen Lizenzbedingungen oder gesetzlichen Erlaubnisse. Weitere Informationen findest du unter Bildnachweise.';

  @override
  String get copyrightCatalogTitle => 'Filamentkatalog und Markenrechte';

  @override
  String get copyrightDatabaseTitle => 'Katalog und Datenbank';

  @override
  String get copyrightDatabaseContent => 'Der Filamentkatalog enthält unter anderem Hersteller-, Produkt- und Materialinformationen. Schutzrechte an der eigenen Zusammenstellung können nach §§ 87a ff. UrhG bestehen, sofern die gesetzlichen Voraussetzungen erfüllt sind. Einzelne Sachinformationen werden dadurch nicht pauschal zu geschützten eigenen Inhalten. Rechte und Lizenzbedingungen externer Datenquellen bleiben unberührt.';

  @override
  String get copyrightTrademarksTitle => 'Hersteller- und Produktbezeichnungen';

  @override
  String get copyrightTrademarksContent => 'Hersteller- und Produktbezeichnungen dienen der Identifikation und Zuordnung von Filamenten. Rechte an fremden Marken verbleiben bei den jeweiligen Rechteinhabern. Ihre Verwendung richtet sich insbesondere nach §§ 14 und 23 MarkenG. Die Nennung allein bedeutet keine Partnerschaft oder Empfehlung durch den Hersteller.';

  @override
  String get copyrightUserDataTitle => 'Eigene Nutzerdaten';

  @override
  String get copyrightUserDataContent => 'An deinen selbst eingegebenen Inhalten, beispielsweise eigenen Filamentinformationen und Druckaufträgen, beansprucht FilaLog keine ausschließlichen Urheberrechte. Bestehende Rechte verbleiben bei den jeweiligen Rechteinhabern. Die Verarbeitung deiner Daten richtet sich nach den Nutzungsbedingungen und der Datenschutzerklärung.';

  @override
  String get copyrightLicenseNoticeTitle => 'Lizenzhinweis';

  @override
  String get copyrightOpenSourceTitle => 'Open-Source';

  @override
  String get copyrightOpenSourceContent => 'Für verwendete Open-Source-Komponenten gelten die jeweiligen Lizenzbedingungen. Diese bleiben von den vorstehenden Hinweisen unberührt. Gesetzliche und lizenzvertragliche Nutzungsrechte werden durch diese Seite nicht eingeschränkt.';

  @override
  String get imageCredits => 'Bildnachweise';

  @override
  String get imageCreditsGraphicsTitle => 'Verwendete Grafiken';

  @override
  String get imageCreditsOwnGraphicsTitle => 'Eigene Grafiken';

  @override
  String get imageCreditsOwnGraphicsContent => 'Das FilaLog-Logo wurde mit Unterstützung künstlicher Intelligenz erstellt. Die Filament- und Spulengrafiken wurden für FilaLog selbst erstellt oder mit KI-Unterstützung gestaltet und teilweise eigenständig weiterbearbeitet. Rechte bestehen, soweit die gesetzlichen Voraussetzungen erfüllt sind.';

  @override
  String get imageCreditsAppIconsTitle => 'App-Icons';

  @override
  String get imageCreditsAppIconsContent => 'Die Benutzeroberfläche verwendet insbesondere die mit Flutter bereitgestellten Material Icons. Für die verwendeten Symbole und Softwarebibliotheken gelten ihre jeweiligen Lizenzbedingungen.';

  @override
  String get imageCreditsColorsDesignTitle => 'Farben & Design';

  @override
  String get imageCreditsInterfaceTitle => 'Benutzeroberfläche';

  @override
  String get imageCreditsInterfaceContent => 'Das Design von FilaLog wurde eigenständig entwickelt.';

  @override
  String get imageCreditsBrandsTitle => 'Marken';

  @override
  String get imageCreditsBrandsContent => 'Hersteller- und Produktnamen dienen der Kennzeichnung und Zuordnung von Filamenten. Markenrechte verbleiben bei den jeweiligen Rechteinhabern. Die Nennung begründet keine Partnerschaft oder Empfehlung durch die Hersteller.';

  @override
  String get imageCreditsNoticeTitle => 'Hinweis';

  @override
  String get imageCreditsUpdateTitle => 'Aktualisierung';

  @override
  String get imageCreditsUpdateContent => 'Die Angaben zu Bildern, Datenquellen und Lizenzen werden bei Änderungen des Angebots entsprechend ergänzt.';

  @override
  String get imageCreditsFlagsTitle => 'Flaggen zur Sprachauswahl';

  @override
  String get imageCreditsFlagsContent => 'Die deutsche und britische Flagge dienen der Sprachauswahl. Die verwendeten PNG-Grafiken stammen von Flagpedia (Flagcdn) und sind laut Anbieter gemeinfrei (Public Domain), auch für die kommerzielle Nutzung.';

  @override
  String get imageCreditsFlagsSource => 'Flagpedia – Quelle und Nutzungsbedingungen';

  @override
  String get imageCreditsGoogleTitle => 'Google-Anmeldung';

  @override
  String get imageCreditsGoogleContent => 'Das Google-Zeichen kennzeichnet die Anmeldung mit einem Google-Konto. Die Rechte an der Marke und dem Logo liegen beim jeweiligen Rechteinhaber. Für die Verwendung gelten die Google-Markenrichtlinien.';

  @override
  String get imageCreditsCatalogTitle => 'Filamentkatalog und Datenquellen';

  @override
  String get imageCreditsCatalogContent => 'Der Filamentkatalog wurde überwiegend eigenständig zusammengestellt und um Daten aus der offenen Filamentdatenbank SpoolmanDB ergänzt. Diese Quelle steht unter der MIT-Lizenz. Der ursprüngliche Lizenz- und Copyright-Hinweis bleibt erhalten.';

  @override
  String get imageCreditsMitTitle => 'SpoolmanDB – MIT-Lizenz (Originaltext)';

  @override
  String get imageCreditsSoftwareTitle => 'Software und Open-Source-Lizenzen';

  @override
  String get imageCreditsSoftwareContent => 'FilaLog verwendet Flutter und weitere Softwarebibliotheken. Die mit der Anwendung bereitgestellten Lizenzhinweise können hier eingesehen werden.';

  @override
  String get imageCreditsGoogleSource => 'Google-Markenrichtlinien';

  @override
  String get imageCreditsCatalogSource => 'SpoolmanDB – Quellprojekt und Lizenz';

  @override
  String get account => 'Konto';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signInFailed => 'Anmeldung fehlgeschlagen.';

  @override
  String get signInSubtitle => 'Mit einem bestehenden Konto anmelden.';

  @override
  String get welcomeBack => 'Willkommen zurück';

  @override
  String get loginSubtitle => 'Melde dich mit deinem Benutzerkonto an.';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get resetPassword => 'Passwort zurücksetzen';

  @override
  String get resetPasswordSubtitle => 'Gib deine E-Mail-Adresse ein. Wir senden dir einen Link zum Zurücksetzen deines Passworts.';

  @override
  String get sendingResetLink => 'Link wird gesendet...';

  @override
  String get sendResetLink => 'Link senden';

  @override
  String get resetLinkSent => 'Link gesendet';

  @override
  String get resetPasswordSent => 'Wir haben dir eine E-Mail zum Zurücksetzen deines Passworts gesendet.';

  @override
  String get resetPasswordFailed => 'Das Zurücksetzen des Passworts ist fehlgeschlagen.';

  @override
  String get signingIn => 'Anmeldung...';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get createAccountSubtitle => 'Ein neues Benutzerkonto erstellen.';

  @override
  String get registerAppBarTitle => 'Konto erstellen';

  @override
  String get registerTitle => 'Neues Benutzerkonto';

  @override
  String get registerSubtitle => 'Erstelle dein persönliches Benutzerkonto.';

  @override
  String get repeatPassword => 'Passwort wiederholen';

  @override
  String get registerButton => 'Konto erstellen';

  @override
  String get or => 'oder';

  @override
  String get continueWithGoogle => 'Mit Google fortfahren';

  @override
  String get registrationFailed => 'Registrierung fehlgeschlagen.';

  @override
  String get emailAlreadyInUse => 'Diese E-Mail-Adresse wird bereits verwendet.';

  @override
  String get weakPassword => 'Das Passwort ist zu schwach.';

  @override
  String get invalidEmail => 'Die E-Mail-Adresse ist ungültig.';

  @override
  String get signOut => 'Abmelden';

  @override
  String get signOutSubtitle => 'Vom aktuellen Konto abmelden.';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountSubtitle => 'Benutzerkonto und gespeicherte Daten dauerhaft löschen.';

  @override
  String get deleteAccountTitle => 'Konto dauerhaft löschen?';

  @override
  String get deleteAccountWarning => 'Dein FilaLog-Konto, deine Filamente, Druckaufträge und zugehörigen Kontodaten werden dauerhaft gelöscht. Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountSubscriptionWarning => 'Wichtig: Die Kontolöschung kündigt ein bestehendes Abonnement nicht automatisch. Kündige dein Abonnement separat über Google Play oder Paddle, damit keine weiteren Verlängerungen erfolgen. Du kannst dein Konto trotzdem löschen.';

  @override
  String get deleteAccountGooglePlay => 'Google-Play-Abonnements verwalten';

  @override
  String get deleteAccountPaddle => 'Paddle-Abonnement verwalten';

  @override
  String get deleteAccountConfirm => 'Konto endgültig löschen';

  @override
  String get deleteAccountInProgress => 'Konto wird gelöscht …';

  @override
  String get deleteAccountReauthentication => 'Aus Sicherheitsgründen musst du dich erneut anmelden, bevor dein Konto gelöscht werden kann.';

  @override
  String get deleteAccountFailed => 'Die Kontolöschung konnte nicht abgeschlossen werden. Bitte versuche es erneut oder kontaktiere den Support.';

  @override
  String get deleteAccountCancelled => 'Kontolöschung abgebrochen';

  @override
  String get deleteAccountPending => 'Die Kontolöschung wird verarbeitet. Bitte versuche nicht, dich erneut anzumelden.';

  @override
  String get deleteAccountSuccess => 'Dein Konto wurde gelöscht.';

  @override
  String get deleteAccountNoSubscriptionCancellation => 'Ich habe verstanden, dass ich ein bestehendes Abonnement separat kündigen muss.';

  @override
  String get deleteAccountDataLossAcknowledgement => 'Ich habe verstanden, dass meine Kontodaten dauerhaft gelöscht werden.';

  @override
  String signOutFailed(String error) {
    return 'Abmelden fehlgeschlagen: $error';
  }

  @override
  String get about => 'Über';

  @override
  String get appName => 'FilaLog';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get developer => 'Entwickler';

  @override
  String get technology => 'Technologie';

  @override
  String get website => 'Website';

  @override
  String get thankYou => 'Vielen Dank';

  @override
  String get thankYouMessage => 'Vielen Dank, dass du FilaLog verwendest.';

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get feedbackMailGreeting => 'Hallo,\n\n';

  @override
  String get feedbackMailDescription => 'ich habe folgendes Feedback oder einen Verbesserungsvorschlag:\n\n';

  @override
  String get errorReportMailGreeting => 'Hallo,\n\n';

  @override
  String get errorReportMailDescription => 'ich habe folgenden Fehler gefunden.\n\n';

  @override
  String get appVersionLabel => 'App-Version:';

  @override
  String get deviceLabel => 'Gerät:';

  @override
  String get browserLabel => 'Browser (bei Web):';

  @override
  String get descriptionLabel => 'Beschreibung:';

  @override
  String get stepsToReproduceLabel => 'Schritte zum Nachstellen:';

  @override
  String get supportMailGreeting => 'Hallo,\n\n';

  @override
  String get supportMailDescription => 'ich benötige Hilfe bei folgendem Thema.\n\n';

  @override
  String get thankYouMail => 'Vielen Dank.';

  @override
  String get details => 'Details';

  @override
  String get totalInventory => 'Gesamtbestand';

  @override
  String get inventoryValue => 'Lagerwert';

  @override
  String get noFilamentsAvailable => 'Keine Filamente vorhanden';

  @override
  String get printJobs => 'Druckjobs';

  @override
  String get statisticsPrints => 'Drucke';

  @override
  String get statisticsMaterials => 'Materialien';

  @override
  String get statisticsConsumption => 'Verbrauch';

  @override
  String get printed => 'Gedruckt';

  @override
  String get totalPrintCosts => 'Druckkosten Gesamt';

  @override
  String get averageCostPerPrint => 'Ø Kosten pro Druck';

  @override
  String get quickActions => 'Schnellaktionen';

  @override
  String get calculatePrint => 'Druck berechnen';

  @override
  String get newManufacturer => 'Neuer Hersteller';

  @override
  String get manufacturerName => 'Herstellername';

  @override
  String get newMaterial => 'Neues Material';

  @override
  String get materialName => 'Materialname';

  @override
  String get newVariant => 'Neue Variante';

  @override
  String get variantName => 'Variantenname';

  @override
  String get newColor => 'Neue Farbe';

  @override
  String get colorName => 'Farbname';

  @override
  String get searchManufacturer => 'Hersteller suchen...';

  @override
  String get searchMaterial => 'Material suchen...';

  @override
  String get searchVariant => 'Variante suchen...';

  @override
  String get searchColor => 'Farbe suchen...';

  @override
  String get add => 'Hinzufügen';

  @override
  String get fillAllRequiredFields => 'Bitte alle Pflichtfelder ausfüllen.';

  @override
  String get temperatures => 'Temperaturen';

  @override
  String get inventoryAndCost => 'Bestand & Kosten';

  @override
  String get spoolWeight => 'Spulengewicht';

  @override
  String get custom => 'Benutzerdefiniert...';

  @override
  String get weightInGrams => 'Gewicht in g';

  @override
  String get printSettings => 'Druckeinstellungen';

  @override
  String get printSaved => 'Druck gespeichert';

  @override
  String get addPrinter => 'Drucker hinzufügen';

  @override
  String get editPrinter => 'Drucker bearbeiten';

  @override
  String get printerName => 'Druckername';

  @override
  String get averageWatt => 'Durchschnittliche Leistung';

  @override
  String get enterPrinterNameAndWatt => 'Bitte Druckername und Leistung eingeben.';

  @override
  String get managePrinters => 'Drucker verwalten';

  @override
  String get noCustomPrinters => 'Keine eigenen Drucker vorhanden.';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get deletePrinter => 'Drucker löschen';

  @override
  String confirmDeletePrinter(String printerName) {
    return 'Drucker $printerName wirklich löschen?';
  }

  @override
  String get searchPrinter => 'Drucker suchen...';

  @override
  String get calculateCosts => 'Kosten berechnen';

  @override
  String get project => 'Projekt';

  @override
  String get projectName => 'Projektname';

  @override
  String get date => 'Datum';

  @override
  String get selectDate => 'Datum auswählen';

  @override
  String get selectFilament => 'Filament auswählen';

  @override
  String get selectPrinter => 'Drucker auswählen';

  @override
  String get calculation => 'Berechnung';

  @override
  String get watt => 'Watt';

  @override
  String get objectWeight => 'Objektgewicht';

  @override
  String get printTimeMinutes => 'Druckzeit in Minuten';

  @override
  String get spoolPrice => 'Spulenpreis';

  @override
  String get electricityCostPerKwh => 'Stromkosten pro kWh';

  @override
  String get subtractFromStock => 'Vom Bestand abziehen';

  @override
  String get filamentCost => 'Filamentkosten';

  @override
  String get electricityCost => 'Stromkosten';

  @override
  String get totalCost => 'Gesamtkosten';

  @override
  String get usageByMaterial => 'Verbrauch nach Material';

  @override
  String get usageByMonth => 'Verbrauch nach Monat';

  @override
  String get costsByMaterial => 'Kosten nach Material';

  @override
  String get costsByMonth => 'Kosten nach Monat';

  @override
  String get overallOverview => 'Gesamtübersicht';

  @override
  String get printTime => 'Druckzeit';

  @override
  String get costs => 'Kosten';

  @override
  String get welcomeTrialTitle => '7 Tage kostenlos testen';

  @override
  String get welcomeTrialDescription => 'Teste FilaLog 7 Tage kostenlos und entscheide danach, ob du Premium nutzen möchtest.';

  @override
  String get welcomePerMonth => 'pro Monat';

  @override
  String get welcomePerYear => 'pro Jahr';

  @override
  String get welcomeCheaper => 'Günstiger';

  @override
  String get welcomeTrialFooter => 'Nach Ablauf der Testphase kannst du entscheiden, ob du FilaLog Premium weiter nutzen möchtest.';

  @override
  String get averagePerPrint => 'Durchschnitt pro Druck';

  @override
  String get topMaterial => 'Top-Material';

  @override
  String get usageByMaterialWithUnit => 'Verbrauch nach Material (g)';

  @override
  String get usageByMonthWithUnit => 'Verbrauch nach Monat (g)';

  @override
  String get costsByMaterialWithUnit => 'Kosten nach Material (€)';

  @override
  String get costsByMonthWithUnit => 'Kosten nach Monat (€)';

  @override
  String get noPrintData => 'Keine Druckdaten vorhanden.';

  @override
  String get sortByDateNewest => 'Datum (neu → alt)';

  @override
  String get sortByDateOldest => 'Datum (alt → neu)';

  @override
  String get sortByCost => 'Kosten';

  @override
  String get sortByWeight => 'Gewicht';

  @override
  String get sortByProjectName => 'Projektname';

  @override
  String get today => 'Heute';

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String get thisMonth => 'Dieser Monat';

  @override
  String get thisYear => 'Dieses Jahr';

  @override
  String get printHistory => 'Druckhistorie';

  @override
  String get searchProject => 'Projekt suchen...';

  @override
  String get resetFilters => 'Filter zurücksetzen';

  @override
  String get noPrintsAvailable => 'Keine Druckaufträge vorhanden.';

  @override
  String historyJobs(int count) {
    return '$count Auftrag(e)';
  }

  @override
  String get guestMode => 'Gastmodus';

  @override
  String get guestModeDescription => 'Testen Sie FilaLog 7 Tage kostenlos und ohne Registrierung.';

  @override
  String get guestModeDataInfo => 'Alle während dieser Zeit erstellten Daten bleiben erhalten und können später in ein Benutzerkonto übernommen werden.';

  @override
  String get startAsGuest => 'Als Gast starten';

  @override
  String get login => 'Anmelden';

  @override
  String get loginDescription => 'Melden Sie sich mit Ihrem bestehenden Benutzerkonto an.';

  @override
  String get loginDataInfo => 'Ihre Daten werden automatisch synchronisiert und stehen Ihnen auf Android und in der Web-Version zur Verfügung.';

  @override
  String get registerAccount => 'Konto erstellen';

  @override
  String get registerAccountDescription => 'Erstellen Sie ein neues Benutzerkonto und sichern Sie Ihre Daten dauerhaft.';

  @override
  String get registerAccountDataInfo => 'Ihre vorhandenen Daten aus dem Gastmodus werden automatisch übernommen und stehen Ihnen anschließend auf allen unterstützten Geräten zur Verfügung.';

  @override
  String get accountCreated => 'Konto erstellt';

  @override
  String get accountSuccessfullyCreated => 'Konto erfolgreich erstellt';

  @override
  String get accountCreatedDescription => 'Dein Benutzerkonto wurde erfolgreich erstellt.';

  @override
  String get verifyEmailTitle => 'E-Mail bestätigen';

  @override
  String get verifyEmailAlmostDone => 'Fast geschafft';

  @override
  String get verifyEmailInstructions => 'Wir haben dir eine Bestätigungs-E-Mail gesendet.\n\nBitte öffne den Link in der E-Mail, um dein Benutzerkonto zu aktivieren.';

  @override
  String get verifyEmailNotVerified => 'E-Mail wurde noch nicht bestätigt.';

  @override
  String get verifyEmailCheckFailed => 'Die E-Mail-Bestätigung konnte nicht überprüft werden. Bitte versuche es erneut.';

  @override
  String get verifyEmailResent => 'Bestätigungs-E-Mail wurde erneut gesendet.';

  @override
  String get verifyEmailSendFailed => 'Die Bestätigungs-E-Mail konnte nicht gesendet werden.';

  @override
  String get verifyEmailChecking => 'Wird geprüft...';

  @override
  String get verifyEmailCheckAgain => 'Erneut prüfen';

  @override
  String get verifyEmailSending => 'Wird gesendet...';

  @override
  String get verifyEmailResend => 'E-Mail erneut senden';

  @override
  String get accountCreatedEmailVerificationInfo => 'Bitte bestätige jetzt deine E-Mail-Adresse. Anschließend kannst du dich anmelden und FilaLog nutzen.';

  @override
  String get emailConfirmed => 'E-Mail bestätigt';

  @override
  String get emailRequired => 'Bitte gib deine E-Mail-Adresse ein.';

  @override
  String get emailInvalid => 'Bitte gib eine gültige E-Mail-Adresse ein.';

  @override
  String get passwordRequired => 'Bitte gib dein Passwort ein.';

  @override
  String get passwordTooShort => 'Das Passwort muss mindestens 8 Zeichen lang sein.';

  @override
  String get confirmPasswordRequired => 'Bitte wiederhole dein Passwort.';

  @override
  String get passwordsDoNotMatch => 'Die Passwörter stimmen nicht überein.';

  @override
  String get back => 'Zurück';

  @override
  String get trialExpiredTitle => 'Deine Testphase ist beendet';

  @override
  String get trialExpiredSubtitle => 'Du hast FilaLog 7 Tage lang kostenlos getestet.';

  @override
  String get trialExpiredLoginHint => 'Melde dich mit deinem FilaLog-Konto an, um Premium freizuschalten.';

  @override
  String get trialExpiredPremiumHint => 'Wähle jetzt dein Premium-Abonnement und nutze weiterhin alle Funktionen ohne Einschränkungen.';

  @override
  String get trialExpiredLoginButton => 'Anmelden';

  @override
  String get trialExpiredRegisterButton => 'Konto erstellen';

  @override
  String get trialExpiredLoginRequiredInfo => 'Ein Premium-Abonnement kann erst nach der Anmeldung eindeutig deinem FilaLog-Konto zugeordnet werden.';

  @override
  String get trialExpiredMonthlyTitle => 'Monatlich';

  @override
  String get trialExpiredMonthlyPrice => '2,49 €';

  @override
  String get trialExpiredMonthlyPeriod => 'pro Monat';

  @override
  String get trialExpiredYearlyTitle => 'Jährlich';

  @override
  String get trialExpiredYearlyPrice => '19,99 €';

  @override
  String get trialExpiredYearlyPeriod => 'pro Jahr';

  @override
  String get trialExpiredYearlyBadge => 'Günstiger';

  @override
  String get trialExpiredWebCheckoutOpened => 'Paddle wurde geöffnet. Schließe dort das Abonnement ab.';

  @override
  String get trialExpiredWebCheckoutOpenedInfo => 'Der Paddle-Checkout wurde geöffnet. Schließe dort das Abonnement ab. Die Freischaltung erfolgt anschließend automatisch.';

  @override
  String get trialExpiredPurchaseSuccessTitle => 'Vielen Dank für deinen Einkauf!';

  @override
  String get trialExpiredPurchaseSuccessMessage => 'Dein Premium-Zugang wurde erfolgreich aktiviert. Du wirst jetzt zum Dashboard weitergeleitet.';

  @override
  String get trialExpiredWebCheckoutStartError => 'Das Premium-Abonnement konnte nicht gestartet werden.';

  @override
  String get trialExpiredWebManagementInfo => 'Die Zahlung und Verwaltung des Web-Abonnements erfolgt über Paddle.';

  @override
  String get trialExpiredAndroidManagementInfo => 'Die Zahlung und Verwaltung des Android-Abonnements erfolgt über Google Play.';

  @override
  String get trialExpiredRestorePurchases => 'Käufe wiederherstellen';

  @override
  String get trialExpiredAndroidUnavailableInfo => 'Google Play Billing wird derzeit noch eingerichtet.';

  @override
  String get trialExpiredRestoreError => 'Google-Play-Käufe konnten nicht wiederhergestellt werden.';

  @override
  String get premiumSettingsTitle => 'Premium-Abo';

  @override
  String get premiumSettingsTrialActive => 'Deine kostenlose Testphase ist aktiv.';

  @override
  String get premiumSettingsTrialInfo => 'Du kannst Premium bereits jetzt freischalten und FilaLog ohne Unterbrechung weiter nutzen.';

  @override
  String get premiumSettingsActive => 'FilaLog Premium ist aktiv.';

  @override
  String get premiumSettingsActiveInfo => 'Du hast bereits Zugriff auf alle Premium-Funktionen.';

  @override
  String get premiumSettingsPurchaseSuccess => 'Premium wurde erfolgreich aktiviert.';

  @override
  String get premiumSettingsLoginRequired => 'Melde dich an, um ein Premium-Abonnement abzuschließen.';

  @override
  String get premiumSettingsPurchaseStartError => 'Der Google-Play-Kauf konnte nicht gestartet werden.';

  @override
  String get v12Color => 'Farbe';

  @override
  String get v12Variant => 'Variante';

  @override
  String get v12PrintData => 'Druckdaten';

  @override
  String get v12Weight => 'Gewicht';

  @override
  String get v12PrintTime => 'Druckzeit';

  @override
  String get v12Costs => 'Kosten (€)';

  @override
  String get v12Date => 'Datum';

  @override
  String get v12ProductionCosts => 'Produktionskosten';

  @override
  String get v12TotalProductionCost => 'Produktionskosten gesamt';

  @override
  String get v12SalesCalculation => 'Verkaufskalkulation';

  @override
  String get v12NetSellingPrice => 'Nettoverkaufspreis';

  @override
  String get v12GrossSellingPrice => 'Bruttoverkaufspreis';

  @override
  String get v12CostBreakdown => 'Kostenaufschlüsselung';

  @override
  String get v12EditPrintJob => 'Druckauftrag bearbeiten';

  @override
  String get v12ProjectName => 'Projektname';

  @override
  String get v12WeightG => 'Gewicht (g)';

  @override
  String get v12PrintTimeMin => 'Druckzeit (min)';

  @override
  String get v12Cancel => 'Abbrechen';

  @override
  String get v12Save => 'Speichern';

  @override
  String get v12PrintDetails => 'Druckdetails';

  @override
  String get v12Edit => 'Bearbeiten';

  @override
  String get v12PrintedOn => 'Gedruckt am';

  @override
  String get v12FilamentCost => 'Filamentkosten';

  @override
  String get v12ElectricityCost => 'Stromkosten';

  @override
  String get v12PrinterDepreciation => 'Druckerabschreibung';

  @override
  String get v12Maintenance => 'Wartung';

  @override
  String get v12AdditionalWear => 'Zusätzlicher Verschleiß';

  @override
  String get v12Preparation => 'Vorbereitung';

  @override
  String get v12PostProcessing => 'Nachbearbeitung';

  @override
  String get v12PackagingLabor => 'Verpackungsarbeit';

  @override
  String get v12FailedPrints => 'Fehldrucke';

  @override
  String get v12SupportAndWaste => 'Support und Ausschuss';

  @override
  String get v12AdditionalMaterials => 'Zusätzliche Materialien';

  @override
  String get v12PackagingAndShipping => 'Verpackung und Versand';

  @override
  String get v12Overhead => 'Gemeinkosten';

  @override
  String get v12ProfitMarkup => 'Gewinnaufschlag';

  @override
  String get v12PlatformFees => 'Plattformgebühren';

  @override
  String get v12Vat => 'Mehrwertsteuer';

  @override
  String get v12ActualProfit => 'Tatsächlicher Gewinn';

  @override
  String get v12AdditionalProductionCosts => 'Zusätzliche Produktionskosten';

  @override
  String get v12InvalidSellingFees => 'Ungültige Verkaufsgebühren. Bitte Prozentsatz prüfen.';

  @override
  String get v12DeleteJobStockQuestion => 'Möchtest du den Druckauftrag löschen und das verbrauchte Filament den ursprünglichen Spulen zurückbuchen?';

  @override
  String get v12DeleteJobNoRefund => 'Für diesen Druckauftrag ist keine sichere Rückbuchung möglich. Du kannst ihn ohne Bestandsänderung löschen.';

  @override
  String get v12DeleteWithoutRefund => 'Nur löschen';

  @override
  String get v12DeleteAndRefund => 'Löschen & zurückbuchen';

  @override
  String get v12StockRefundUnavailable => 'Rückbuchung nicht möglich. Der Druckauftrag wurde nicht gelöscht.';

  @override
  String get selectSpool => 'Spule auswählen';

  @override
  String get selectSpoolRequired => 'Spule auswählen (erforderlich)';

  @override
  String get chooseSpoolFirst => 'Bitte zuerst eine Spule auswählen.';

  @override
  String get checkAllSpoolDetails => 'Bitte die Angaben aller Spulen prüfen.';

  @override
  String get overallRemainingSpoolWeight => 'Gesamtes Restgewicht';

  @override
  String get overallSpoolPurchasePrice => 'Gesamter Kaufpreis';

  @override
  String get whatsNewVersion121 => 'Version 1.2.1';

  @override
  String get whatsNewVersion121Content => '• Verbesserte Erfassung der App-Nutzung zur technischen Fehleranalyse\n• Optimierungen beim Start im Gastmodus\n• Stabilitätsverbesserungen und kleinere Fehlerbehebungen';

  @override
  String get accountDeletionErrorAuthentication => 'Die Identität konnte nicht bestätigt werden. Bitte prüfe deine Anmeldedaten.';

  @override
  String get accountDeletionErrorCancelled => 'Die Identitätsbestätigung wurde abgebrochen.';

  @override
  String get accountDeletionErrorSession => 'Die Anmeldesitzung hat sich geändert. Bitte öffne die Seite erneut.';

  @override
  String get accountDeletionErrorUnavailable => 'Die Identitätsbestätigung ist derzeit nicht verfügbar. Bitte versuche es erneut.';

  @override
  String get accountDeletionErrorRecovery => 'Der sichere Übergang konnte nicht abgeschlossen werden. Bitte starte FilaLog neu.';

  @override
  String get accountDeletionTitle => 'Konto löschen';

  @override
  String get accountDeletionHeading => 'FilaLog-Konto dauerhaft löschen';

  @override
  String get accountDeletionIrreversible => 'Dieser Vorgang kann nicht rückgängig gemacht werden.';

  @override
  String get accountDeletionDataTitle => 'Folgende Daten werden gelöscht';

  @override
  String get accountDeletionDataAccount => 'Dein FilaLog-Benutzerkonto';

  @override
  String get accountDeletionDataInventory => 'Dein gespeicherter Filamentbestand und deine Spulen';

  @override
  String get accountDeletionDataJobs => 'Deine gespeicherten Druckaufträge';

  @override
  String get accountDeletionRetention => 'Kauf- und Zahlungsdaten, zusammengefasste Nutzungsstatistiken sowie Nachweise zur Absicherung der Löschung können erhalten bleiben. Nicht zuordenbare ältere Gaststatistiken werden durch die Kontolöschung nicht automatisch entfernt.';

  @override
  String get accountDeletionPremiumTitle => 'Wichtiger Hinweis zu Premium';

  @override
  String get accountDeletionPremiumNotice => 'Durch die Löschung deines FilaLog-Kontos wird ein bestehendes Premium-Abonnement nicht automatisch gekündigt.\n\nWenn du weitere kostenpflichtige Verlängerungen vermeiden möchtest, musst du dein Abonnement eigenständig beim jeweiligen Anbieter kündigen:\n\n• Google-Play-Abonnement: über die Abonnementverwaltung im Google Play Store.\n• Paddle-Abonnement: über die Abonnementverwaltung von Paddle.\n\nOhne separate Kündigung kann sich dein Abonnement weiterhin kostenpflichtig verlängern. Wir empfehlen dir, dein Abonnement vor der Kontolöschung zu kündigen.';

  @override
  String get accountDeletionNoAccount => 'Kein angemeldetes Konto verfügbar.';

  @override
  String get accountDeletionCancel => 'Abbrechen';

  @override
  String get accountDeletionAuthTitle => 'Identität bestätigen';

  @override
  String get accountDeletionAuthDescription => 'Bestätige deine Identität, bevor du dein Konto löschst.';

  @override
  String get accountDeletionPassword => 'Passwort';

  @override
  String get accountDeletionPasswordMethod => 'E-Mail und Passwort';

  @override
  String get accountDeletionGoogleMethod => 'Mit Google bestätigen';

  @override
  String get accountDeletionNoMethod => 'Keine unterstützte Anmeldemethode verfügbar.';

  @override
  String get accountDeletionHandoff => 'Sicherer Übergang wird vorbereitet …';

  @override
  String get accountDeletionProcessing => 'Kontolöschung wird verarbeitet …';

  @override
  String get accountDeletionCompleted => 'Kontolöschung abgeschlossen.';

  @override
  String get accountDeletionRecovery => 'Wiederaufnahme eingeleitet.';

  @override
  String get accountDeletionConfirm => 'Ich habe die Hinweise gelesen und möchte mein Konto unwiderruflich löschen.';

  @override
  String get accountDeletionSubmit => 'Konto dauerhaft löschen';

  @override
  String get accountDeletionOpenFailed => 'Die Kontolöschungsseite konnte nicht geöffnet werden. Bitte versuche es erneut.';

  @override
  String get subscriptionCancellationLink => 'Abonnement kündigen';

  @override
  String get subscriptionCancellationOpenError => 'Die Kündigungsseite konnte nicht geöffnet werden. Öffne filalog.de/cancellation/ im Browser.';

  @override
  String get monitoringV2DashboardScreen => 'Dashboard';

  @override
  String get monitoringV2FilamentsScreen => 'Filamente';

  @override
  String get monitoringV2CalculatorScreen => 'Druckkostenrechner';

  @override
  String get monitoringV2HistoryScreen => 'Druckhistorie';

  @override
  String get monitoringV2StatisticsScreen => 'Statistik';

  @override
  String get monitoringV2SettingsScreen => 'Einstellungen';

  @override
  String get monitoringV2AppStartedEvent => 'App gestartet';

  @override
  String get monitoringV2AppResumedEvent => 'App fortgesetzt';

  @override
  String get monitoringV2GuestStartedEvent => 'Gastmodus gestartet';

  @override
  String get monitoringV2ScreenViewedEvent => 'Bereich geöffnet';

  @override
  String get monitoringV2RegistrationOpenedEvent => 'Registrierung geöffnet';

  @override
  String get monitoringV2RegistrationAttemptedEvent => 'Registrierung versucht';

  @override
  String get monitoringV2RegistrationCompletedEvent => 'Registrierung abgeschlossen';

  @override
  String get monitoringV2EmailVerifiedEvent => 'E-Mail bestätigt';

  @override
  String get monitoringV2LoginOpenedEvent => 'Anmeldung geöffnet';

  @override
  String get monitoringV2LoginCompletedEvent => 'Anmeldung abgeschlossen';

  @override
  String get monitoringV2FilamentAddedEvent => 'Filament hinzugefügt';

  @override
  String get monitoringV2FilamentUpdatedEvent => 'Filament bearbeitet';

  @override
  String get monitoringV2FilamentDeletedEvent => 'Filament gelöscht';

  @override
  String get monitoringV2SpoolAddedEvent => 'Spule hinzugefügt';

  @override
  String get monitoringV2SpoolDeletedEvent => 'Spule gelöscht';

  @override
  String get monitoringV2CalculationCompletedEvent => 'Berechnung durchgeführt';

  @override
  String get monitoringV2PrintJobSaveAttemptedEvent => 'Druckauftrag speichern versucht';

  @override
  String get monitoringV2PrintJobSavedEvent => 'Druckauftrag gespeichert';

  @override
  String get monitoringV2PrintJobSaveFailedEvent => 'Druckauftrag speichern fehlgeschlagen';

  @override
  String get monitoringV2PrintJobUpdatedEvent => 'Druckauftrag bearbeitet';

  @override
  String get monitoringV2PrintJobDeletedEvent => 'Druckauftrag gelöscht';

  @override
  String get monitoringV2TrialStartedEvent => 'Testphase gestartet';

  @override
  String get monitoringV2TrialExpiredEvent => 'Testphase abgelaufen';

  @override
  String get monitoringV2PremiumPageOpenedEvent => 'Premium-Seite geöffnet';

  @override
  String get monitoringV2PremiumPurchaseStartedEvent => 'Premium-Kauf gestartet';

  @override
  String get monitoringV2PremiumPurchaseCompletedEvent => 'Premium-Kauf abgeschlossen';

  @override
  String get monitoringV2Label0 => 'Noch keine Funktionsnutzung erfasst.';

  @override
  String get monitoringV2Label1 => 'Noch keine Aufrufe erfasst.';

  @override
  String get monitoringV2Label2 => 'Gesamt';

  @override
  String get monitoringV2Label3 => 'Web';

  @override
  String get monitoringV2Label4 => 'Android';

  @override
  String get monitoringV2Label5 => 'Bereich / Funktion';

  @override
  String get monitoringV2Label6 => 'Nur verwendete Funktionen anzeigen';

  @override
  String get monitoringV2Label7 => 'Alle Funktionen anzeigen';

  @override
  String get monitoringV2Label8 => 'FilaLog – Nutzungsstatistik';

  @override
  String get monitoringV2Label9 => 'Keine Statistikdaten verfügbar.';

  @override
  String get monitoringV2Label10 => 'Die Nutzungsstatistik ist noch deaktiviert.';

  @override
  String get monitoringV2Label11 => 'App-Nutzung und Gäste';

  @override
  String get monitoringV2Label12 => 'App-Starts heute';

  @override
  String get monitoringV2Label13 => 'App-Starts gesamt';

  @override
  String get monitoringV2Label14 => 'Gaststarts heute';

  @override
  String get monitoringV2Label15 => 'Gaststarts gesamt';

  @override
  String get monitoringV2Label16 => 'Erfasste Ereignisse gesamt';

  @override
  String get monitoringV2Label17 => 'Registrierte Konten';

  @override
  String get monitoringV2Label18 => 'Aktuell registrierte Konten';

  @override
  String get monitoringV2Label19 => 'Heute registrierte Konten';

  @override
  String get monitoringV2Label20 => 'Registriert in 7 Tagen';

  @override
  String get monitoringV2Label21 => 'Konten mit Filamenten';

  @override
  String get monitoringV2Label22 => 'Premium';

  @override
  String get monitoringV2Label23 => 'Aktive zahlende Kunden';

  @override
  String get monitoringV2Label24 => 'Aktive Monatsabos (Android)';

  @override
  String get monitoringV2Label25 => 'Aktive Jahresabos (Android)';

  @override
  String get monitoringV2Label26 => 'Aktive Paddle-Abos';

  @override
  String get monitoringV2Label27 => 'Premium ohne bestätigten Zahlungsstatus';

  @override
  String get monitoringV2Label28 => 'Erfasste Käufe';

  @override
  String get monitoringV2Label29 => 'Web-Käufe';

  @override
  String get monitoringV2Label30 => 'Android-Käufe';

  @override
  String get monitoringV2Label31 => 'Web-Kaufbetrag';

  @override
  String get monitoringV2Label32 => 'Android-Kaufbetrag';

  @override
  String get monitoringV2Label33 => 'Plattformnutzung';

  @override
  String get monitoringV2Label34 => 'Ereignisse Web';

  @override
  String get monitoringV2Label35 => 'Ereignisse Android';

  @override
  String get monitoringV2Label36 => 'Aufrufe der App-Bereiche';

  @override
  String get monitoringV2Label37 => 'Funktionsnutzung';

  @override
  String get monitoringV2Note0 => 'Konten: Firebase Authentication. Bestände und Premium: Firestore. Nutzungsereignisse: seit Freigabe des Monitorings. Tagesgrenzen: UTC.';

  @override
  String get monitoringV2Note1 => 'Gaststarts und App-Starts sind Vorgänge, keine Anzahl unterschiedlicher Personen.';

  @override
  String get monitoringV2Note2 => 'Gelöschte Konten sind nicht enthalten. Die Zahl der Konten mit Filamenten bezieht sich auf vorhandene App-Datensätze.';

  @override
  String get monitoringV2Note3 => 'Paddle-Beträge enthalten erfasste Live-Zahlungen und Verlängerungen abzüglich erfasster Rückerstattungen. Google-Play-Beträge sind Schätzwerte auf Basis erfasster Käufe und hinterlegter Preise. Die Beträge sind weder vollständige Umsätze noch Auszahlungen.';

  @override
  String get monitoringV2Note4 => 'Gezählt werden Ereignisse, nicht unterschiedliche Nutzer. Weitere Plattformen können in der Gesamtzahl enthalten sein.';

  @override
  String get monitoringV2ResumesToday => 'App-Wiederaufnahmen heute';

  @override
  String get monitoringV2ResumesTotal => 'App-Wiederaufnahmen gesamt';

  @override
  String get monitoringV2PremiumTotal => 'Aktive Premium-Konten gesamt';

  @override
  String get monitoringV2Error0 => 'Bitte mit dem Administratorkonto anmelden.';

  @override
  String get monitoringV2Error1 => 'Die Statistikdaten konnten nicht gelesen werden.';

  @override
  String get monitoringV2Error2 => 'Kein Zugriff auf die Administratorstatistik.';

  @override
  String get monitoringV2Error3 => 'Die Statistikfunktion ist noch nicht bereitgestellt.';

  @override
  String get monitoringV2Error4 => 'Das Monitoring ist derzeit nicht freigeschaltet.';

  @override
  String get monitoringV2Error5 => 'Die Statistik ist derzeit nicht erreichbar.';

  @override
  String get monitoringV2Refresh => 'Aktualisieren';
}
