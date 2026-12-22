import 'package:flutter/material.dart';

/// Local dashboard expansion state. Standalone sections remain expanded.
class MonitoringExpansionScope extends InheritedWidget {
  const MonitoringExpansionScope({
    super.key,
    required this.expanded,
    required this.onToggle,
    required super.child,
  });

  final Set<String> expanded;
  final ValueChanged<String> onToggle;

  static MonitoringExpansionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MonitoringExpansionScope>();

  @override
  bool updateShouldNotify(MonitoringExpansionScope oldWidget) => true;
}

/// Shared section layout; all displayed text is supplied by the caller.
class MonitoringSectionCard extends StatelessWidget {
  const MonitoringSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.description,
  });

  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scope = MonitoringExpansionScope.maybeOf(context);
    final expanded = scope == null || scope.expanded.contains(title);
    final heading = Semantics(
      header: true,
      child: Text(title, style: theme.textTheme.titleLarge),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (scope == null)
              heading
            else
              Semantics(
                expanded: expanded,
                button: true,
                child: InkWell(
                  onTap: () => scope.onToggle(title),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(child: heading),
                        Icon(expanded ? Icons.expand_less : Icons.expand_more),
                      ],
                    ),
                  ),
                ),
              ),
            Offstage(
              offstage: !expanded,
              child: TickerMode(
                enabled: expanded,
                child: ExcludeFocus(
                  excluding: !expanded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (description != null) ...[
                        const SizedBox(height: 8),
                        Text(description!, style: theme.textTheme.bodyMedium),
                      ],
                      const SizedBox(height: 16),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
