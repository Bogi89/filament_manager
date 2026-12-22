import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/image_credits_page.dart';
import 'package:filament_manager_v2/legal/widgets/spoolman_license_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester, String language) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ImageCreditsPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('German image credits identify sources and show the MIT notice', (
    tester,
  ) async {
    await pumpPage(tester, 'de');
    expect(find.text('Google-Anmeldung'), findsOneWidget);
    expect(find.text('https://flagpedia.net/download'), findsOneWidget);
    expect(
      find.text(
        'https://developers.google.com/static/identity/images/g-logo.png',
      ),
      findsOneWidget,
    );
    expect(find.text('Filamentkatalog und Datenquellen'), findsOneWidget);

    final license = find.text('SpoolmanDB – MIT-Lizenz (Originaltext)');
    await tester.ensureVisible(license);
    await tester.pumpAndSettle();
    await tester.tap(license);
    await tester.pumpAndSettle();

    expect(find.text(spoolmanDbLicense), findsOneWidget);
    expect(spoolmanDbLicense, contains('Copyright (c) 2024 Donkie'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('English image credits are localized', (tester) async {
    await pumpPage(tester, 'en');
    expect(find.text('Google sign-in'), findsOneWidget);
    expect(find.text('Flagpedia – source and terms of use'), findsOneWidget);
    expect(find.text('Filament catalogue and data sources'), findsOneWidget);
    expect(
      find.text('SpoolmanDB – MIT License (original text)'),
      findsOneWidget,
    );
    expect(find.text('Google-Anmeldung'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bundled catalogue licence equals the displayed original', (
    tester,
  ) async {
    final bundled = await tester.runAsync(
      () => rootBundle.loadString('assets/data/SPOOLMANDB_LICENSE.txt'),
    );
    expect(bundled, spoolmanDbLicense);
  });
}
