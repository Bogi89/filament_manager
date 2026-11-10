import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../widgets/common/help_page_template.dart';

class WhatsNewPage extends StatelessWidget {
  const WhatsNewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return HelpPageTemplate(
      title: l10n.whatsNew,
      introduction: l10n.whatsNewIntroduction,
      children: [
        HelpSectionCard(
          icon: Icons.new_releases_outlined,
          title: l10n.whatsNewVersion121,
          content: l10n.whatsNewVersion121Content,
        ),
        HelpSectionCard(
          icon: Icons.new_releases_outlined,
          title: l10n.whatsNewVersion120,
          content: l10n.whatsNewVersion120Content,
        ),
        HelpSectionCard(
          icon: Icons.new_releases_outlined,
          title: l10n.whatsNewVersion111,
          content: l10n.whatsNewVersion111Content,
        ),
        HelpSectionCard(
          icon: Icons.new_releases_outlined,
          title: l10n.whatsNewVersion110,
          content: l10n.whatsNewVersion110Content,
        ),
        HelpSectionCard(
          icon: Icons.new_releases_outlined,
          title: l10n.whatsNewVersion100,
          content: l10n.whatsNewVersion100Content,
        ),
        HelpTipCard(text: l10n.whatsNewTip),
      ],
    );
  }
}
