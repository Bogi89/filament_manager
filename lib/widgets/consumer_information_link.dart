import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../legal/consumer_information_page.dart';

/// Provides access to the consumer information without requiring a purchase
/// or authentication. The link only opens a local informational page.
class ConsumerInformationLink extends StatelessWidget {
  const ConsumerInformationLink({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const ConsumerInformationPage(),
          ),
        );
      },
      child: Text(AppLocalizations.of(context)!.consumerInformation),
    );
  }
}
