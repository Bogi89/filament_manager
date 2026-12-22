import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'legal_page_template.dart';
import 'widgets/legal_info_card.dart';
import 'widgets/legal_info_row.dart';

class RefundPolicyPage extends StatelessWidget {
  const RefundPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.refundPolicy,
      lastUpdated: '17.12.2026',
      child: Column(
        children: [
          LegalInfoCard(
            icon: Icons.currency_exchange_outlined,
            title: l10n.refundGeneralTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.refundScopeTitle,
                  value: l10n.refundScopeContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.refundTrialTitle,
                  value: l10n.refundTrialContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.language_outlined,
            title: l10n.refundWebTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.refundWebRequestTitle,
                  value: l10n.refundWebRequestContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.refundWebDiscretionaryTitle,
                  value: l10n.refundWebDiscretionaryContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.android_outlined,
            title: l10n.refundAndroidTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.refundAndroidRequestTitle,
                  value: l10n.refundAndroidRequestContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.refundAndroidTermsTitle,
                  value: l10n.refundAndroidTermsContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.event_busy_outlined,
            title: l10n.refundCancellationTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.refundOrdinaryCancellationTitle,
                  value: l10n.refundOrdinaryCancellationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.refundGooglePartialTitle,
                  value: l10n.refundGooglePartialContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.refundPaddlePartialTitle,
                  value: l10n.refundPaddlePartialContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.gavel_outlined,
            title: l10n.refundRightsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.refundWithdrawalTitle,
                  value: l10n.refundWithdrawalContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.refundDefectsTitle,
                  value: l10n.refundDefectsContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.payments_outlined,
            title: l10n.refundProcessingTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.refundPaymentTitle,
                  value: l10n.refundPaymentContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.refundEntitlementTitle,
                  value: l10n.refundEntitlementContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.support_agent_outlined,
            title: l10n.refundSupportTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.refundContactTitle,
                  value: l10n.refundContactContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.refundReceiptTitle,
                  value: l10n.refundReceiptContent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
