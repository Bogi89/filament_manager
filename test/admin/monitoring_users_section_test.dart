import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_users_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host({
  bool enabled = true,
  Map<String, Object?>? accounts,
  Map<String, Object?>? guests,
}) {
  final overview = MonitoringOverview.fromResponse({
    'version': 2,
    'enabled': enabled,
    'timezone': 'UTC',
    'scope': 'aggregate_events_only',
    'accounts': accounts,
    'guests': guests,
  });
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: MonitoringUsersSection(
          overview: overview,
          title: 'Nutzerübersicht',
          accountsLabel: 'Registrierte Konten',
          registrationsLabel: 'Registrierungen heute (UTC)',
          guestTodayLabel: 'Gaststarts heute (UTC)',
          guestTotalLabel: 'Gaststarts gesamt',
          guestDescription:
              'Gaststarts sind Ereignisse, keine eindeutigen Nutzer.',
          unavailableLabel: 'Nicht verfügbar',
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows aggregate account and guest metrics', (tester) async {
    await tester.pumpWidget(
      host(
        accounts: {'total': 24, 'newToday': 2},
        guests: {'startsToday': 18, 'startsTotal': 186},
      ),
    );
    for (final value in [
      '24',
      '2',
      '18',
      '186',
      'Gaststarts sind Ereignisse, keine eindeutigen Nutzer.',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
  testWidgets('distinguishes missing metrics from zero', (tester) async {
    await tester.pumpWidget(
      host(accounts: {'total': 0}, guests: {'startsToday': -1}),
    );
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Nicht verfügbar'), findsNWidgets(3));
  });
  testWidgets('disabled overview hides all metrics', (tester) async {
    await tester.pumpWidget(host(enabled: false, accounts: {'total': 24}));
    expect(find.text('Nutzerübersicht'), findsNothing);
    expect(find.text('24'), findsNothing);
  });
}
