import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'legal_info_card.dart';
import 'withdrawal_provider_link.dart';

/// Routes the consumer to the relevant seller. It neither collects personal
/// data nor confirms receipt of an actual withdrawal.
class WithdrawalAccessPanel extends StatelessWidget {
  const WithdrawalAccessPanel({super.key, this.launcher});

  final WithdrawalLinkLauncher? launcher;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode == 'de'
        ? 'de'
        : 'en';

    return LegalInfoCard(
      icon: Icons.assignment_return_outlined,
      title: l10n.withdrawalAccessAction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.withdrawalAccessDescription),
          const SizedBox(height: 12),
          WithdrawalProviderLink(
            label: l10n.withdrawalPaddleLink,
            uri: Uri.parse(
              'https://customer-portal.paddle.com/cpl_01m1czw1hmjh7vwj8q9vfcfek8',
            ),
            prominent: true,
            launcher: launcher,
          ),
          const SizedBox(height: 8),
          WithdrawalProviderLink(
            label: l10n.withdrawalGoogleFormLink,
            uri: Uri.https(
              'support.google.com',
              '/googleplay/contact/withdrawal_form',
              {'ctx': '7659581', 'hl': language},
            ),
            prominent: true,
            launcher: launcher,
          ),
          WithdrawalProviderLink(
            label: l10n.withdrawalGoogleLink,
            uri: Uri.https(
              'support.google.com',
              '/googleplay/answer/15576634',
              {'hl': language},
            ),
            launcher: launcher,
          ),
          const Divider(),
          Text(l10n.withdrawalOwnContactHint),
          const SizedBox(height: 8),
          WithdrawalProviderLink(
            label: l10n.withdrawalEmailLink,
            uri: Uri.parse('mailto:support@filalog.de'),
            launcher: launcher,
          ),
        ],
      ),
    );
  }
}
