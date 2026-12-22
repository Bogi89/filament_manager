import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/liability_page.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_card.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const germanSections = [
    'Filament- und Bestandsdaten',
    'Druckkosten und Kalkulation',
    '3D-Druck und Sicherheit',
    'Verfügbarkeit und Datensicherung',
    'Externe Inhalte',
    'Haftung und gesetzliche Ansprüche',
  ];

  const englishSections = [
    'Filament and inventory data',
    'Print costs and calculations',
    '3D printing and safety',
    'Availability and data backups',
    'External content',
    'Liability and statutory rights',
  ];

  Future<void> checkPage(
    WidgetTester tester, {
    required String language,
    required Brightness brightness,
    required Size size,
    double textScale = 1.0,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const LiabilityPage(),
      ),
    );
    await tester.pumpAndSettle();

    final german = language == 'de';
    final sections = german ? germanSections : englishSections;
    final otherSections = german ? englishSections : germanSections;
    final context = tester.element(find.byType(LiabilityPage));
    final l10n = AppLocalizations.of(context)!;

    expect(find.byType(LegalInfoCard), findsNWidgets(6));
    expect(find.byType(LegalInfoRow), findsNWidgets(11));

    for (final section in sections) {
      expect(find.text(section), findsOneWidget);
    }
    for (final section in otherSections) {
      expect(find.text(section), findsNothing);
    }

    final importantContents = [
      l10n.liabilityCatalogContent,
      l10n.liabilityStockContent,
      l10n.liabilityCostEstimateContent,
      l10n.liabilityPricingContent,
      l10n.liabilityGeneralInformationContent,
      l10n.liabilityPrintSafetyContent,
      l10n.liabilityAvailabilityContent,
      l10n.liabilityBackupContent,
      l10n.liabilityExternalLinksContent,
      l10n.liabilityScopeContent,
      l10n.liabilityConsumerRightsContent,
    ];

    for (final content in importantContents) {
      expect(content.trim(), isNotEmpty);
      expect(find.text(content), findsOneWidget);
    }

    expect(find.text('Keine Gewähr'), findsNothing);
    expect(find.text('No Warranty'), findsNothing);
    expect(
      find.textContaining(
        german
            ? 'Diese Hinweise enthalten keinen Haftungsausschluss'
            : 'These notices do not exclude liability',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        german
            ? 'Deine gesetzlichen Verbraucherrechte bleiben unberührt.'
            : 'Your statutory consumer rights remain unaffected.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('17.12.2026'), findsOneWidget);

    // Every section must be reachable, including the final consumer rights.
    for (final section in sections) {
      final heading = find.text(section);
      await tester.ensureVisible(heading);
      await tester.pumpAndSettle();
      expect(heading.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    final rightsTitle = find.text(l10n.liabilityConsumerRightsTitle);
    await tester.ensureVisible(rightsTitle);
    await tester.pumpAndSettle();
    expect(rightsTitle.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('German liability notices on narrow light-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.light,
      size: const Size(360, 800),
    );
  });

  testWidgets('English liability notices on narrow dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'en',
      brightness: Brightness.dark,
      size: const Size(360, 800),
    );
  });

  testWidgets('German liability notices on wide dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.dark,
      size: const Size(1280, 900),
    );
  });

  testWidgets('English liability notices with larger text in light mode', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'en',
      brightness: Brightness.light,
      size: const Size(360, 800),
      textScale: 1.3,
    );
  });
}
