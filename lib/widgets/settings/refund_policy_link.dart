import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../legal/refund_policy_page.dart';

/// Opens the informational refund policy without starting a refund.
class RefundPolicyLink extends StatelessWidget {
  const RefundPolicyLink({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListTile(
      leading: const Icon(Icons.currency_exchange_outlined),
      title: Text(l10n.refundPolicy),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const RefundPolicyPage(),
          ),
        );
      },
    );
  }
}
