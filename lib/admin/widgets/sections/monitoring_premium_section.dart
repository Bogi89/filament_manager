import '../common/monitoring_format.dart';
import 'package:flutter/material.dart';
import '../../models/monitoring_overview.dart';
import '../common/monitoring_metric_card.dart';
import '../common/monitoring_metric_grid.dart';
import '../common/monitoring_section_card.dart';

class MonitoringPremiumSection extends StatelessWidget {
  const MonitoringPremiumSection({
    super.key,
    required this.overview,
    required this.title,
    required this.labels,
    required this.groupLabels,
    required this.scopeDescription,
    required this.unavailableLabel,
  });
  final MonitoringOverview overview;
  final String title;
  final Map<String, String> labels;
  final Map<String, String> groupLabels;
  final String scopeDescription;
  final String unavailableLabel;

  @override
  Widget build(BuildContext context) {
    if (!overview.enabled) {
      return const SizedBox.shrink();
    }
    final premium = overview.operational?.premium;
    final values = <String, int?>{
      'activeTotal': premium?.activeTotal,
      'paddleLiveActive': premium?.paddleLiveActive,
      'paddleYearlyActive': premium?.paddleYearlyActive,
      'googlePlayActive': premium?.googlePlayActive,
      'googlePlayNonTestActive': premium?.googlePlayNonTestActive,
      'googlePlayTestActive': premium?.googlePlayTestActive,
      'googlePlayUnclassifiedActive': premium?.googlePlayUnclassifiedActive,
      'googlePlayMonthlyActive': premium?.googlePlayMonthlyActive,
      'googlePlayYearlyActive': premium?.googlePlayYearlyActive,
      'manualActive': premium?.manualActive,
      'legacyPayPalActive': premium?.legacyPayPalActive,
      'legacyUnverifiedActive': premium?.legacyUnverifiedActive,
      'recordedTrialActive': premium?.recordedTrialActive,
      'recordedTrialExpired': premium?.recordedTrialExpired,
      'trialUnclassified': premium?.trialUnclassified,
    };
    const groups = <String, List<String>>{
      'total': ['activeTotal'],
      'paddle': ['paddleLiveActive', 'paddleYearlyActive'],
      'google': [
        'googlePlayActive',
        'googlePlayNonTestActive',
        'googlePlayTestActive',
        'googlePlayUnclassifiedActive',
        'googlePlayMonthlyActive',
        'googlePlayYearlyActive',
      ],
      'other': ['manualActive', 'legacyPayPalActive', 'legacyUnverifiedActive'],
      'trial': [
        'recordedTrialActive',
        'recordedTrialExpired',
        'trialUnclassified',
      ],
    };
    return MonitoringSectionCard(
      title: title,
      description: scopeDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final group in groups.entries) ...[
            Text(
              groupLabels[group.key] ?? group.key,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            MonitoringMetricGrid(
              children: [
                for (final key in group.value)
                  MonitoringMetricCard(
                    key: ValueKey(key),
                    label: labels[key] ?? key,
                    value: MonitoringFormat.count(values[key]),
                    unavailableLabel: unavailableLabel,
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}
