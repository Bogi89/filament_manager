import 'package:flutter/material.dart';

class DeletionConfirmationSection extends StatelessWidget {
  const DeletionConfirmationSection({super.key, required this.confirmationLabel,
    required this.deleteLabel, required this.cancelLabel,
    required this.confirmed, required this.enabled, required this.canSubmit,
    required this.onConfirmedChanged, required this.onSubmit,
    required this.onCancel});

  final String confirmationLabel;
  final String deleteLabel;
  final String cancelLabel;
  final bool confirmed;
  final bool enabled;
  final bool canSubmit;
  final ValueChanged<bool> onConfirmedChanged;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(confirmationLabel),
        value: confirmed,
        onChanged: enabled ? (value) => onConfirmedChanged(value ?? false) : null,
      ),
      const SizedBox(height: 12),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: colors.error,
          foregroundColor: colors.onError),
        onPressed: enabled && confirmed && canSubmit ? onSubmit : null,
        child: Text(deleteLabel, textAlign: TextAlign.center),
      ),
      TextButton(onPressed: enabled ? onCancel : null, child: Text(cancelLabel)),
    ]);
  }
}
