import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/premium_page.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_card.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_row.dart';
import 'package:filament_manager_v2/widgets/subscription_cancellation_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const germanSections = [
    'Premium und Testphase',
    'Tarife und Abrechnung',
    'Kauf und Freischaltung',
    'Laufzeit und Verlängerung',
    'Kündigung und Abonnementverwaltung',
    'Verbraucherrechte und Hilfe',
  ];
  const englishSections = [
    'Premium and trial',
    'Plans and billing',
    'Purchase and activation',
    'Duration and renewal',
    'Cancellation and subscription management',
    'Consumer rights and help',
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
        home: const PremiumPage(),
      ),
    );
    await tester.pumpAndSettle();

    final german = language == 'de';
    final sections = german ? germanSections : englishSections;
    final otherSections = german ? englishSections : germanSections;
    final l10n = AppLocalizations.of(
      tester.element(find.byType(PremiumPage)),
    )!;

    expect(find.byType(LegalInfoCard), findsNWidgets(6));
    expect(find.byType(LegalInfoRow), findsNWidgets(18));

    for (final section in sections) {
      expect(find.text(section), findsOneWidget);
    }
    for (final section in otherSections) {
      expect(find.text(section), findsNothing);
    }

    final contents = [
      l10n.premiumContent,
      l10n.premiumSevenDayTrialContent,
      l10n.premiumAfterTrialContent,
      l10n.premiumWebPlanContent,
      l10n.premiumAndroidPlanContent,
      l10n.premiumTotalPriceContent,
      l10n.premiumPaymentProcessingContent,
      l10n.premiumActivationContent,
      l10n.premiumRestorationContent,
      l10n.premiumDurationContent,
      l10n.premiumPaymentStatusContent,
      l10n.premiumCancellationContent,
      l10n.premiumGoogleEarlyCancellationContent,
      l10n.premiumPaddleEarlyCancellationContent,
      l10n.premiumDeletionContent,
      l10n.premiumRefundContent,
      l10n.premiumUpdatesContent,
      l10n.premiumSupportContent,
    ];

    for (final content in contents) {
      expect(content.trim(), isNotEmpty);
      expect(find.text(content), findsOneWidget);
    }

    expect(find.textContaining(german ? '19,99 €' : '€19.99'), findsNWidgets(2));
    expect(find.textContaining(german ? '2,49 €' : '€2.49'), findsOneWidget);
    expect(
      find.textContaining(
        german
            ? 'und wandelt sich nicht automatisch in ein solches um.'
            : 'does not automatically convert into one.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        german ? '1. März 2022' : '1 March 2022',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        german
            ? 'Gesetzliche Beendigungs- und Erstattungsrechte bleiben unberührt.'
            : 'Statutory termination and refund rights remain unaffected.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        german
            ? 'kündigen ein bestehendes Abonnement nicht automatisch.'
            : 'does not automatically cancel an existing subscription.',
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

    // Verify the existing cancellation link is reachable and enabled,
    // without launching the external site or executing a cancellation.
    final cancellation = find.byType(SubscriptionCancellationLink);
    expect(cancellation, findsOneWidget);
    final button = find.descendant(
      of: cancellation,
      matching: find.byType(TextButton),
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(button.hitTestable(), findsOneWidget);
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
    expect(tester.takeException(), isNull);

    final helpTitle = find.text(l10n.premiumSupportTitle);
    await tester.ensureVisible(helpTitle);
    await tester.pumpAndSettle();
    expect(helpTitle.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('German Premium information on narrow light-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.light,
      size: const Size(360, 800),
    );
  });

  testWidgets('English Premium information on narrow dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'en',
      brightness: Brightness.dark,
      size: const Size(360, 800),
    );
  });

  testWidgets('German Premium information on wide dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.dark,
      size: const Size(1280, 900),
    );
  });

  testWidgets('English Premium information with larger text in light mode', (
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
