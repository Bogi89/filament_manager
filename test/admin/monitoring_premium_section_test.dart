import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:filament_manager_v2/admin/widgets/common/monitoring_metric_card.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_premium_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Map<String, Object?>? premium, {bool enabled = true}) =>
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: MonitoringPremiumSection(
            overview: MonitoringOverview.fromResponse({
              'version': 2,
              'enabled': enabled,
              'timezone': 'UTC',
              'scope': 'aggregate_events_only',
              'operational': {'premium': premium},
            }),
            title: 'Premium',
            labels: const {},
            groupLabels: const {},
            scopeDescription:
                'Categories can overlap; entitlements are not payments.',
            unavailableLabel: 'Unavailable',
          ),
        ),
      ),
    );

String? value(WidgetTester tester, String key) =>
    tester.widget<MonitoringMetricCard>(find.byKey(ValueKey(key))).value;

void main() {
  testWidgets('separates test non-test and unknown Play entitlements', (
    tester,
  ) async {
    await tester.pumpWidget(
      host({
        'activeTotal': 9,
        'activePaid': 8,
        'googlePlayActive': 7,
        'googlePlayTestActive': 3,
        'googlePlayNonTestActive': 2,
        'googlePlayUnclassifiedActive': 2,
      }),
    );
    expect(value(tester, 'activeTotal'), '9');
    expect(value(tester, 'googlePlayTestActive'), '3');
    expect(value(tester, 'googlePlayNonTestActive'), '2');
    expect(value(tester, 'googlePlayUnclassifiedActive'), '2');
    expect(find.byKey(const ValueKey('activePaid')), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('provider and trial counts remain independent', (tester) async {
    await tester.pumpWidget(
      host({
        'paddleLiveActive': 2,
        'manualActive': 1,
        'legacyPayPalActive': 1,
        'recordedTrialActive': 4,
        'recordedTrialExpired': 5,
        'trialUnclassified': 6,
      }),
    );
    expect(value(tester, 'paddleLiveActive'), '2');
    expect(value(tester, 'manualActive'), '1');
    expect(value(tester, 'legacyPayPalActive'), '1');
    expect(value(tester, 'recordedTrialActive'), '4');
    expect(value(tester, 'recordedTrialExpired'), '5');
    expect(value(tester, 'trialUnclassified'), '6');
  });
  testWidgets('zero missing and invalid counts stay distinct', (tester) async {
    await tester.pumpWidget(
      host({'activeTotal': 0, 'googlePlayTestActive': -1}),
    );
    expect(value(tester, 'activeTotal'), '0');
    expect(value(tester, 'googlePlayTestActive'), isNull);
    expect(value(tester, 'paddleLiveActive'), isNull);
    await tester.pumpWidget(host(null));
    expect(value(tester, 'activeTotal'), isNull);
  });
  testWidgets('disabled monitoring hides premium data', (tester) async {
    await tester.pumpWidget(host({'activeTotal': 9}, enabled: false));
    expect(find.text('Premium'), findsNothing);
    expect(find.byType(MonitoringMetricCard), findsNothing);
  });
}
