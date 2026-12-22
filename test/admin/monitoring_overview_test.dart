import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';

Map<String, Object?> response(Map<String, Object?> fields) => {
  'enabled': true,
  'version': 2,
  'timezone': 'UTC',
  'scope': 'aggregate_events_only',
  ...fields,
};

void main() {
  test('disabled response discards statistics', () {
    final model = MonitoringOverview.fromResponse(
      response({
        'enabled': false,
        'accounts': {'total': 42},
      }),
    );
    expect(model.enabled, isFalse);
    expect(model.accounts, isNull);
  });
  test('invalid envelope fails closed', () {
    expect(
      () => MonitoringOverview.fromResponse({'enabled': true}),
      throwsFormatException,
    );
    expect(
      () => MonitoringOverview.fromResponse(response({'timezone': 'local'})),
      throwsFormatException,
    );
  });
  test('missing and invalid counts differ from zero', () {
    final model = MonitoringOverview.fromResponse(
      response({
        'accounts': {'total': 0, 'newToday': -1, 'newLast7Days': 1.5},
      }),
    );
    expect(model.accounts?.total, 0);
    expect(model.accounts?.newToday, isNull);
    expect(model.accounts?.newLast7Days, isNull);
    expect(model.accounts?.newLast30Days, isNull);
  });
  test('observed UTC days are sorted without inventing missing days', () {
    final model = MonitoringOverview.fromResponse(
      response({
        'dailySeries': [
          {'date': '2026-12-15', 'totalEvents': 0},
          {'date': '2026-12-13', 'totalEvents': 3},
          {'date': '2026-02-30', 'totalEvents': 9},
        ],
      }),
    );
    expect(model.dailySeries!.map((d) => d.date!.day), [13, 15]);
    expect(model.dailySeries!.first.date!.isUtc, isTrue);
    expect(model.dailySeries!.last.usage!.totalEvents, 0);
    expect(() => model.dailySeries!.clear(), throwsUnsupportedError);
  });
  test('platform and event allowlists exclude unexpected fields', () {
    final model = MonitoringOverview.fromResponse(
      response({
        'platforms': {
          'web': {
            'usage': {
              'events': {'app_started': 2, 'unknown': 7},
            },
          },
          'unknown': {
            'usage': {'totalEvents': 9},
          },
        },
      }),
    );
    expect(model.platforms!.keys, ['web']);
    expect(model.platforms!['web']!.events, {'app_started': 2});
    expect(() => model.platforms!.clear(), throwsUnsupportedError);
  });
  test(
    'operational and financial values retain classifications and null refunds',
    () {
      final model = MonitoringOverview.fromResponse(
        response({
          'operational': {
            'inventory': {'spools': 8},
            'premium': {'googlePlayTestActive': 2},
            'purchases': {
              'financial': {
                'currency': 'EUR',
                'totals': {
                  'googlePlayNonTest': {
                    'grossAmountCents': 249,
                    'recordedRefundAmountCents': null,
                  },
                  'paddleLive': {'recordedRefundAmountCents': 0},
                },
              },
            },
          },
        }),
      );
      expect(model.operational!.inventory!.spools, 8);
      expect(model.operational!.premium!.googlePlayTestActive, 2);
      final totals = model.operational!.financial!.totals!;
      expect(totals.googlePlayNonTest!.grossAmountCents, 249);
      expect(totals.googlePlayNonTest!.recordedRefundAmountCents, isNull);
      expect(totals.paddleLive!.recordedRefundAmountCents, 0);
    },
  );
}
