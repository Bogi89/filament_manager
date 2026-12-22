import 'package:filament_manager_v2/admin/widgets/common/monitoring_metric_card.dart';
import 'package:filament_manager_v2/admin/widgets/common/monitoring_metric_grid.dart';
import 'package:filament_manager_v2/admin/widgets/common/monitoring_section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(
  Widget child, {
  double width = 300,
  bool dark = false,
  double scale = 1,
}) {
  return MaterialApp(
    theme: dark ? ThemeData.dark() : ThemeData.light(),
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    ),
  );
}

MonitoringMetricCard metric(String label, String? value) =>
    MonitoringMetricCard(
      label: label,
      value: value,
      unavailableLabel: 'Nicht verfügbar',
    );

void main() {
  testWidgets('zero and unavailable remain distinct', (tester) async {
    await tester.pumpWidget(
      host(
        MonitoringMetricGrid(children: [metric('A', '0'), metric('B', null)]),
      ),
    );
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Nicht verfügbar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow grid stacks cards', (tester) async {
    await tester.pumpWidget(
      host(
        MonitoringMetricGrid(children: [metric('A', '1'), metric('B', '2')]),
      ),
    );
    final cards = find.byType(MonitoringMetricCard);
    expect(
      tester.getTopLeft(cards.at(0)).dx,
      tester.getTopLeft(cards.at(1)).dx,
    );
    expect(
      tester.getTopLeft(cards.at(1)).dy,
      greaterThan(tester.getBottomLeft(cards.at(0)).dy),
    );
  });

  testWidgets('wide grid places cards side by side', (tester) async {
    await tester.pumpWidget(
      host(
        MonitoringMetricGrid(children: [metric('A', '1'), metric('B', '2')]),
        width: 700,
      ),
    );
    final cards = find.byType(MonitoringMetricCard);
    expect(
      tester.getTopLeft(cards.at(0)).dy,
      tester.getTopLeft(cards.at(1)).dy,
    );
    expect(
      tester.getTopLeft(cards.at(1)).dx,
      greaterThan(tester.getTopRight(cards.at(0)).dx),
    );
  });

  testWidgets('section renders title description and content', (tester) async {
    await tester.pumpWidget(
      host(
        MonitoringSectionCard(
          title: 'Statistik',
          description: 'Nur aggregierte Daten',
          child: metric('Konten', '4'),
        ),
      ),
    );
    expect(find.text('Statistik'), findsOneWidget);
    expect(find.text('Nur aggregierte Daten'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('dark theme and large text fit narrow layout', (tester) async {
    await tester.pumpWidget(
      host(
        MonitoringSectionCard(
          title: 'Premium und Abonnements',
          child: MonitoringMetricGrid(
            children: [
              metric('Nicht eindeutig klassifizierte Abonnements', null),
            ],
          ),
        ),
        width: 240,
        dark: true,
        scale: 2,
      ),
    );
    expect(find.text('Nicht verfügbar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
