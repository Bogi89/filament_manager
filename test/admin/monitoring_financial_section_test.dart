import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:filament_manager_v2/admin/widgets/common/monitoring_metric_card.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_financial_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Map<String, Object?>? financial, {bool enabled = true}) =>
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: MonitoringFinancialSection(
            overview: MonitoringOverview.fromResponse({
              'version': 2,
              'enabled': enabled,
              'timezone': 'UTC',
              'scope': 'aggregate_events_only',
              'operational': {
                'purchases': {'financial': financial},
              },
            }),
            title: 'Financial',
            labels: const {},
            scopeDescription: 'Purchase cohorts',
            unavailableLabel: 'Unavailable',
          ),
        ),
      ),
    );
String? value(WidgetTester tester, String key) =>
    tester.widget<MonitoringMetricCard>(find.byKey(ValueKey(key))).value;

void main() {
  testWidgets('classified and unclassified amounts remain separate', (
    tester,
  ) async {
    await tester.pumpWidget(
      host({
        'currency': 'EUR',
        'totals': {
          'combinedGrossAmountCents': 2248,
          'paddleLive': {'grossAmountCents': 1999},
          'googlePlayNonTest': {'grossAmountCents': 249},
          'googlePlayUnclassified': {'grossAmountCents': 999},
        },
      }),
    );
    expect(value(tester, 'combinedGrossAmountCents'), '22,48 €');
    expect(value(tester, 'googlePlayUnclassified.grossAmountCents'), '9,99 €');
    expect(tester.takeException(), isNull);
  });
  testWidgets('refunds are separate and missing is not zero', (tester) async {
    await tester.pumpWidget(
      host({
        'currency': 'EUR',
        'totals': {
          'paddleLive': {
            'recordedRefundAmountCents': 0,
            'amountAfterRecordedRefundsCents': 1999,
          },
        },
      }),
    );
    expect(value(tester, 'paddleLive.recordedRefundAmountCents'), '0,00 €');
    expect(value(tester, 'paddleLive.refundedPurchaseCount'), isNull);
    expect(
      find.byKey(const ValueKey('googlePlayNonTest.recordedRefundAmountCents')),
      findsNothing,
    );
  });
  testWidgets('period selection uses existing purchase cohorts', (
    tester,
  ) async {
    await tester.pumpWidget(
      host({
        'currency': 'EUR',
        'totals': {'combinedGrossAmountCents': 1999},
        'purchaseCohorts': {
          'today': {'combinedGrossAmountCents': 249},
        },
      }),
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'today'));
    await tester.pumpAndSettle();
    expect(value(tester, 'combinedGrossAmountCents'), '2,49 €');
    await tester.tap(find.widgetWithText(ChoiceChip, 'yesterday'));
    await tester.pumpAndSettle();
    expect(value(tester, 'combinedGrossAmountCents'), isNull);
  });
  testWidgets('unknown currency suppresses monetary values', (tester) async {
    await tester.pumpWidget(
      host({
        'currency': 'USD',
        'totals': {'combinedGrossAmountCents': 1999},
      }),
    );
    expect(value(tester, 'combinedGrossAmountCents'), isNull);
  });
  testWidgets('disabled monitoring hides financial data', (tester) async {
    await tester.pumpWidget(host(null, enabled: false));
    expect(find.text('Financial'), findsNothing);
    expect(find.byType(MonitoringMetricCard), findsNothing);
  });
}
