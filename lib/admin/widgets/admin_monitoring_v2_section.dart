import 'package:flutter/material.dart';

/// Read-only overview of aggregate events and verified operational totals.
/// Missing values are displayed as unavailable, never silently as zero.
class AdminMonitoringV2Section extends StatefulWidget {
  const AdminMonitoringV2Section({super.key, this.data, this.error});

  final Map<String, dynamic>? data;
  final String? error;

  @override
  State<AdminMonitoringV2Section> createState() =>
      _AdminMonitoringV2SectionState();
}

class _AdminMonitoringV2SectionState extends State<AdminMonitoringV2Section> {
  bool _showAllFunctions = false;

  static const Map<String, String> _screens = <String, String>{
    'dashboard': 'Dashboard',
    'filaments': 'Filamente',
    'calculator': 'Druckkostenrechner',
    'history': 'Druckhistorie',
    'statistics': 'Statistik',
    'settings': 'Einstellungen',
  };

  static const Map<String, String> _events = <String, String>{
    'app_started': 'App gestartet',
    'app_resumed': 'App fortgesetzt',
    'guest_started': 'Gastmodus gestartet',
    'screen_viewed': 'Bereich geöffnet',
    'registration_opened': 'Registrierung geöffnet',
    'registration_attempted': 'Registrierung versucht',
    'registration_completed': 'Registrierung abgeschlossen',
    'email_verified': 'E-Mail bestätigt',
    'login_opened': 'Anmeldung geöffnet',
    'login_completed': 'Anmeldung abgeschlossen',
    'filament_added': 'Filament hinzugefügt',
    'filament_updated': 'Filament bearbeitet',
    'filament_deleted': 'Filament gelöscht',
    'spool_added': 'Spule hinzugefügt',
    'spool_deleted': 'Spule gelöscht',
    'calculation_completed': 'Berechnung durchgeführt',
    'print_job_save_attempted': 'Druckauftrag speichern versucht',
    'print_job_saved': 'Druckauftrag gespeichert',
    'print_job_save_failed': 'Druckauftrag speichern fehlgeschlagen',
    'print_job_updated': 'Druckauftrag bearbeitet',
    'print_job_deleted': 'Druckauftrag gelöscht',
    'trial_started': 'Testphase gestartet',
    'trial_expired': 'Testphase abgelaufen',
    'premium_page_opened': 'Premium-Seite geöffnet',
    'premium_purchase_started': 'Premium-Kauf gestartet',
    'premium_purchase_completed': 'Premium-Kauf abgeschlossen',
  };

  Map<String, dynamic> _map(dynamic value) {
    if (value is! Map) return <String, dynamic>{};
    return value.map<String, dynamic>(
      (dynamic key, dynamic item) => MapEntry<String, dynamic>(
        key.toString(), item,
      ),
    );
  }

  String _number(dynamic value) {
    if (value is num && value.isFinite && value >= 0) {
      return value.toInt().toString();
    }
    return '–';
  }

  String _euros(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) return '–';
    return '${(value / 100).toStringAsFixed(2).replaceAll('.', ',')} €';
  }

  Widget _heading(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _metrics(BuildContext context, List<(String, String)> values) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth >= 540
                ? 3
                : constraints.maxWidth >= 340
                    ? 2
                    : 1;
        const double spacing = 10;
        final double width =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;
        final scheme = Theme.of(context).colorScheme;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final (label, value) in values)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.outlineVariant),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(label, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Text(
                        value,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _comparison(
    BuildContext context,
    Map<String, dynamic> total,
    Map<String, dynamic> web,
    Map<String, dynamic> android,
    Map<String, String> labels, {
    bool functions = false,
  }) {
    // Only known, translated event names are shown. Never expose raw keys.
    final keys = labels.keys.where((String key) {
      if (!functions || _showAllFunctions) return true;
      return total[key] is num && (total[key] as num) > 0;
    }).toList();

    if (keys.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(functions
            ? 'Noch keine Funktionsnutzung erfasst.'
            : 'Noch keine Aufrufe erfasst.'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth < 600) {
              final scheme = Theme.of(context).colorScheme;
              return Column(
                children: <Widget>[
                  for (final key in keys)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: scheme.outlineVariant),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(labels[key]!,
                                style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 10),
                            Row(
                              children: <Widget>[
                                _compactValue(context, 'Gesamt', total[key]),
                                _compactValue(context, 'Web', web[key]),
                                _compactValue(context, 'Android', android[key]),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 22,
                columns: const <DataColumn>[
                  DataColumn(label: Text('Bereich / Funktion')),
                  DataColumn(label: Text('Gesamt'), numeric: true),
                  DataColumn(label: Text('Web'), numeric: true),
                  DataColumn(label: Text('Android'), numeric: true),
                ],
                rows: <DataRow>[
                  for (final key in keys)
                    DataRow(cells: <DataCell>[
                      DataCell(Text(labels[key]!)),
                      DataCell(Text(_number(total[key]))),
                      DataCell(Text(_number(web[key]))),
                      DataCell(Text(_number(android[key]))),
                    ]),
                ],
              ),
            );
          },
        ),
        if (functions)
          TextButton.icon(
            onPressed: () => setState(() {
              _showAllFunctions = !_showAllFunctions;
            }),
            icon: Icon(_showAllFunctions ? Icons.expand_less : Icons.expand_more),
            label: Text(_showAllFunctions
                ? 'Nur verwendete Funktionen anzeigen'
                : 'Alle Funktionen anzeigen'),
          ),
      ],
    );
  }

  Widget _compactValue(BuildContext context, String label, dynamic value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 3),
          Text(_number(value), style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overview = widget.data;
    final accounts = _map(overview?['accounts']);
    final guests = _map(overview?['guests']);
    final usage = _map(overview?['usage']);
    final events = _map(usage['events']);
    final platforms = _map(overview?['platforms']);
    final webUsage = _map(_map(platforms['web'])['usage']);
    final androidUsage = _map(_map(platforms['android'])['usage']);
    final operational = _map(overview?['operational']);
    final registered = _map(operational['registered']);
    final premium = _map(operational['premium']);
    final purchases = _map(operational['purchases']);
    final paddlePurchases = _map(purchases['paddleLive']);
    final googlePurchases = _map(purchases['googlePlay']);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('FilaLog – Nutzungsstatistik',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (widget.error != null)
              Text(widget.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error))
            else if (overview == null)
              const Text('Keine Statistikdaten verfügbar.')
            else if (overview['enabled'] != true)
              const Text('Die Nutzungsstatistik ist noch deaktiviert.')
            else ...<Widget>[
              Text(
                'Konten: Firebase Authentication. Bestände und Premium: '
                'Firestore. Nutzungsereignisse: seit Freigabe des Monitorings. '
                'Tagesgrenzen: UTC.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _heading(context, 'App-Nutzung und Gäste'),
              _metrics(context, <(String, String)>[
                ('App-Starts heute', _number(usage['appStartsToday'])),
                ('App-Starts gesamt', _number(events['app_started'])),
                ('Gaststarts heute', _number(guests['startsToday'])),
                ('Gaststarts gesamt', _number(guests['startsTotal'])),
                ('Erfasste Ereignisse gesamt', _number(usage['totalEvents'])),
              ]),
              const SizedBox(height: 6),
              Text(
                'Gaststarts und App-Starts sind Vorgänge, keine Anzahl '
                'unterschiedlicher Personen.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _heading(context, 'Registrierte Konten'),
              _metrics(context, <(String, String)>[
                ('Aktuell registrierte Konten', _number(accounts['total'])),
                ('Heute registrierte Konten', _number(accounts['newToday'])),
                ('Registriert in 7 Tagen', _number(accounts['newLast7Days'])),
                ('Konten mit Filamenten', _number(registered['withFilaments'])),
              ]),
              Text(
                'Gelöschte Konten sind nicht enthalten. Die Zahl der Konten '
                'mit Filamenten bezieht sich auf vorhandene App-Datensätze.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _heading(context, 'Premium'),
              _metrics(context, <(String, String)>[
                ('Aktive zahlende Kunden', _number(premium['activePaid'])),
                ('Aktive Monatsabos (Android)',
                    _number(premium['googlePlayMonthlyActive'])),
                ('Aktive Jahresabos (Android)',
                    _number(premium['googlePlayYearlyActive'])),
                ('Aktive Paddle-Abos', _number(premium['paddleLiveActive'])),
                ('Premium ohne bestätigten Zahlungsstatus',
                    _number(premium['activeManualOrUnverified'])),
              ]),
              _heading(context, 'Erfasste Käufe'),
              _metrics(context, <(String, String)>[
                ('Web-Käufe', _number(paddlePurchases['count'])),
                ('Android-Käufe', _number(googlePurchases['count'])),
                ('Web-Kaufbetrag', _euros(paddlePurchases['amountCents'])),
                ('Android-Kaufbetrag', _euros(googlePurchases['amountCents'])),
              ]),
              Text(
                'Kaufbeträge sind die in der Kaufstatistik erfassten '
                'Ersttransaktionen in Euro. Sie sind kein vollständiger '
                'Gesamtumsatz einschließlich Verlängerungen.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _heading(context, 'Plattformnutzung'),
              _metrics(context, <(String, String)>[
                ('Ereignisse Web', _number(webUsage['totalEvents'])),
                ('Ereignisse Android', _number(androidUsage['totalEvents'])),
              ]),
              Text(
                'Gezählt werden Ereignisse, nicht unterschiedliche Nutzer. '
                'Weitere Plattformen können in der Gesamtzahl enthalten sein.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _heading(context, 'Aufrufe der App-Bereiche'),
              _comparison(
                context,
                _map(usage['screenViews']),
                _map(webUsage['screenViews']),
                _map(androidUsage['screenViews']),
                _screens,
              ),
              _heading(context, 'Funktionsnutzung'),
              _comparison(
                context,
                events,
                _map(webUsage['events']),
                _map(androidUsage['events']),
                _events,
                functions: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
