import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/consumer_information_page.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_card.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const germanSections = [
    'Anbieter und Vertragspartner',
    'Leistungsumfang und Testphase',
    'Technische Voraussetzungen',
    'Preise und Abrechnung',
    'Bestellung und Vertragsunterlagen',
    'Vertragsdauer und Vertragsbeendigung',
    'Verbraucherrechte und Unterstützung',
  ];
  const englishSections = [
    'Provider and contracting parties',
    'Service features and trial',
    'Technical requirements',
    'Prices and billing',
    'Ordering and contract documents',
    'Contract duration and termination',
    'Consumer rights and support',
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
        home: const ConsumerInformationPage(),
      ),
    );
    await tester.pumpAndSettle();

    final german = language == 'de';
    final sections = german ? germanSections : englishSections;
    final otherSections = german ? englishSections : germanSections;
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ConsumerInformationPage)),
    )!;

    expect(find.byType(LegalInfoCard), findsNWidgets(7));
    expect(find.byType(LegalInfoRow), findsNWidgets(18));

    for (final section in sections) {
      expect(find.text(section), findsOneWidget);
    }
    for (final section in otherSections) {
      expect(find.text(section), findsNothing);
    }

    expect(find.textContaining(l10n.imprintDeveloperValue), findsOneWidget);
    expect(find.textContaining(l10n.imprintAddressValue), findsOneWidget);
    expect(find.textContaining(l10n.imprintEmailValue), findsOneWidget);

    final contents = [
      l10n.consumerPaddleContent,
      l10n.consumerGooglePlayContent,
      l10n.consumerFeaturesContent,
      l10n.consumerTrialContent,
      l10n.consumerEnvironmentContent,
      l10n.consumerAccessContent,
      l10n.consumerPremiumContent,
      l10n.consumerPaymentContent,
      l10n.consumerContractConclusionContent,
      l10n.consumerCorrectionContent,
      l10n.consumerConfirmationContent,
      l10n.consumerRenewalContent,
      l10n.consumerCancellationContent,
      l10n.consumerWithdrawalContent,
      l10n.consumerDefectsContent,
      l10n.consumerHelpContent,
    ];

    for (final content in contents) {
      expect(content.trim(), isNotEmpty);
      expect(find.text(content), findsOneWidget);
    }

    expect(find.textContaining('Paddle.com Market Limited'), findsOneWidget);
    expect(find.textContaining('Google Commerce Limited'), findsOneWidget);
    expect(find.textContaining(german ? '19,99 €' : '€19.99'), findsOneWidget);
    expect(find.textContaining(german ? '2,49 €' : '€2.49'), findsOneWidget);
    expect(
      find.textContaining(
        german
            ? 'Der FilaLog-Test startet kein kostenpflichtiges Abonnement.'
            : 'The FilaLog trial does not start a paid subscription.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        german
            ? 'Die Löschung des FilaLog-Kontos beendet ein bestehendes Abonnement nicht automatisch.'
            : 'Deleting your FilaLog account does not automatically end an existing subscription.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        german
            ? 'Diese Rechte werden durch die Verbraucherinformationen nicht eingeschränkt.'
            : 'This consumer information does not limit those rights.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('17.12.2026'), findsOneWidget);

    for (final section in sections) {
      final heading = find.text(section);
      await tester.ensureVisible(heading);
      await tester.pumpAndSettle();
      expect(heading.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    final helpTitle = find.text(l10n.consumerHelpTitle);
    await tester.ensureVisible(helpTitle);
    await tester.pumpAndSettle();
    expect(helpTitle.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('German consumer information on narrow light-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.light,
      size: const Size(360, 800),
    );
  });

  testWidgets('English consumer information on narrow dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'en',
      brightness: Brightness.dark,
      size: const Size(360, 800),
    );
  });

  testWidgets('German consumer information on wide dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.dark,
      size: const Size(1280, 900),
    );
  });

  testWidgets('English consumer information with larger text in light mode', (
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
