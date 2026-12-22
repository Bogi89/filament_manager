import 'monitoring_values.dart';

class MonitoringPurchaseBucket {
  const MonitoringPurchaseBucket._({
    required this.count,
    required this.grossAmountCents,
    required this.recordedRefundAmountCents,
    required this.refundedPurchaseCount,
    required this.recordedRefundAdjustmentCount,
    required this.refundAdjustmentCountUnknownPurchases,
    required this.amountAfterRecordedRefundsCents,
    required this.monthly,
    required this.yearly,
    required this.unclassifiedPlan,
  });

  final int? count;
  final int? grossAmountCents;
  final int? recordedRefundAmountCents;
  final int? refundedPurchaseCount;
  final int? recordedRefundAdjustmentCount;
  final int? refundAdjustmentCountUnknownPurchases;
  final int? amountAfterRecordedRefundsCents;
  final int? monthly;
  final int? yearly;
  final int? unclassifiedPlan;

  static MonitoringPurchaseBucket? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringPurchaseBucket._(
      count: monitoringCount(map['count']),
      grossAmountCents: monitoringCount(map['grossAmountCents']),
      recordedRefundAmountCents: monitoringCount(
        map['recordedRefundAmountCents'],
      ),
      refundedPurchaseCount: monitoringCount(map['refundedPurchaseCount']),
      recordedRefundAdjustmentCount: monitoringCount(
        map['recordedRefundAdjustmentCount'],
      ),
      refundAdjustmentCountUnknownPurchases: monitoringCount(
        map['refundAdjustmentCountUnknownPurchases'],
      ),
      amountAfterRecordedRefundsCents: monitoringCount(
        map['amountAfterRecordedRefundsCents'],
      ),
      monthly: monitoringCount(map['monthly']),
      yearly: monitoringCount(map['yearly']),
      unclassifiedPlan: monitoringCount(map['unclassifiedPlan']),
    );
  }
}

class MonitoringPurchaseTotals {
  const MonitoringPurchaseTotals._({
    required this.paddleLive,
    required this.googlePlayNonTest,
    required this.googlePlayUnclassified,
    required this.combinedGrossAmountCents,
  });

  final MonitoringPurchaseBucket? paddleLive;
  final MonitoringPurchaseBucket? googlePlayNonTest;
  final MonitoringPurchaseBucket? googlePlayUnclassified;
  final int? combinedGrossAmountCents;

  static MonitoringPurchaseTotals? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringPurchaseTotals._(
      paddleLive: MonitoringPurchaseBucket.parse(map['paddleLive']),
      googlePlayNonTest: MonitoringPurchaseBucket.parse(
        map['googlePlayNonTest'],
      ),
      googlePlayUnclassified: MonitoringPurchaseBucket.parse(
        map['googlePlayUnclassified'],
      ),
      combinedGrossAmountCents: monitoringCount(
        map['combinedGrossAmountCents'],
      ),
    );
  }
}

class MonitoringPurchaseCohorts {
  const MonitoringPurchaseCohorts._({
    required this.today,
    required this.yesterday,
    required this.last7Days,
    required this.last30Days,
    required this.currentMonth,
  });

  final MonitoringPurchaseTotals? today;
  final MonitoringPurchaseTotals? yesterday;
  final MonitoringPurchaseTotals? last7Days;
  final MonitoringPurchaseTotals? last30Days;
  final MonitoringPurchaseTotals? currentMonth;

  static MonitoringPurchaseCohorts? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringPurchaseCohorts._(
      today: MonitoringPurchaseTotals.parse(map['today']),
      yesterday: MonitoringPurchaseTotals.parse(map['yesterday']),
      last7Days: MonitoringPurchaseTotals.parse(map['last7Days']),
      last30Days: MonitoringPurchaseTotals.parse(map['last30Days']),
      currentMonth: MonitoringPurchaseTotals.parse(map['currentMonth']),
    );
  }
}

class MonitoringFinancial {
  const MonitoringFinancial._({
    required this.currency,
    required this.dateBasis,
    required this.refundDateAvailable,
    required this.googlePlayRefundDataAvailable,
    required this.totals,
    required this.undated,
    required this.purchaseCohorts,
  });

  final String? currency;
  final String? dateBasis;
  final bool? refundDateAvailable;
  final bool? googlePlayRefundDataAvailable;
  final MonitoringPurchaseTotals? totals;
  final MonitoringPurchaseTotals? undated;
  final MonitoringPurchaseCohorts? purchaseCohorts;

  static MonitoringFinancial? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringFinancial._(
      currency: monitoringString(map['currency']),
      dateBasis: monitoringString(map['dateBasis']),
      refundDateAvailable: map['refundDateAvailable'] is bool
          ? map['refundDateAvailable'] as bool
          : null,
      googlePlayRefundDataAvailable:
          map['googlePlayRefundDataAvailable'] is bool
          ? map['googlePlayRefundDataAvailable'] as bool
          : null,
      totals: MonitoringPurchaseTotals.parse(map['totals']),
      undated: MonitoringPurchaseTotals.parse(map['undated']),
      purchaseCohorts: MonitoringPurchaseCohorts.parse(map['purchaseCohorts']),
    );
  }
}
