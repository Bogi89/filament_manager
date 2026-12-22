import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/privacy_policy_page.dart';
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
        home: const PrivacyPolicyPage(),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(PrivacyPolicyPage)),
    )!;

    final headings = [
      l10n.privacyPolicyResponsible,
      l10n.privacyPolicyTechnicalTitle,
      l10n.privacyPolicyStoredDataTitle,
      l10n.privacyPolicyAccountTitle,
      l10n.privacyPolicyPremiumTitle,
      l10n.privacyPolicyMonitoringTitle,
      l10n.privacyPolicyQuestionsTitle,
      l10n.privacyPolicyRecipientsTitle,
      l10n.privacyPolicyRetentionTitle,
      l10n.privacyPolicyRightsTitle,
    ];
    final contents = [
      l10n.privacyPolicyResponsibleName,
      l10n.privacyPolicyContactMissing,
      l10n.privacyPolicyHostingContent,
      l10n.privacyPolicyAppCheckContent,
      l10n.privacyPolicyExternalResourcesContent,
      l10n.privacyPolicyLocalDataContent,
      l10n.privacyPolicyGuestModeContent,
      l10n.privacyPolicyDeviceStorageContent,
      l10n.privacyPolicyUserAccountContent,
      l10n.privacyPolicyGoogleSignInContent,
      l10n.privacyPolicySyncContent,
      l10n.privacyPolicyPaddleContent,
      l10n.privacyPolicyGooglePlayContent,
      l10n.privacyPolicyPaymentPurposeContent,
      l10n.privacyPolicyHistoricalStatsContent,
      l10n.privacyPolicyMonitoringV2Content,
      l10n.privacyPolicyQuestionsContactContent,
      l10n.privacyPolicyDirectWithdrawalContent,
      l10n.privacyPolicyNoSharingContent,
      l10n.privacyPolicyRegionsContent,
      l10n.privacyPolicyProviderPrivacyContent,
      l10n.privacyPolicyRetentionGeneralContent,
      l10n.privacyPolicyAccountDeletionContent,
      l10n.privacyPolicyRemainingDataContent,
      l10n.privacyPolicyRightsContent,
      l10n.privacyPolicyObjectionContent,
      l10n.privacyPolicyAutomatedAccessContent,
      l10n.privacyPolicyComplaintContent,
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

  testWidgets('German privacy policy show all sections and are scrollable on mobile',
      (tester) async {
    await checkPage(
      tester,
      language: 'de',
      brightness: Brightness.light,
      size: const Size(360, 800),
    );
  });

  testWidgets('English privacy policy show all sections in dark mode with larger text',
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
