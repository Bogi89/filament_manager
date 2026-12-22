import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'legal_page_template.dart';
import 'widgets/legal_info_card.dart';
import 'widgets/legal_info_row.dart';

class ConsumerInformationPage extends StatelessWidget {
  const ConsumerInformationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.consumerInformation,
      lastUpdated: '17.12.2026',
      child: Column(
        children: [
          LegalInfoCard(
            icon: Icons.person_outline,
            title: l10n.consumerProviderTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.consumerResponsibleTitle,
                  value: '${l10n.imprintDeveloperValue}\n'
                      '${l10n.imprintAddressValue}',
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerContactTitle,
                  value: '${l10n.consumerContactContent}\n\n'
                      '${l10n.imprintEmailValue}\n'
                      '${l10n.imprintWebsiteValue}',
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerPaddleTitle,
                  value: l10n.consumerPaddleContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerGooglePlayTitle,
                  value: l10n.consumerGooglePlayContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.info_outline,
            title: l10n.consumerProductTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.consumerFeaturesTitle,
                  value: l10n.consumerFeaturesContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerTrialTitle,
                  value: l10n.consumerTrialContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.devices_outlined,
            title: l10n.consumerCompatibilityTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.consumerEnvironmentTitle,
                  value: l10n.consumerEnvironmentContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerAccessTitle,
                  value: l10n.consumerAccessContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.payments_outlined,
            title: l10n.consumerPricingTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.consumerPremiumTitle,
                  value: l10n.consumerPremiumContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerPaymentTitle,
                  value: l10n.consumerPaymentContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.receipt_long_outlined,
            title: l10n.consumerContractTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.consumerContractConclusionTitle,
                  value: l10n.consumerContractConclusionContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerCorrectionTitle,
                  value: l10n.consumerCorrectionContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerConfirmationTitle,
                  value: l10n.consumerConfirmationContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.event_available_outlined,
            title: l10n.consumerSubscriptionTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.consumerRenewalTitle,
                  value: l10n.consumerRenewalContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerCancellationTitle,
                  value: l10n.consumerCancellationContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.support_agent_outlined,
            title: l10n.consumerSupportTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.consumerWithdrawalTitle,
                  value: l10n.consumerWithdrawalContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerDefectsTitle,
                  value: l10n.consumerDefectsContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.consumerHelpTitle,
                  value: l10n.consumerHelpContent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
