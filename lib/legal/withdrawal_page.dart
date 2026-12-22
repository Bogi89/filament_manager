import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'legal_page_template.dart';
import 'widgets/legal_info_card.dart';
import 'widgets/legal_info_row.dart';
import 'widgets/withdrawal_access_panel.dart';

class WithdrawalPage extends StatelessWidget {
  const WithdrawalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.withdrawal,
      lastUpdated: '18.12.2026',
      child: Column(
        children: [
          const WithdrawalAccessPanel(),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.assignment_return_outlined,
            title: l10n.withdrawalExerciseTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.withdrawalDeclarationTitle,
                  value: l10n.withdrawalDeclarationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalElectronicTitle,
                  value: l10n.withdrawalElectronicContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.language_outlined,
            title: l10n.withdrawalChannelsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.withdrawalPaddleTitle,
                  value: l10n.withdrawalPaddleContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalGoogleTitle,
                  value: l10n.withdrawalGoogleContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalFilaLogTitle,
                  value: l10n.withdrawalFilaLogContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.schedule_outlined,
            title: l10n.withdrawalRightTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.withdrawalPeriodTitle,
                  value: l10n.withdrawalPeriodContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalDeadlineTitle,
                  value: l10n.withdrawalDeadlineContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalTrialTitle,
                  value: l10n.withdrawalTrialContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.workspace_premium_outlined,
            title: l10n.withdrawalPremiumTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.withdrawalDigitalServiceTitle,
                  value: l10n.withdrawalDigitalServiceContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalEarlyExpiryTitle,
                  value: l10n.withdrawalEarlyExpiryContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalDigitalContentTitle,
                  value: l10n.withdrawalDigitalContentContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.payments_outlined,
            title: l10n.withdrawalConsequencesTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.withdrawalRepaymentTitle,
                  value: l10n.withdrawalRepaymentContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalCompensationTitle,
                  value: l10n.withdrawalCompensationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.withdrawalAccessTitle,
                  value: l10n.withdrawalAccessContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.description_outlined,
            title: l10n.withdrawalModelSectionTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.withdrawalModelTitle,
                  value: l10n.withdrawalModelContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.info_outline,
            title: l10n.withdrawalInformationTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.withdrawalPurchaseInfoTitle,
                  value: l10n.withdrawalPurchaseInfoContent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
