import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';

typedef WithdrawalLinkLauncher = Future<bool> Function(Uri uri);

class WithdrawalProviderLink extends StatelessWidget {
  const WithdrawalProviderLink({
    super.key,
    required this.label,
    required this.uri,
    this.launcher,
    this.prominent = false,
  });

  final String label;
  final Uri uri;
  final WithdrawalLinkLauncher? launcher;
  final bool prominent;

  Future<void> _open(BuildContext context) async {
    try {
      final open = launcher;
      final success = open != null
          ? await open(uri)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (success) return;
    } catch (_) {
      // Provide a localized fallback if the platform cannot open the link.
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.withdrawalLinkError)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(label, textAlign: TextAlign.center);
    if (prominent) {
      return FilledButton.tonal(
        onPressed: () => _open(context),
        child: text,
      );
    }
    return TextButton(
      onPressed: () => _open(context),
      child: text,
    );
  }
}
