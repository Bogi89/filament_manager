import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_inventory_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host({bool enabled = true, Map<String, Object?>? inventory}) {
  final overview = MonitoringOverview.fromResponse({
    'version': 2,
    'enabled': enabled,
    'timezone': 'UTC',
    'scope': 'aggregate_events_only',
    'operational': {'inventory': inventory},
  });
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: MonitoringInventorySection(
          overview: overview,
          title: 'Bestandsstatistik',
          filamentsLabel: 'Filamente',
          spoolsLabel: 'Spulen inklusive leerer Spulen',
          jobsLabel: 'Druckjobs',
          scopeDescription: 'Gültige Cloud-Bestände ohne lokale Gastbestände.',
          unavailableLabel: 'Nicht verfügbar',
          incompleteLabel:
              'Bestandskennzahlen fehlen teilweise oder vollständig.',
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows aggregate inventory and scope', (tester) async {
    await tester.pumpWidget(
      host(inventory: {'filaments': 24, 'spools': 38, 'printJobs': 12}),
    );
    for (final value in [
      '24',
      '38',
      '12',
      'Gültige Cloud-Bestände ohne lokale Gastbestände.',
      'Spulen inklusive leerer Spulen',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(
      find.text('Bestandskennzahlen fehlen teilweise oder vollständig.'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('zero differs from missing or invalid counts', (tester) async {
    await tester.pumpWidget(host(inventory: {'filaments': 0, 'spools': -1}));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Nicht verfügbar'), findsNWidgets(2));
    expect(
      find.text('Bestandskennzahlen fehlen teilweise oder vollständig.'),
      findsOneWidget,
    );
  });
  testWidgets('missing inventory does not invent zero counts', (tester) async {
    await tester.pumpWidget(host());
    expect(find.text('Nicht verfügbar'), findsNWidgets(3));
    expect(find.text('0'), findsNothing);
    expect(
      find.text('Bestandskennzahlen fehlen teilweise oder vollständig.'),
      findsOneWidget,
    );
  });
  testWidgets('disabled monitoring hides inventory', (tester) async {
    await tester.pumpWidget(host(enabled: false, inventory: {'filaments': 24}));
    expect(find.text('Bestandsstatistik'), findsNothing);
    expect(find.text('24'), findsNothing);
  });
}
