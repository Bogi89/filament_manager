import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'legal_page_template.dart';
import 'widgets/legal_info_card.dart';
import 'widgets/legal_info_row.dart';

class LiabilityPage extends StatelessWidget {
  const LiabilityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.liabilityTitle,
      lastUpdated: '17.12.2026',
      child: Column(
        children: [
          LegalInfoCard(
            icon: Icons.inventory_2_outlined,
            title: l10n.liabilityContentTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.liabilityCatalogTitle,
                  value: l10n.liabilityCatalogContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.liabilityStockTitle,
                  value: l10n.liabilityStockContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.calculate_outlined,
            title: l10n.liabilityCalculationTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.liabilityCostEstimateTitle,
                  value: l10n.liabilityCostEstimateContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.liabilityPricingTitle,
                  value: l10n.liabilityPricingContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.warning_amber_outlined,
            title: l10n.liabilityUsageTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.liabilityGeneralInformationTitle,
                  value: l10n.liabilityGeneralInformationContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.liabilityPrintSafetyTitle,
                  value: l10n.liabilityPrintSafetyContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.cloud_outlined,
            title: l10n.liabilityDataTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.liabilityAvailabilityTitle,
                  value: l10n.liabilityAvailabilityContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.liabilityBackupTitle,
                  value: l10n.liabilityBackupContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.link_outlined,
            title: l10n.liabilityExternalContentTitle,
            child: LegalInfoRow(
              title: l10n.liabilityExternalLinksTitle,
              value: l10n.liabilityExternalLinksContent,
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.gpp_good_outlined,
            title: l10n.liabilityLegalTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegalInfoRow(
                  title: l10n.liabilityScopeTitle,
                  value: l10n.liabilityScopeContent,
                ),
                const Divider(),
                LegalInfoRow(
                  title: l10n.liabilityConsumerRightsTitle,
                  value: l10n.liabilityConsumerRightsContent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
