import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'legal_page_template.dart';
import 'widgets/legal_info_card.dart';
import 'widgets/legal_info_row.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.termsOfService,
      lastUpdated: '18.12.2026',
      child: Column(
        children: [
          LegalInfoCard(
            icon: Icons.description_outlined,
            title: l10n.termsOfServiceScope,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.termsOfServiceProviderTitle,
                  value: l10n.termsOfServiceProviderContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceAppUsageTitle,
                  value: l10n.termsOfServiceAppUsageContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceAgreementTitle,
                  value: l10n.termsOfServiceAgreementContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.workspace_premium_outlined,
            title: l10n.termsOfServiceMembership,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.termsOfServiceTrialTitle,
                  value: l10n.termsOfServiceTrialContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServicePurchaseTitle,
                  value: l10n.termsOfServicePurchaseContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceDurationTitle,
                  value: l10n.termsOfServiceDurationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceCancellationTitle,
                  value: l10n.termsOfServiceCancellationContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.person_outline,
            title: l10n.termsOfServiceUserObligations,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.termsOfServiceAccountTitle,
                  value: l10n.termsOfServiceAccountContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceResponsibilityTitle,
                  value: l10n.termsOfServiceResponsibilityContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceMisuseTitle,
                  value: l10n.termsOfServiceMisuseContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceDeletionTitle,
                  value: l10n.termsOfServiceDeletionContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.copyright_outlined,
            title: l10n.termsOfServiceLicensesRights,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.termsOfServiceCopyrightTitle,
                  value: l10n.termsOfServiceCopyrightContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceNoDistributionTitle,
                  value: l10n.termsOfServiceNoDistributionContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceUserDataTitle,
                  value: l10n.termsOfServiceUserDataContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.update_outlined,
            title: l10n.termsOfServiceChanges,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.termsOfServiceUpdatesTitle,
                  value: l10n.termsOfServiceUpdatesContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceConsumerRightsTitle,
                  value: l10n.termsOfServiceConsumerRightsContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.gavel_outlined,
            title: l10n.termsOfServiceFinalProvisions,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.termsOfServiceLiabilityTitle,
                  value: l10n.termsOfServiceLiabilityContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceSupportTitle,
                  value: l10n.termsOfServiceSupportContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.termsOfServiceApplicableLawTitle,
                  value: l10n.termsOfServiceApplicableLawContent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
