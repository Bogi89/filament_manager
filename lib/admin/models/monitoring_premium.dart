import 'monitoring_values.dart';

class MonitoringPremium {
  const MonitoringPremium._({
    required this.activeTotal,
    required this.activePaid,
    required this.activeManualOrUnverified,
    required this.paddleLiveActive,
    required this.googlePlayActive,
    required this.googlePlayMonthlyActive,
    required this.googlePlayYearlyActive,
    required this.googlePlayTestActive,
    required this.googlePlayNonTestActive,
    required this.googlePlayUnclassifiedActive,
    required this.paddleYearlyActive,
    required this.manualActive,
    required this.legacyPayPalActive,
    required this.legacyUnverifiedActive,
    required this.recordedTrialActive,
    required this.recordedTrialExpired,
    required this.trialUnclassified,
  });

  final int? activeTotal;
  final int? activePaid;
  final int? activeManualOrUnverified;
  final int? paddleLiveActive;
  final int? googlePlayActive;
  final int? googlePlayMonthlyActive;
  final int? googlePlayYearlyActive;
  final int? googlePlayTestActive;
  final int? googlePlayNonTestActive;
  final int? googlePlayUnclassifiedActive;
  final int? paddleYearlyActive;
  final int? manualActive;
  final int? legacyPayPalActive;
  final int? legacyUnverifiedActive;
  final int? recordedTrialActive;
  final int? recordedTrialExpired;
  final int? trialUnclassified;

  static MonitoringPremium? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringPremium._(
      activeTotal: monitoringCount(map['activeTotal']),
      activePaid: monitoringCount(map['activePaid']),
      activeManualOrUnverified: monitoringCount(
        map['activeManualOrUnverified'],
      ),
      paddleLiveActive: monitoringCount(map['paddleLiveActive']),
      googlePlayActive: monitoringCount(map['googlePlayActive']),
      googlePlayMonthlyActive: monitoringCount(map['googlePlayMonthlyActive']),
      googlePlayYearlyActive: monitoringCount(map['googlePlayYearlyActive']),
      googlePlayTestActive: monitoringCount(map['googlePlayTestActive']),
      googlePlayNonTestActive: monitoringCount(map['googlePlayNonTestActive']),
      googlePlayUnclassifiedActive: monitoringCount(
        map['googlePlayUnclassifiedActive'],
      ),
      paddleYearlyActive: monitoringCount(map['paddleYearlyActive']),
      manualActive: monitoringCount(map['manualActive']),
      legacyPayPalActive: monitoringCount(map['legacyPayPalActive']),
      legacyUnverifiedActive: monitoringCount(map['legacyUnverifiedActive']),
      recordedTrialActive: monitoringCount(map['recordedTrialActive']),
      recordedTrialExpired: monitoringCount(map['recordedTrialExpired']),
      trialUnclassified: monitoringCount(map['trialUnclassified']),
    );
  }
}
