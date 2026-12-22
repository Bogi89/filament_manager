import 'package:flutter/material.dart';

/// A read-only metric. A null value means unavailable, not zero.
class MonitoringMetricCard extends StatelessWidget {
  const MonitoringMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.unavailableLabel,
    this.description,
  });

  final String label;
  final String? value;
  final String unavailableLabel;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              value ?? unavailableLabel,
              style: theme.textTheme.headlineSmall,
            ),
            if (description != null) ...[
              const SizedBox(height: 6),
              Text(description!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
