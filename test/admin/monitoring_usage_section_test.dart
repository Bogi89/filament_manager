import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_usage_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host({bool enabled = true}) {
  final overview = MonitoringOverview.fromResponse({
    'version': 2,
    'enabled': enabled,
    'timezone': 'UTC',
    'scope': 'aggregate_events_only',
    'periods': {
      'today': {
        'from': '2026-12-15',
        'to': '2026-12-15',
        'observedDays': 1,
        'events': {'app_started': 3},
      },
      'last7Days': {
        'from': '2026-12-09',
        'to': '2026-12-15',
        'observedDays': 1,
        'events': {'app_started': 3},
      },
      'yesterday': {
        'from': '2026-12-14',
        'to': '2026-12-14',
        'observedDays': 0,
        'events': {},
      },
    },
    'dailySeries': [
      {
        'date': '2026-12-15',
        'events': {'app_started': 3},
      },
    ],
  });
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: MonitoringUsageSection(
          overview: overview,
          title: 'Nutzung',
          periodLabels: const ['Heute', 'Gestern', '7 Tage', '30 Tage'],
          startsLabel: 'Starts',
          resumesLabel: 'Resumes',
          observedDaysLabel: 'Erfasste Tage',
          unavailableLabel: 'Nicht verfügbar',
          description: 'UTC',
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('period selection uses existing data', (tester) async {
    await tester.pumpWidget(host());
    await tester.tap(find.text('Heute'));
    await tester.pumpAndSettle();
    expect(find.text('Starts: 3'), findsOneWidget);
    expect(find.text('Resumes: 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('unobserved day is not zero usage', (tester) async {
    await tester.pumpWidget(host());
    await tester.tap(find.text('Gestern'));
    await tester.pumpAndSettle();
    expect(find.text('Starts: Nicht verfügbar'), findsOneWidget);
    expect(find.text('Resumes: Nicht verfügbar'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
  testWidgets('disabled monitoring hides usage', (tester) async {
    await tester.pumpWidget(host(enabled: false));
    expect(find.text('Nutzung'), findsNothing);
  });
}
