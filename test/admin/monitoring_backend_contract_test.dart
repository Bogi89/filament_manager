import 'dart:convert';
import 'dart:io';

import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fixture =
      jsonDecode(
            File(
              'test/admin/fixtures/monitoring_backend.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;

  test('actual backend response populates all seven dashboard areas', () {
    final model = MonitoringOverview.fromResponse(fixture['enabled']);
    expect(model.enabled, isTrue);
    expect(model.calculatedAt, DateTime.utc(2026, 11, 16, 12));
    expect(model.accounts?.total, 1);
    expect(model.accounts?.newToday, 1);
    expect(model.guests?.startsTotal, 2);
    expect(model.guests?.startsToday, 1);
    expect(model.usage?.totalEvents, 4);
    expect(model.usage?.appStartsToday, 1);
    expect(model.usage?.appResumesToday, 0);
    expect(model.dailySeries?.length, 2);
    expect(model.periods?.last7Days?.observedDays, 2);
    expect(model.periods?.last7Days?.usage?.totalEvents, 4);
    expect(model.platforms?['web']?.totalEvents, 2);
    expect(model.platforms?['android']?.totalEvents, 1);
    expect(model.unclassifiedEvents, 1);
    expect(model.usage?.events?['guest_started'], 2);
    expect(model.usage?.screenViews?['dashboard'], 1);
    expect(model.platforms?['web']?.screenViews?['dashboard'], 1);
    expect(model.operational?.inventory?.filaments, 1);
    expect(model.operational?.inventory?.spools, 2);
    expect(model.operational?.inventory?.printJobs, 1);
    expect(model.operational?.premium?.activeTotal, 1);
    expect(model.operational?.premium?.googlePlayTestActive, 1);
    final financial = model.operational?.financial;
    expect(financial?.currency, 'EUR');
    expect(financial?.totals?.combinedGrossAmountCents, 2248);
    expect(financial?.totals?.paddleLive?.recordedRefundAmountCents, 500);
    expect(
      financial?.totals?.paddleLive?.amountAfterRecordedRefundsCents,
      1499,
    );
    expect(financial?.totals?.googlePlayNonTest?.count, 1);
    expect(financial?.totals?.googlePlayUnclassified?.count, 1);
    expect(
      financial?.totals?.googlePlayNonTest?.recordedRefundAmountCents,
      isNull,
    );
    expect(financial?.refundDateAvailable, isFalse);
    expect(financial?.purchaseCohorts?.yesterday?.paddleLive?.count, 1);
  });

  test('actual disabled backend response contains no dashboard data', () {
    final model = MonitoringOverview.fromResponse(fixture['disabled']);
    expect(model.enabled, isFalse);
    expect(model.accounts, isNull);
    expect(model.guests, isNull);
    expect(model.usage, isNull);
    expect(model.platforms, isNull);
    expect(model.dailySeries, isNull);
    expect(model.periods, isNull);
    expect(model.operational, isNull);
  });
}
