import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../widgets/subscription_cancellation_link.dart';
import '../widgets/withdrawal_access_link.dart';
import 'legal_page_template.dart';
import 'widgets/legal_info_card.dart';
import 'widgets/legal_info_row.dart';

class PremiumPage extends StatelessWidget {
  const PremiumPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.premiumSubscription,
      lastUpdated: '17.12.2026',
      child: Column(
        children: [
          const WithdrawalAccessLink(),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.workspace_premium_outlined,
            title: l10n.premiumMembershipTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.premiumTitle,
                  value: l10n.premiumContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumSevenDayTrialTitle,
                  value: l10n.premiumSevenDayTrialContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumAfterTrialTitle,
                  value: l10n.premiumAfterTrialContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.payments_outlined,
            title: l10n.premiumBillingTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.premiumWebPlanTitle,
                  value: l10n.premiumWebPlanContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumAndroidPlanTitle,
                  value: l10n.premiumAndroidPlanContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumTotalPriceTitle,
                  value: l10n.premiumTotalPriceContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.receipt_long_outlined,
            title: l10n.premiumPurchaseTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.premiumPaymentProcessingTitle,
                  value: l10n.premiumPaymentProcessingContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumActivationTitle,
                  value: l10n.premiumActivationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumRestorationTitle,
                  value: l10n.premiumRestorationContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.event_available_outlined,
            title: l10n.premiumMembershipTermsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.premiumDurationTitle,
                  value: l10n.premiumDurationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumPaymentStatusTitle,
                  value: l10n.premiumPaymentStatusContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.event_busy_outlined,
            title: l10n.premiumCancellationSectionTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.premiumCancellationTitle,
                  value: l10n.premiumCancellationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumGoogleEarlyCancellationTitle,
                  value: l10n.premiumGoogleEarlyCancellationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumPaddleEarlyCancellationTitle,
                  value: l10n.premiumPaddleEarlyCancellationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumDeletionTitle,
                  value: l10n.premiumDeletionContent,
                ),
                const SubscriptionCancellationLink(),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.support_agent_outlined,
            title: l10n.premiumRightsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.premiumRefundTitle,
                  value: l10n.premiumRefundContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumUpdatesTitle,
                  value: l10n.premiumUpdatesContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.premiumSupportTitle,
                  value: l10n.premiumSupportContent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
