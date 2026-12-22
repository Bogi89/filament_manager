import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'legal_page_template.dart';
import 'widgets/google_sans_license.dart';
import 'widgets/legal_info_card.dart';
import 'widgets/spoolman_license_notice.dart';

class ImageCreditsPage extends StatelessWidget {
  const ImageCreditsPage({super.key});

  static const _flagSourceUrl = 'https://flagpedia.net/download';
  static const _googleLogoSourceUrl =
      'https://developers.google.com/static/identity/images/g-logo.png';
  static const _googleBrandingUrl =
      'https://developers.google.com/identity/branding-guidelines';
  static const _spoolmanSourceUrl = 'https://github.com/Donkie/SpoolmanDB';
  static const _spoolmanLicenseUrl =
      'https://github.com/Donkie/SpoolmanDB/blob/main/LICENSE';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageTemplate(
      title: l10n.imageCredits,
      lastUpdated: '17.12.2026',
      child: Column(
        children: [
          LegalInfoCard(
            icon: Icons.image_outlined,
            title: l10n.imageCreditsGraphicsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CreditEntry(
                  title: l10n.imageCreditsOwnGraphicsTitle,
                  content: l10n.imageCreditsOwnGraphicsContent,
                ),
                const Divider(),
                _CreditEntry(
                  title: l10n.imageCreditsAppIconsTitle,
                  content: l10n.imageCreditsAppIconsContent,
                ),
                const Divider(),
                _CreditEntry(
                  title: l10n.imageCreditsFlagsTitle,
                  content: l10n.imageCreditsFlagsContent,
                ),
                _SourceReference(
                  label: l10n.imageCreditsFlagsSource,
                  urls: const [_flagSourceUrl],
                ),
                const Divider(),
                _CreditEntry(
                  title: l10n.imageCreditsGoogleTitle,
                  content: l10n.imageCreditsGoogleContent,
                ),
                _SourceReference(
                  label: l10n.imageCreditsGoogleSource,
                  urls: const [_googleBrandingUrl, _googleLogoSourceUrl],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.palette_outlined,
            title: l10n.imageCreditsColorsDesignTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CreditEntry(
                  title: l10n.imageCreditsInterfaceTitle,
                  content: l10n.imageCreditsInterfaceContent,
                ),
                const Divider(),
                _CreditEntry(
                  title: l10n.imageCreditsBrandsTitle,
                  content: l10n.imageCreditsBrandsContent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.inventory_2_outlined,
            title: l10n.imageCreditsCatalogTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.imageCreditsCatalogContent),
                const SizedBox(height: 16),
                _SourceReference(
                  label: l10n.imageCreditsCatalogSource,
                  urls: const [_spoolmanSourceUrl, _spoolmanLicenseUrl],
                ),
                const Divider(),
                const SpoolmanLicenseNotice(),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.code,
            title: l10n.imageCreditsSoftwareTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.imageCreditsSoftwareContent),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    GoogleSansLicense.register();
                    showLicensePage(
                      context: context,
                      applicationName: 'FilaLog',
                    );
                  },
                  icon: const Icon(Icons.description_outlined),
                  label: Text(l10n.openSourceLicenses),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LegalInfoCard(
            icon: Icons.info_outline,
            title: l10n.imageCreditsNoticeTitle,
            child: _CreditEntry(
              title: l10n.imageCreditsUpdateTitle,
              content: l10n.imageCreditsUpdateContent,
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditEntry extends StatelessWidget {
  const _CreditEntry({required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(content),
    );
  }
}

class _SourceReference extends StatelessWidget {
  const _SourceReference({required this.label, required this.urls});

  final String label;
  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        for (final url in urls) ...[
          const SizedBox(height: 4),
          SelectableText(url),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}
