import 'dart:async';

import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/legal/legal_page_template.dart';
import 'package:filament_manager_v2/widgets/common/app_version_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

Widget testApp(
  Widget home, {
  String language = 'de',
  Brightness brightness = Brightness.light,
}) {
  return MaterialApp(
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(brightness: brightness),
    home: home,
  );
}

void setPackageVersion(String version, String buildNumber) {
  PackageInfo.setMockInitialValues(
    appName: 'FilaLog',
    packageName: 'de.filalog.app',
    version: version,
    buildNumber: buildNumber,
    buildSignature: '',
  );
}

void main() {
  testWidgets('German legal footer uses the running package version', (
    tester,
  ) async {
    setPackageVersion('1.2.1', '13');
    await tester.pumpWidget(
      testApp(
        const LegalPageTemplate(
          title: 'Rechtstext',
          lastUpdated: '18.12.2026',
          child: Text('Inhalt'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final version = find.text('Version 1.2.1');
    expect(version, findsOneWidget);
    expect(find.text('Version 1.0.0'), findsNothing);
    expect(find.textContaining('18.12.2026'), findsOneWidget);
    await tester.ensureVisible(version);
    await tester.pumpAndSettle();
    expect(version.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('English dark legal footer follows a different package version', (
    tester,
  ) async {
    setPackageVersion('1.3.2', '24');
    await tester.pumpWidget(
      testApp(
        const LegalPageTemplate(
          title: 'Legal text',
          lastUpdated: '18.12.2026',
          child: Text('Content'),
        ),
        language: 'en',
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    final version = find.text('Version 1.3.2');
    expect(version, findsOneWidget);
    expect(find.text('Version 1.2.1'), findsNothing);
    expect(find.text('Version 1.0.0'), findsNothing);
    expect(find.textContaining('18.12.2026'), findsOneWidget);
    await tester.ensureVisible(version);
    await tester.pumpAndSettle();
    expect(version.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('About subtitle uses package version, not the build number', (
    tester,
  ) async {
    setPackageVersion('2.4.0', '90');
    await tester.pumpWidget(
      testApp(
        const Scaffold(
          body: ListTile(
            title: Text('FilaLog'),
            subtitle: AppVersionLabel(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'Version 2.4.0'), findsOneWidget);
    expect(find.text('Version 2.4.0+90'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pending lookup does not block UI or repeat on rebuild', (
    tester,
  ) async {
    final result = Completer<String>();
    var calls = 0;
    Future<String> loadVersion() {
      calls++;
      return result.future;
    }

    Widget page(String language) => testApp(
      Scaffold(
        body: Column(
          children: [
            const Text('FilaLog'),
            AppVersionLabel(loadVersion: loadVersion),
          ],
        ),
      ),
      language: language,
    );

    await tester.pumpWidget(page('de'));
    await tester.pumpAndSettle();
    expect(find.text('FilaLog'), findsOneWidget);
    expect(find.textContaining('Version '), findsNothing);

    await tester.pumpWidget(page('en'));
    await tester.pumpAndSettle();
    expect(calls, 1);

    result.complete(' 3.0.0 ');
    await tester.pumpAndSettle();
    expect(find.text('Version 3.0.0'), findsOneWidget);
    expect(calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty and unknown metadata do not show a false version', (
    tester,
  ) async {
    for (final value in ['', '   ', 'unknown', 'Unknown']) {
      await tester.pumpWidget(
        testApp(
          Scaffold(
            body: AppVersionLabel(
              key: ValueKey(value),
              loadVersion: () async => value,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Version '), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('lookup failure is non-blocking and does not invent a version', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Column(
            children: [
              const Text('Accessible content'),
              AppVersionLabel(
                loadVersion: () async => throw StateError('unavailable'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accessible content'), findsOneWidget);
    expect(find.textContaining('Version '), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('late metadata is harmless after the label is removed', (
    tester,
  ) async {
    final result = Completer<String>();
    await tester.pumpWidget(
      testApp(
        Scaffold(body: AppVersionLabel(loadVersion: () => result.future)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('Next page'))),
    );
    result.complete('3.0.0');
    await tester.pumpAndSettle();

    expect(find.text('Next page'), findsOneWidget);
    expect(find.text('Version 3.0.0'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
