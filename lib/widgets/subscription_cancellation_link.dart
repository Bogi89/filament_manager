import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

class SubscriptionCancellationLink extends StatelessWidget {
  const SubscriptionCancellationLink({super.key, this.enabled = true});

  final bool enabled;

  Future<void> _open(BuildContext context) async {
    final language = Localizations.localeOf(context).languageCode;
    final uri = Uri.https('filalog.de', '/cancellation/', {
      'lang': language == 'de' ? 'de' : 'en',
    });
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Show a localized fallback without exposing platform error details.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.subscriptionCancellationOpenError,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: enabled ? () => _open(context) : null,
      child: Text(AppLocalizations.of(context)!.subscriptionCancellationLink),
    );
  }
}
