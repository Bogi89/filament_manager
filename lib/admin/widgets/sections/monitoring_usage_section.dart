import '../common/monitoring_format.dart';
import 'package:flutter/material.dart';

import '../../models/monitoring_overview.dart';
import '../../models/monitoring_usage.dart';
import '../common/monitoring_metric_card.dart';
import '../common/monitoring_metric_grid.dart';
import '../common/monitoring_section_card.dart';

class MonitoringUsageSection extends StatefulWidget {
  const MonitoringUsageSection({
    super.key,
    this.additionalMetrics = const [],
    required this.overview,
    required this.title,
    required this.periodLabels,
    required this.startsLabel,
    required this.resumesLabel,
    required this.observedDaysLabel,
    required this.unavailableLabel,
    required this.description,
  }) : assert(periodLabels.length == 4);
  final MonitoringOverview overview;
  final List<Widget> additionalMetrics;
  final String title,
      startsLabel,
      resumesLabel,
      observedDaysLabel,
      unavailableLabel,
      description;
  final List<String> periodLabels;

  @override
  State<MonitoringUsageSection> createState() => _MonitoringUsageSectionState();
}

class _MonitoringUsageSectionState extends State<MonitoringUsageSection> {
  int _selected = 2;

  @override
  Widget build(BuildContext context) {
    if (!widget.overview.enabled) {
      return const SizedBox.shrink();
    }
    final periods = widget.overview.periods;
    final period = [
      periods?.today,
      periods?.yesterday,
      periods?.last7Days,
      periods?.last30Days,
    ][_selected];
    final from = period?.from;
    final to = period?.to;
    final days = <DateTime, MonitoringDay>{
      for (final day in widget.overview.dailySeries ?? <MonitoringDay>[])
        if (day.date != null) day.date!: day,
    };
    final dates = <DateTime>[];
    if (from != null && to != null) {
      for (
        var date = from;
        !date.isAfter(to) && dates.length < 30;
        date = date.add(const Duration(days: 1))
      ) {
        dates.add(date);
      }
    }
    int? count(MonitoringUsage? usage, String event) {
      final events = usage?.events;
      return events == null
          ? null
          : events.containsKey(event)
          ? events[event]
          : 0;
    }

    final observed = period?.observedDays;
    final starts = observed == null || observed == 0
        ? null
        : count(period?.usage, 'app_started');
    final resumes = observed == null || observed == 0
        ? null
        : count(period?.usage, 'app_resumed');
    final theme = Theme.of(context);
    final maxCount = dates.fold<int>(1, (max, date) {
      final a = count(days[date]?.usage, 'app_started') ?? 0;
      final b = count(days[date]?.usage, 'app_resumed') ?? 0;
      return [max, a, b].reduce((x, y) => x > y ? x : y);
    });
    return MonitoringSectionCard(
      title: widget.title,
      description: widget.description,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.additionalMetrics.isNotEmpty) ...[
            MonitoringMetricGrid(children: widget.additionalMetrics),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < 4; i++)
                ChoiceChip(
                  label: Text(widget.periodLabels[i]),
                  selected: _selected == i,
                  onSelected: (_) => setState(() => _selected = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          MonitoringMetricGrid(
            children: [
              MonitoringMetricCard(
                label: widget.startsLabel,
                value: MonitoringFormat.count(starts),
                unavailableLabel: widget.unavailableLabel,
              ),
              MonitoringMetricCard(
                label: widget.resumesLabel,
                value: MonitoringFormat.count(resumes),
                unavailableLabel: widget.unavailableLabel,
              ),
              MonitoringMetricCard(
                label: widget.observedDaysLabel,
                value: MonitoringFormat.count(observed),
                unavailableLabel: widget.unavailableLabel,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (dates.isEmpty) Text(widget.unavailableLabel),
          for (final date in dates) ...[
            Text(
              '${MonitoringFormat.date(date)} (UTC)',
              style: theme.textTheme.labelLarge,
            ),
            for (final entry in [
              (widget.startsLabel, 'app_started', theme.colorScheme.primary),
              (widget.resumesLabel, 'app_resumed', theme.colorScheme.tertiary),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${entry.$1}: ${MonitoringFormat.count(count(days[date]?.usage, entry.$2)) ?? widget.unavailableLabel}',
                    ),
                    if (count(days[date]?.usage, entry.$2) case final int value)
                      LinearProgressIndicator(
                        value: value / maxCount,
                        color: entry.$3,
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
