import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/refund_policy_page.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_card.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const germanSections = [
    'Grundlagen und Erstattungsansprüche',
    'Web-Version über Paddle',
    'Android über Google Play',
    'Kündigung und anteilige Erstattung',
    'Gesetzliche Verbraucherrechte',
    'Bearbeitung und Auswirkungen',
    'Fragen und Unterstützung',
  ];
  const englishSections = [
    'Refunds and entitlements',
    'Web version through Paddle',
    'Android through Google Play',
    'Cancellation and partial refunds',
    'Statutory consumer rights',
    'Processing and effects',
    'Questions and support',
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
        home: const RefundPolicyPage(),
      ),
    );
    await tester.pumpAndSettle();

    final german = language == 'de';
    final sections = german ? germanSections : englishSections;
    final otherSections = german ? englishSections : germanSections;
    final l10n = AppLocalizations.of(
      tester.element(find.byType(RefundPolicyPage)),
    )!;

    expect(find.byType(LegalInfoCard), findsNWidgets(7));
    expect(find.byType(LegalInfoRow), findsNWidgets(15));

    for (final section in sections) {
      expect(find.text(section), findsOneWidget);
    }
    for (final section in otherSections) {
      expect(find.text(section), findsNothing);
    }

    final contents = [
      l10n.refundScopeContent,
      l10n.refundTrialContent,
      l10n.refundWebRequestContent,
      l10n.refundWebDiscretionaryContent,
      l10n.refundAndroidRequestContent,
      l10n.refundAndroidTermsContent,
      l10n.refundOrdinaryCancellationContent,
      l10n.refundGooglePartialContent,
      l10n.refundPaddlePartialContent,
      l10n.refundWithdrawalContent,
      l10n.refundDefectsContent,
      l10n.refundPaymentContent,
      l10n.refundEntitlementContent,
      l10n.refundContactContent,
      l10n.refundReceiptContent,
    ];

    for (final content in contents) {
      expect(content.trim(), isNotEmpty);
      expect(find.text(content), findsOneWidget);
    }

    expect(
      find.textContaining(german ? '1. März 2022' : '1 March 2022'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        german
            ? 'allein garantiert keine Erstattung.'
            : 'alone does not guarantee a refund.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        german
            ? 'löst keine automatische Rückerstattung aus.'
            : 'or trigger a refund.',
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

    final helpTitle = find.text(l10n.refundReceiptTitle);
    await tester.ensureVisible(helpTitle);
    await tester.pumpAndSettle();
    expect(helpTitle.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('German refund information on narrow light-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.light,
      size: const Size(360, 800),
    );
  });

  testWidgets('English refund information on narrow dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'en',
      brightness: Brightness.dark,
      size: const Size(360, 800),
    );
  });

  testWidgets('German refund information on wide dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.dark,
      size: const Size(1280, 900),
    );
  });

  testWidgets('English refund information with larger text in light mode', (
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
