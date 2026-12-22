import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_platforms_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host({
  bool enabled = true,
  int? total = 100,
  int? web = 25,
  int? android = 65,
  int? unclassified = 10,
}) {
  final overview = MonitoringOverview.fromResponse({
    'version': 2,
    'enabled': enabled,
    'timezone': 'UTC',
    'scope': 'aggregate_events_only',
    'usage': {'totalEvents': total},
    'platforms': {
      'web': {
        'usage': {'totalEvents': web},
      },
      'android': {
        'usage': {'totalEvents': android},
      },
    },
    'unclassifiedEvents': unclassified,
  });
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: MonitoringPlatformsSection(
          overview: overview,
          title: 'Plattformen',
          description: 'Ereignisse',
          platformLabels: const {'web': 'Web', 'android': 'Android'},
          unclassifiedLabel: 'Nicht zugeordnet',
          unavailableLabel: 'Nicht verfügbar',
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows counts and shares of total events', (tester) async {
    await tester.pumpWidget(host());
    for (final value in ['25', '65', '10', '25,0 %', '65,0 %', '10,0 %']) {
      expect(find.text(value), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
  testWidgets('zero denominator and missing counts do not invent shares', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(total: 0, web: 0, android: null, unclassified: 0),
    );
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('Nicht verfügbar'), findsWidgets);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
  testWidgets('inconsistent totals suppress shares', (tester) async {
    await tester.pumpWidget(host(total: 20));
    expect(find.text('25'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
  testWidgets('disabled monitoring hides platform section', (tester) async {
    await tester.pumpWidget(host(enabled: false));
    expect(find.text('Plattformen'), findsNothing);
  });
}
