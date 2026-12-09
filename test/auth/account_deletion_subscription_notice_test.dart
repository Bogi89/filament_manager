import 'package:filament_manager_v2/auth/pages/delete_account_page.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/deletion_subscription_notice.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const requirements = <String, List<String>>{
    'de': [
      'nicht automatisch gekündigt',
      'eigenständig beim jeweiligen Anbieter kündigen',
      'Abonnementverwaltung im Google Play Store',
      'Abonnementverwaltung von Paddle',
      'weiterhin kostenpflichtig verlängern',
      'vor der Kontolöschung zu kündigen',
    ],
    'en': [
      'does not automatically cancel',
      'cancel your subscription separately',
      'subscription management in the Google Play Store',
      'Paddle’s subscription management',
      'continue to renew and incur charges',
      'before deleting your account',
    ],
  };

  for (final entry in requirements.entries) {
    testWidgets('cancellation notice retains required content (${entry.key})',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        locale: Locale(entry.key),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: DeleteAccountPage(createController: () {
          throw StateError('No account in isolated test');
        }),
      ));
      await tester.pumpAndSettle();
      final finder = find.byType(DeletionSubscriptionNotice);
      expect(finder, findsOneWidget);
      final notice = tester.widget<DeletionSubscriptionNotice>(finder);
      for (final phrase in entry.value) {
        expect(notice.message, contains(phrase), reason: 'Missing: $phrase');
      }
      expect(find.descendant(of: finder, matching: find.text(notice.message)),
          findsOneWidget);
      expect(find.descendant(of: finder, matching: find.text(notice.title)),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
