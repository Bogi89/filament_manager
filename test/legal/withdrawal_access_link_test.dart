import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/widgets/withdrawal_access_panel.dart';
import 'package:filament_manager_v2/legal/widgets/withdrawal_provider_link.dart';
import 'package:filament_manager_v2/legal/withdrawal_page.dart';
import 'package:filament_manager_v2/widgets/withdrawal_access_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['de', 'en']) {
    testWidgets('Public withdrawal entry and return ($language)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: WithdrawalAccessLink()),
        ),
      );
      await tester.pumpAndSettle();
      final entry = find.byType(WithdrawalAccessLink);
      final l10n = AppLocalizations.of(tester.element(entry))!;
      expect(find.text(l10n.withdrawalAccessAction), findsOneWidget);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byType(WithdrawalPage), findsOneWidget);
      final panel = find.byType(WithdrawalAccessPanel);
      expect(panel, findsOneWidget);
      await tester.ensureVisible(find.text(l10n.withdrawalGoogleFormLink));
      await tester.pumpAndSettle();
      expect(find.text(l10n.withdrawalGoogleFormLink).hitTestable(), findsOneWidget);
      expect(find.text(l10n.withdrawalOwnContactHint), findsOneWidget);
      final page = find.byType(WithdrawalPage);
      Navigator.of(tester.element(page)).pop();
      await tester.pumpAndSettle();
      expect(entry, findsOneWidget);
      expect(page, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Provider choices use only public destinations ($language)', (
      tester,
    ) async {
      final opened = <Uri>[];
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: WithdrawalAccessPanel(
                launcher: (uri) async {
                  opened.add(uri);
                  return true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final links = find.byType(WithdrawalProviderLink);
      expect(links, findsNWidgets(4));
      final destinations = [
        'https://customer-portal.paddle.com/cpl_01m1czw1hmjh7vwj8q9vfcfek8',
        'https://support.google.com/googleplay/contact/withdrawal_form?ctx=7659581&hl=$language',
        'https://support.google.com/googleplay/answer/15576634?hl=$language',
        'mailto:support@filalog.de',
      ].map(Uri.parse).toList();
      expect(opened, isEmpty);
      for (var index = 0; index < destinations.length; index++) {
        final link = links.at(index);
        await tester.ensureVisible(link);
        await tester.pumpAndSettle();
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(opened.last, destinations[index]);
      }
      expect(opened, destinations);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
