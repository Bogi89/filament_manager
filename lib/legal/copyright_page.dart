import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'legal_page_template.dart';
import 'widgets/legal_info_card.dart';

class CopyrightPage extends StatelessWidget {
  const CopyrightPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.copyright,
      lastUpdated: '16.12.2026',
      child: Column(
        children: [
          LegalInfoCard(
            icon: Icons.copyright_outlined,
            title: l10n.copyrightRightsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.copyrightAppTitle),
                  subtitle: Text(l10n.copyrightAppContent),
                ),

                const Divider(),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.copyrightUsageTitle),
                  subtitle: Text(l10n.copyrightUsageContent),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          LegalInfoCard(
            icon: Icons.image_outlined,
            title: l10n.copyrightGraphicsContentTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.copyrightOwnContentTitle),
                  subtitle: Text(l10n.copyrightOwnContentContent),
                ),

                const Divider(),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.copyrightThirdPartyTitle),
                  subtitle: Text(l10n.copyrightThirdPartyContent),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          LegalInfoCard(
            icon: Icons.inventory_2_outlined,
            title: l10n.copyrightCatalogTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.copyrightDatabaseTitle),
                  subtitle: Text(l10n.copyrightDatabaseContent),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.copyrightTrademarksTitle),
                  subtitle: Text(l10n.copyrightTrademarksContent),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.person_outline,
            title: l10n.copyrightUserDataTitle,
            child: Text(l10n.copyrightUserDataContent),
          ),
          const SizedBox(height: 20),

          LegalInfoCard(
            icon: Icons.gavel_outlined,
            title: l10n.copyrightLicenseNoticeTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.copyrightOpenSourceTitle),
                  subtitle: Text(l10n.copyrightOpenSourceContent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
