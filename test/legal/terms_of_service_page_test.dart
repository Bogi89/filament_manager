import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/terms_of_service_page.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_card.dart';
import 'package:filament_manager_v2/legal/widgets/legal_info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
        home: const TermsOfServicePage(),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(TermsOfServicePage)),
    )!;

    final headings = [
      l10n.termsOfServiceScope,
      l10n.termsOfServiceMembership,
      l10n.termsOfServiceUserObligations,
      l10n.termsOfServiceLicensesRights,
      l10n.termsOfServiceChanges,
      l10n.termsOfServiceFinalProvisions,
    ];
    final contents = [
      l10n.termsOfServiceProviderContent,
      l10n.termsOfServiceAppUsageContent,
      l10n.termsOfServiceAgreementContent,
      l10n.termsOfServiceTrialContent,
      l10n.termsOfServicePurchaseContent,
      l10n.termsOfServiceDurationContent,
      l10n.termsOfServiceCancellationContent,
      l10n.termsOfServiceAccountContent,
      l10n.termsOfServiceResponsibilityContent,
      l10n.termsOfServiceMisuseContent,
      l10n.termsOfServiceDeletionContent,
      l10n.termsOfServiceCopyrightContent,
      l10n.termsOfServiceNoDistributionContent,
      l10n.termsOfServiceUserDataContent,
      l10n.termsOfServiceUpdatesContent,
      l10n.termsOfServiceConsumerRightsContent,
      l10n.termsOfServiceLiabilityContent,
      l10n.termsOfServiceSupportContent,
      l10n.termsOfServiceApplicableLawContent,
    ];

    expect(find.byType(LegalInfoCard), findsNWidgets(headings.length));
    expect(find.byType(LegalInfoRow), findsNWidgets(contents.length));
    expect(find.textContaining('18.12.2026'), findsOneWidget);
    expect(
      tester.widgetList<LegalInfoRow>(find.byType(LegalInfoRow))
          .map((row) => row.value),
      orderedEquals(contents),
    );
    for (final content in contents) {
      expect(content.trim(), isNotEmpty);
      expect(find.text(content), findsOneWidget);
    }
    for (final heading in headings) {
      final target = find.text(heading);
      expect(target, findsOneWidget);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      expect(target.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    expect(tester.takeException(), isNull);
  }

  testWidgets('German terms show all sections and are scrollable on mobile',
      (tester) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.light,
      size: const Size(360, 800),
    );
  });

  testWidgets('English terms show all sections in dark mode with larger text',
      (tester) async {
    await checkPage(
      tester,
      language: 'en',
      brightness: Brightness.dark,
      size: const Size(360, 800),
      textScale: 1.3,
    );
  });
}
