import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'legal_page_template.dart';
import 'widgets/legal_info_card.dart';
import 'widgets/legal_info_row.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.privacyPolicy,
      lastUpdated: l10n.privacyPolicyUpdated,
      child: Column(
        children: [
          LegalInfoCard(
            icon: Icons.person_outline,
            title: l10n.privacyPolicyResponsible,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyResponsibleLabel,
                  value: l10n.privacyPolicyResponsibleName,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyContact,
                  value: l10n.privacyPolicyContactMissing,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.cloud_outlined,
            title: l10n.privacyPolicyTechnicalTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyHostingTitle,
                  value: l10n.privacyPolicyHostingContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyAppCheckTitle,
                  value: l10n.privacyPolicyAppCheckContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyExternalResourcesTitle,
                  value: l10n.privacyPolicyExternalResourcesContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.storage_outlined,
            title: l10n.privacyPolicyStoredDataTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyLocalDataTitle,
                  value: l10n.privacyPolicyLocalDataContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyGuestModeTitle,
                  value: l10n.privacyPolicyGuestModeContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyDeviceStorageTitle,
                  value: l10n.privacyPolicyDeviceStorageContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.manage_accounts_outlined,
            title: l10n.privacyPolicyAccountTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyUserAccountTitle,
                  value: l10n.privacyPolicyUserAccountContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyGoogleSignInTitle,
                  value: l10n.privacyPolicyGoogleSignInContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicySyncTitle,
                  value: l10n.privacyPolicySyncContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.workspace_premium_outlined,
            title: l10n.privacyPolicyPremiumTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyPaddleTitle,
                  value: l10n.privacyPolicyPaddleContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyGooglePlayTitle,
                  value: l10n.privacyPolicyGooglePlayContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyPaymentPurposeTitle,
                  value: l10n.privacyPolicyPaymentPurposeContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.analytics_outlined,
            title: l10n.privacyPolicyMonitoringTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyHistoricalStatsTitle,
                  value: l10n.privacyPolicyHistoricalStatsContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyMonitoringV2Title,
                  value: l10n.privacyPolicyMonitoringV2Content,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.mail_outline,
            title: l10n.privacyPolicyQuestionsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyQuestionsContactTitle,
                  value: l10n.privacyPolicyQuestionsContactContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyDirectWithdrawalTitle,
                  value: l10n.privacyPolicyDirectWithdrawalContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.public,
            title: l10n.privacyPolicyRecipientsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyNoSharingTitle,
                  value: l10n.privacyPolicyNoSharingContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyRegionsTitle,
                  value: l10n.privacyPolicyRegionsContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyProviderPrivacyTitle,
                  value: l10n.privacyPolicyProviderPrivacyContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.delete_outline,
            title: l10n.privacyPolicyRetentionTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyRetentionGeneralTitle,
                  value: l10n.privacyPolicyRetentionGeneralContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyAccountDeletionTitle,
                  value: l10n.privacyPolicyAccountDeletionContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyRemainingDataTitle,
                  value: l10n.privacyPolicyRemainingDataContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.verified_user_outlined,
            title: l10n.privacyPolicyRightsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.privacyPolicyRightsLabel,
                  value: l10n.privacyPolicyRightsContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyObjectionTitle,
                  value: l10n.privacyPolicyObjectionContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyAutomatedAccessTitle,
                  value: l10n.privacyPolicyAutomatedAccessContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.privacyPolicyComplaintTitle,
                  value: l10n.privacyPolicyComplaintContent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
