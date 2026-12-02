import 'package:flutter/material.dart';

class DeletionInformationCard extends StatelessWidget {
  const DeletionInformationCard({super.key, required this.title,
    required this.items, required this.retentionNotice});

  final String title;
  final List<String> items;
  final String retentionNotice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.remove_circle_outline, size: 20,
                    color: theme.colorScheme.error),
                const SizedBox(width: 12),
                Expanded(child: Text(item)),
              ]),
            ),
          const Divider(),
          Text(retentionNotice, style: theme.textTheme.bodyMedium),
        ]),
      ),
    );
  }
}
