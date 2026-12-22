import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:filament_manager_v2/admin/models/monitoring_usage.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_functions_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host({
  bool enabled = true,
  bool missingUsage = false,
  bool platformBreakdown = false,
}) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: MonitoringFunctionsSection(
        overview: MonitoringOverview.fromResponse({
          'version': 2,
          'enabled': enabled,
          'timezone': 'UTC',
          'scope': 'aggregate_events_only',
          if (!missingUsage)
            'usage': {
              'events': {
                'screen_viewed': 12,
                'app_started': 0,
                'app_resumed': -1,
                'secret': 999,
              },
              'screenViews': {'dashboard': 8, 'secret': 999},
            },
          'platforms': {
            'web': {
              'usage': {'events': {}, 'screenViews': {}},
            },
            'android': {
              'usage': {
                'events': {'app_started': -1},
              },
            },
          },
        }),
        platformBreakdown: platformBreakdown,
        title: 'Funktionen',
        description: 'Ereignisse',
        groupLabels: const {'screens': 'Seiten', 'lifecycle': 'App-Nutzung'},
        eventLabels: const {
          'screen_viewed': 'Alle Seitenaufrufe',
          'app_started': 'Starts',
          'app_resumed': 'Resumes',
        },
        screenLabels: const {'dashboard': 'Dashboard'},
        unavailableLabel: 'Nicht verfügbar',
      ),
    ),
  ),
);

void main() {
  test('groups cover every allowed event exactly once', () {
    final keys = [
      'screen_viewed',
      ...monitoringFunctionGroups.values.expand((events) => events),
    ];
    expect(keys.toSet(), monitoringEvents);
    expect(keys.length, monitoringEvents.length);
  });
  testWidgets(
    'shows aggregate and individual screen counts without unknown keys',
    (tester) async {
      await tester.pumpWidget(host());
      await tester.tap(find.text('Seiten'));
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('secret'), findsNothing);
      expect(find.text('999'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('distinguishes zero from missing or invalid event counts', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.tap(find.text('App-Nutzung'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('Nicht verfügbar'), findsOneWidget);
  });
  testWidgets('missing screen counters in an available map are zero', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.tap(find.text('Seiten'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsNWidgets(5));
    expect(find.text('Nicht verfügbar'), findsNothing);
  });
  testWidgets('missing entire usage remains unavailable', (tester) async {
    await tester.pumpWidget(host(missingUsage: true));
    await tester.tap(find.text('App-Nutzung'));
    await tester.pumpAndSettle();
    expect(find.text('Nicht verfügbar'), findsNWidgets(3));
    expect(find.text('0'), findsNothing);
  });
  testWidgets('platform counters distinguish missing maps and invalid values', (
    tester,
  ) async {
    await tester.pumpWidget(host(platformBreakdown: true));
    await tester.tap(find.text('App-Nutzung'));
    await tester.pumpAndSettle();
    expect(find.text('Web: 0'), findsNWidgets(3));
    expect(find.text('Android: Nicht verfügbar'), findsOneWidget);
    expect(find.text('Android: 0'), findsNWidgets(2));
    await tester.tap(find.text('App-Nutzung'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seiten'));
    await tester.pumpAndSettle();
    expect(find.text('Android: Nicht verfügbar'), findsWidgets);
    expect(find.text('Web: 0'), findsWidgets);
  });
  testWidgets('disabled monitoring hides function statistics', (tester) async {
    await tester.pumpWidget(host(enabled: false));
    expect(find.text('Funktionen'), findsNothing);
    expect(find.byType(ExpansionTile), findsNothing);
  });
}
