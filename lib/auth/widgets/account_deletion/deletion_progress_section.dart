import 'package:flutter/material.dart';

class DeletionProgressSection extends StatelessWidget {
  const DeletionProgressSection({super.key, required this.message,
    required this.busy, this.isError = false});

  final String message;
  final bool busy;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (busy) const LinearProgressIndicator(),
        if (busy) const SizedBox(height: 12),
        if (isError) Icon(Icons.error_outline, color: colors.error),
        Text(message, textAlign: TextAlign.center,
          style: isError ? TextStyle(color: colors.error) : null),
      ]),
    );
  }
}
