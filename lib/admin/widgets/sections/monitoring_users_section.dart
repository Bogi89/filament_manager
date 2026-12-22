import '../common/monitoring_format.dart';
import 'package:flutter/material.dart';

import '../../models/monitoring_overview.dart';
import '../common/monitoring_metric_card.dart';
import '../common/monitoring_metric_grid.dart';
import '../common/monitoring_section_card.dart';

/// Aggregate account and guest-start metrics. Labels are supplied by the caller.
class MonitoringUsersSection extends StatelessWidget {
  const MonitoringUsersSection({
    super.key,
    this.additionalMetrics = const [],
    required this.overview,
    required this.title,
    required this.accountsLabel,
    required this.registrationsLabel,
    required this.guestTodayLabel,
    required this.guestTotalLabel,
    required this.guestDescription,
    required this.unavailableLabel,
  });

  final MonitoringOverview overview;
  final List<Widget> additionalMetrics;
  final String title;
  final String accountsLabel;
  final String registrationsLabel;
  final String guestTodayLabel;
  final String guestTotalLabel;
  final String guestDescription;
  final String unavailableLabel;

  @override
  Widget build(BuildContext context) {
    if (!overview.enabled) {
      return const SizedBox.shrink();
    }
    return MonitoringSectionCard(
      title: title,
      description: guestDescription,
      child: MonitoringMetricGrid(
        children: [
          MonitoringMetricCard(
            label: accountsLabel,
            value: MonitoringFormat.count(overview.accounts?.total),
            unavailableLabel: unavailableLabel,
          ),
          MonitoringMetricCard(
            label: registrationsLabel,
            value: MonitoringFormat.count(overview.accounts?.newToday),
            unavailableLabel: unavailableLabel,
          ),
          MonitoringMetricCard(
            label: guestTodayLabel,
            value: MonitoringFormat.count(overview.guests?.startsToday),
            unavailableLabel: unavailableLabel,
          ),
          MonitoringMetricCard(
            label: guestTotalLabel,
            value: MonitoringFormat.count(overview.guests?.startsTotal),
            unavailableLabel: unavailableLabel,
          ),
          ...additionalMetrics,
        ],
      ),
    );
  }
}
