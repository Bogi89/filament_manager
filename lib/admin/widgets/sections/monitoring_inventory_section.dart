import '../common/monitoring_format.dart';
import 'package:flutter/material.dart';

import '../../models/monitoring_overview.dart';
import '../common/monitoring_metric_card.dart';
import '../common/monitoring_metric_grid.dart';
import '../common/monitoring_section_card.dart';

class MonitoringInventorySection extends StatelessWidget {
  const MonitoringInventorySection({
    super.key,
    required this.overview,
    required this.title,
    required this.filamentsLabel,
    required this.spoolsLabel,
    required this.jobsLabel,
    required this.scopeDescription,
    required this.unavailableLabel,
    required this.incompleteLabel,
  });

  final MonitoringOverview overview;
  final String title;
  final String filamentsLabel;
  final String spoolsLabel;
  final String jobsLabel;
  final String scopeDescription;
  final String unavailableLabel;
  final String incompleteLabel;

  @override
  Widget build(BuildContext context) {
    if (!overview.enabled) {
      return const SizedBox.shrink();
    }
    final inventory = overview.operational?.inventory;
    final incomplete =
        inventory?.filaments == null ||
        inventory?.spools == null ||
        inventory?.printJobs == null;
    return MonitoringSectionCard(
      title: title,
      description: scopeDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MonitoringMetricGrid(
            children: [
              MonitoringMetricCard(
                label: filamentsLabel,
                value: MonitoringFormat.count(inventory?.filaments),
                unavailableLabel: unavailableLabel,
              ),
              MonitoringMetricCard(
                label: spoolsLabel,
                value: MonitoringFormat.count(inventory?.spools),
                unavailableLabel: unavailableLabel,
              ),
              MonitoringMetricCard(
                label: jobsLabel,
                value: MonitoringFormat.count(inventory?.printJobs),
                unavailableLabel: unavailableLabel,
              ),
            ],
          ),
          if (incomplete) ...[
            const SizedBox(height: 12),
            Text(incompleteLabel),
          ],
        ],
      ),
    );
  }
}
