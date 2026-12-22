import '../common/monitoring_format.dart';
import 'package:flutter/material.dart';

import '../../models/monitoring_overview.dart';
import '../../models/monitoring_usage.dart';
import '../common/monitoring_section_card.dart';

class MonitoringPlatformsSection extends StatelessWidget {
  const MonitoringPlatformsSection({
    super.key,
    required this.overview,
    required this.title,
    required this.description,
    required this.platformLabels,
    required this.unclassifiedLabel,
    required this.unavailableLabel,
  });

  final MonitoringOverview overview;
  final String title;
  final String description;
  final Map<String, String> platformLabels;
  final String unclassifiedLabel;
  final String unavailableLabel;

  @override
  Widget build(BuildContext context) {
    if (!overview.enabled) {
      return const SizedBox.shrink();
    }
    final total = overview.usage?.totalEvents;
    final platforms = overview.platforms;
    final counts = <String, int?>{
      for (final platform in monitoringPlatforms)
        platform: platforms?[platform]?.totalEvents,
    };
    final unclassified = overview.unclassifiedEvents;
    final knownSum = counts.values.fold<int>(
      unclassified ?? 0,
      (sum, n) => sum + (n ?? 0),
    );
    final denominator = total != null && total > 0 && knownSum <= total
        ? total
        : null;
    return MonitoringSectionCard(
      title: title,
      description: description,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final entry in counts.entries)
            _PlatformRow(
              label: platformLabels[entry.key] ?? entry.key,
              count: entry.value,
              total: denominator,
              unavailableLabel: unavailableLabel,
            ),
          _PlatformRow(
            label: unclassifiedLabel,
            count: unclassified,
            total: denominator,
            unavailableLabel: unavailableLabel,
          ),
        ],
      ),
    );
  }
}

class _PlatformRow extends StatelessWidget {
  const _PlatformRow({
    required this.label,
    required this.count,
    required this.total,
    required this.unavailableLabel,
  });
  final String label;
  final int? count;
  final int? total;
  final String unavailableLabel;

  @override
  Widget build(BuildContext context) {
    final n = count;
    final denominator = total;
    final fraction = n != null && denominator != null ? n / denominator : null;
    final percentage = fraction == null
        ? unavailableLabel
        : MonitoringFormat.percent(fraction);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(label),
              Text(MonitoringFormat.count(n) ?? unavailableLabel),
              Text(percentage),
            ],
          ),
          if (fraction != null) ...[
            const SizedBox(height: 6),
            LinearProgressIndicator(value: fraction),
          ],
        ],
      ),
    );
  }
}
