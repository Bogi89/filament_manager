import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/withdrawal_page.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_card.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_row.dart';
import 'package:filament_manager_v2/legal/widgets/withdrawal_provider_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const germanSections = [
    'Widerruf erklären',
    'Vertragspartner und Widerrufswege',
    'Widerrufsrecht und Frist',
    'Digitale Leistungen und Leistungsbeginn',
    'Folgen eines wirksamen Widerrufs',
    'Muster-Widerrufsformular',
    'Weitere Informationen',
  ];
  const englishSections = [
    'Exercising your right of withdrawal',
    'Contracting parties and withdrawal channels',
    'Right of withdrawal and time limit',
    'Digital services and commencement of performance',
    'Effects of a valid withdrawal',
    'Model withdrawal form',
    'Further information',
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
        home: const WithdrawalPage(),
      ),
    );
    await tester.pumpAndSettle();

    final german = language == 'de';
    final sections = german ? germanSections : englishSections;
    final otherSections = german ? englishSections : germanSections;
    final l10n = AppLocalizations.of(
      tester.element(find.byType(WithdrawalPage)),
    )!;

    expect(find.byType(LegalInfoCard), findsNWidgets(8));
    expect(find.byType(LegalInfoRow), findsNWidgets(16));

    for (final section in sections) {
      expect(find.text(section), findsOneWidget);
    }
    for (final section in otherSections) {
      expect(find.text(section), findsNothing);
    }

    final contents = [
      l10n.withdrawalDeclarationContent,
      l10n.withdrawalElectronicContent,
      l10n.withdrawalPaddleContent,
      l10n.withdrawalGoogleContent,
      l10n.withdrawalFilaLogContent,
      l10n.withdrawalPeriodContent,
      l10n.withdrawalDeadlineContent,
      l10n.withdrawalTrialContent,
      l10n.withdrawalDigitalServiceContent,
      l10n.withdrawalEarlyExpiryContent,
      l10n.withdrawalDigitalContentContent,
      l10n.withdrawalRepaymentContent,
      l10n.withdrawalCompensationContent,
      l10n.withdrawalAccessContent,
      l10n.withdrawalModelContent,
      l10n.withdrawalPurchaseInfoContent,
    ];

    for (final content in contents) {
      expect(content.trim(), isNotEmpty);
      expect(find.text(content), findsOneWidget);
    }

    expect(find.text(l10n.withdrawalPaddleLink), findsOneWidget);
    expect(find.text(l10n.withdrawalGoogleLink), findsOneWidget);
    expect(find.text(l10n.withdrawalGoogleFormLink), findsOneWidget);
    expect(find.text(l10n.withdrawalEmailLink), findsOneWidget);
    final links = tester.widgetList<WithdrawalProviderLink>(
      find.byType(WithdrawalProviderLink),
    ).toList();
    expect(links.map((link) => link.uri.toString()), [
      'https://customer-portal.paddle.com/cpl_01m1czw1hmjh7vwj8q9vfcfek8',
      'https://support.google.com/googleplay/contact/withdrawal_form?ctx=7659581&hl=$language',
      'https://support.google.com/googleplay/answer/15576634?hl=$language',
      'mailto:support@filalog.de',
    ]);
    expect(find.textContaining('18.12.2026'), findsOneWidget);

    for (final section in sections) {
      final heading = find.text(section);
      await tester.ensureVisible(heading);
      await tester.pumpAndSettle();
      expect(heading.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    final helpTitle = find.text(l10n.withdrawalPurchaseInfoTitle);
    await tester.ensureVisible(helpTitle);
    await tester.pumpAndSettle();
    expect(helpTitle.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('German withdrawal information on narrow light-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.light,
      size: const Size(360, 800),
    );
  });

  testWidgets('English withdrawal information on narrow dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'en',
      brightness: Brightness.dark,
      size: const Size(360, 800),
    );
  });

  testWidgets('German withdrawal information on wide dark-mode screen', (
    tester,
  ) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.dark,
      size: const Size(1280, 900),
    );
  });

  testWidgets('English withdrawal information with larger text in light mode', (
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

  testWidgets('Provider link invokes its launcher and reports failure', (
    tester,
  ) async {
    final uri = Uri.https('example.com', '/withdrawal');
    final opened = <Uri>[];
    var succeed = true;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: WithdrawalProviderLink(
            label: 'Test',
            uri: uri,
            launcher: (target) async {
              opened.add(target);
              return succeed;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test'));
    await tester.pumpAndSettle();
    expect(opened, [uri]);
    expect(find.byType(SnackBar), findsNothing);

    succeed = false;
    await tester.tap(find.text('Test'));
    await tester.pumpAndSettle();
    expect(opened, [uri, uri]);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(WithdrawalProviderLink)),
    )!;
    expect(find.text(l10n.withdrawalLinkError), findsOneWidget);
  });
}
