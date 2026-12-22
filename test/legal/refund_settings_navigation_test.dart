import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/refund_policy_page.dart';
import 'package:filament_manager_v2/widgets/settings/expandable_settings_card.dart';
import 'package:filament_manager_v2/widgets/settings/refund_policy_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> checkNavigation(
    WidgetTester tester, {
    required String language,
    required Brightness brightness,
    required String sectionTitle,
    required String refundTitle,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          body: ListView(
            children: [
              ExpandableSettingsCard(
                title: sectionTitle,
                icon: Icons.gavel_outlined,
                child: const RefundPolicyLink(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RefundPolicyPage), findsNothing);
    final section = find.text(sectionTitle);
    expect(section, findsOneWidget);
    await tester.tap(section);
    await tester.pumpAndSettle();

    final link = find.widgetWithText(ListTile, refundTitle);
    expect(link.hitTestable(), findsOneWidget);
    expect(tester.widget<ListTile>(link).onTap, isNotNull);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.byType(RefundPolicyPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(refundTitle),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    // WidgetTester.pageBack searches for the English tooltip 'Back'.
    // Find the actual Material back button regardless of the active locale.
    final backButton = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(BackButton),
    );
    expect(backButton.hitTestable(), findsOneWidget);
    await tester.tap(backButton);
    await tester.pumpAndSettle();
    expect(find.byType(RefundPolicyPage), findsNothing);
    expect(link.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('German refund settings link opens the policy and returns', (
    tester,
  ) async {
    await checkNavigation(
      tester,
      language: 'de',
      brightness: Brightness.light,
      sectionTitle: 'Rechtliches',
      refundTitle: 'Rückerstattungsrichtlinie',
    );
  });

  testWidgets('English refund settings link opens the policy and returns', (
    tester,
  ) async {
    await checkNavigation(
      tester,
      language: 'en',
      brightness: Brightness.dark,
      sectionTitle: 'Legal',
      refundTitle: 'Refund Policy',
    );
  });
}
