import 'package:flutter/material.dart';

/// Read-only presentation of Monitoring 2.0.
/// Missing values are not interpreted as zero.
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
    'print_job_save_attempted': 'Druckjob speichern versucht',
    'print_job_saved': 'Druckjob gespeichert',
    'print_job_save_failed': 'Druckjob speichern fehlgeschlagen',
    'print_job_updated': 'Druckjob bearbeitet',
    'print_job_deleted': 'Druckjob gelöscht',
    'trial_started': 'Testphase gestartet (erfasst)',
    'trial_expired': 'Testphase abgelaufen',
    'premium_page_opened': 'Premium-Seite geöffnet',
    'premium_purchase_started': 'Premium-Kauf gestartet',
    'premium_purchase_completed': 'Premium-Kauf abgeschlossen',
  };

  Map<String, dynamic> _map(dynamic value) {
    if (value is Map) {
      return value.map<String, dynamic>(
        (dynamic key, dynamic item) =>
            MapEntry<String, dynamic>(key.toString(), item),
      );
    }
    return <String, dynamic>{};
  }

  String _count(dynamic value) {
    if (value is num && value.isFinite) {
      return value.toInt().toString();
    }
    return '–';
  }

  Widget _heading(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _metricCard(BuildContext context, String label, dynamic value) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(
            _count(value),
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _metrics(BuildContext context, List<(String, dynamic)> values) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final columns = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth >= 540
            ? 3
            : constraints.maxWidth >= 340
            ? 2
            : 1;
        const spacing = 10.0;
        final width =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final item in values)
              SizedBox(
                width: width,
                child: _metricCard(context, item.$1, item.$2),
              ),
          ],
        );
      },
    );
  }

  /// On narrow screens, show each entry as a compact four-field card.
  /// Desktop uses the complete comparison table.
  Widget _comparison(
    BuildContext context,
    Map<String, dynamic> total,
    Map<String, dynamic> web,
    Map<String, dynamic> android,
    Map<String, String> labels, {
    bool functions = false,
  }) {
    final keys = <String>[...labels.keys];
    if (functions) {
      for (final key in total.keys) {
        if (!keys.contains(key) && key != 'screen_viewed') {
          keys.add(key);
        }
      }
    }

    final visibleKeys = functions && !_showAllFunctions
        ? keys.where((key) {
            final count = total[key];
            return count is num && count > 0;
          }).toList()
        : keys;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (visibleKeys.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              functions
                  ? 'Noch keine Funktionsereignisse erfasst.'
                  : 'Noch keine Aufrufe erfasst.',
            ),
          )
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              if (constraints.maxWidth < 600) {
                final scheme = Theme.of(context).colorScheme;
                return Column(
                  children: <Widget>[
                    for (final key in visibleKeys)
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
                              Text(
                                labels[key] ?? key,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: <Widget>[
                                  _compactValue(context, 'Gesamt', total[key]),
                                  _compactValue(context, 'Web', web[key]),
                                  _compactValue(
                                    context,
                                    'Android',
                                    android[key],
                                  ),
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
                    for (final key in visibleKeys)
                      DataRow(
                        cells: <DataCell>[
                          DataCell(Text(labels[key] ?? key)),
                          DataCell(Text(_count(total[key]))),
                          DataCell(Text(_count(web[key]))),
                          DataCell(Text(_count(android[key]))),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        if (functions)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                setState(() => _showAllFunctions = !_showAllFunctions);
              },
              icon: Icon(
                _showAllFunctions ? Icons.expand_less : Icons.expand_more,
              ),
              label: Text(
                _showAllFunctions
                    ? 'Nur verwendete Funktionen anzeigen'
                    : 'Alle Funktionen anzeigen',
              ),
            ),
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
          Text(_count(value), style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Text(_count(value), style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }

  Widget _retention(BuildContext context, String label, dynamic raw) {
    final value = _map(raw);
    final percent = value['ratePercent'];
    final rate = percent is num && percent.isFinite
        ? '${percent.toStringAsFixed(1).replaceAll('.', ',')} %'
        : '–';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        '$label: $rate '
        '(${_count(value['returnedUsers'])}/'
        '${_count(value['eligibleUsers'])})',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  Widget _technicalDetails(
    BuildContext context,
    Map<String, dynamic> overview,
    Map<String, dynamic> users,
    Map<String, dynamic> guests,
    Map<String, dynamic> platforms,
  ) {
    final retention = _map(overview['retention']);
    final usage = _map(overview['usage']);
    return ExpansionTile(
      title: const Text('Weitere technische Auswertungen'),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _detailRow(
          context,
          'Registrierte Nutzer seit V2 erfasst',
          users['totalTracked'],
        ),
        _detailRow(
          context,
          'Neue registrierte V2-Nutzer heute',
          users['newToday'],
        ),
        _detailRow(
          context,
          'Registrierte Nutzer aktiv in 7 Tagen',
          users['active7Days'],
        ),
        _detailRow(
          context,
          'Registrierte Nutzer aktiv in 30 Tagen',
          users['active30Days'],
        ),
        _detailRow(
          context,
          'Wiederkehrende registrierte Nutzer',
          users['returning'],
        ),
        _detailRow(context, 'Gäste aktiv in 7 Tagen', guests['active7Days']),
        _detailRow(context, 'Gäste aktiv in 30 Tagen', guests['active30Days']),
        _detailRow(
          context,
          'Gast-zu-Konto-Umwandlungen (V2)',
          guests['convertedToRegistered'],
        ),
        _detailRow(context, 'Ereignisse gesamt', usage['totalEvents']),
        _detailRow(
          context,
          'Ereignisse ohne Plattform',
          overview['unclassifiedEvents'],
        ),
        const SizedBox(height: 12),
        Text(
          'Rückkehr nach Registrierung (V2)',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        _retention(context, 'Nach 1 Tag', retention['day1']),
        _retention(context, 'Nach 7 Tagen', retention['day7']),
        _retention(context, 'Nach 30 Tagen', retention['day30']),
        const SizedBox(height: 12),
        for (final platform in <String>[
          'web',
          'android',
          'ios',
          'windows',
          'macos',
          'linux',
          'fuchsia',
        ])
          if (platforms.containsKey(platform))
            ExpansionTile(
              title: Text('Plattform: $platform'),
              children: <Widget>[
                _detailRow(
                  context,
                  'Seit V2 erfasste Nutzer',
                  _map(_map(platforms[platform])['users'])['totalTracked'],
                ),
                _detailRow(
                  context,
                  'Heute aktiv',
                  _map(_map(platforms[platform])['users'])['activeToday'],
                ),
                _detailRow(
                  context,
                  'Ereignisse',
                  _map(_map(platforms[platform])['usage'])['totalEvents'],
                ),
              ],
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final overview = widget.data;
    final enabled = overview?['enabled'] == true;
    final accounts = _map(overview?['accounts']);
    final guests = _map(overview?['guests']);
    final users = _map(overview?['users']);
    final operational = _map(overview?['operational']);
    final operationalGuests = _map(operational['guests']);
    final registered = _map(operational['registered']);
    final premium = _map(operational['premium']);
    final platforms = _map(overview?['platforms']);
    final usage = _map(overview?['usage']);
    final webUsage = _map(_map(platforms['web'])['usage']);
    final androidUsage = _map(_map(platforms['android'])['usage']);
    final webUsers = _map(_map(platforms['web'])['users']);
    final androidUsers = _map(_map(platforms['android'])['users']);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Monitoring 2.0',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (widget.error != null)
              Text(
                widget.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              )
            else if (overview == null)
              const Text('Keine Monitoring-2.0-Daten verfügbar.')
            else if (!enabled)
              const Text('Monitoring 2.0 ist deaktiviert.')
            else ...<Widget>[
              Text(
                'Konten: Firebase Auth. Bestände: Firestore. '
                'Aktivität: Monitoring 2.0 seit Aktivierung. '
                'Tagesgrenzen: UTC.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _heading(context, 'Gäste'),
              _metrics(context, <(String, dynamic)>[
                ('Gast-Installationen gesamt', operationalGuests['total']),
                ('Neue Gäste heute (seit V2)', guests['newToday']),
                ('Aktive Gäste heute (seit V2)', guests['activeToday']),
                (
                  'Gäste mit Filamentbestand',
                  operationalGuests['withFilaments'],
                ),
              ]),
              _heading(context, 'Registrierte Nutzer'),
              _metrics(context, <(String, dynamic)>[
                ('Registrierte Konten gesamt', accounts['total']),
                ('Neue Konten heute', accounts['newToday']),
                (
                  'Registrierte Nutzer mit Filamentbestand',
                  registered['withFilaments'],
                ),
                (
                  'Aktive registrierte Nutzer heute (seit V2)',
                  users['activeToday'],
                ),
              ]),
              _heading(context, 'Premium und Testphasen'),
              _metrics(context, <(String, dynamic)>[
                (
                  'Zahlende Nutzer (aktiver, bestätigter Status)',
                  premium['activePaid'],
                ),
                (
                  'Gestartete Testphasen (seit V2)',
                  _map(usage['events'])['trial_started'],
                ),
                (
                  'Premium aktiv, Status nicht bestätigt',
                  premium['activeManualOrUnverified'],
                ),
              ]),
              _heading(context, 'Plattformnutzung seit Monitoring 2.0'),
              _metrics(context, <(String, dynamic)>[
                ('Erfasste Nutzer Web', webUsers['totalTracked']),
                ('Erfasste Nutzer Android', androidUsers['totalTracked']),
                ('Heute aktiv Web', webUsers['activeToday']),
                ('Heute aktiv Android', androidUsers['activeToday']),
              ]),
              Text(
                'Eine Person kann Web und Android verwenden. '
                'Plattformzahlen dürfen deshalb nicht addiert werden.',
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
              const SizedBox(height: 6),
              Text(
                'Gezählt werden Aufrufe, nicht unterschiedliche Nutzer. '
                'Gesamt kann weitere Plattformen enthalten.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _heading(context, 'Funktionsnutzung'),
              _comparison(
                context,
                _map(usage['events']),
                _map(webUsage['events']),
                _map(androidUsage['events']),
                _events,
                functions: true,
              ),
              const SizedBox(height: 12),
              _technicalDetails(context, overview, users, guests, platforms),
              const SizedBox(height: 8),
              Text(
                'Hinweis: Gast-Installationen beruhen auf vorhandenen '
                'guestAnalytics-Datensätzen, einschließlich bereits '
                'übertragener Gäste. Anonyme Admin-Gasttests lassen '
                'sich ohne verlässliche Zuordnung nicht ausschließen. '
                'Fehlende Werte werden als „–“ dargestellt.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
