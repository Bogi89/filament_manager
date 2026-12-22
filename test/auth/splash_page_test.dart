import 'package:filament_manager_v2/auth/pages/splash_page.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/widgets/common/app_version_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void setPackageVersion(String version, String buildNumber) {
  PackageInfo.setMockInitialValues(
    appName: 'FilaLog',
    packageName: 'de.filalog.app',
    version: version,
    buildNumber: buildNumber,
    buildSignature: '',
  );
}

Future<void> showSplash(
  WidgetTester tester, {
  required String language,
  required Brightness brightness,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(brightness: brightness),
      home: const SplashPage(),
    ),
  );

  // The logo is loaded asynchronously; the progress indicator is animated.
  // Never wait for all animations to settle on a splash screen.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('German splash uses actual version and keeps loading UI', (
    tester,
  ) async {
    setPackageVersion('1.2.1', '13');
    await showSplash(
      tester,
      language: 'de',
      brightness: Brightness.light,
    );

    expect(find.byType(AppVersionLabel), findsOneWidget);
    expect(find.text('Version 1.2.1'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsNothing);
    expect(find.text('Version 1.2.1+13'), findsNothing);
    expect(find.text('FilaLog'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('English dark splash uses changed package metadata', (
    tester,
  ) async {
    setPackageVersion('1.3.2', '24');
    await showSplash(
      tester,
      language: 'en',
      brightness: Brightness.dark,
    );

    expect(find.text('Version 1.3.2'), findsOneWidget);
    expect(find.text('Version 1.2.1'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unavailable version never hides the loading screen', (
    tester,
  ) async {
    setPackageVersion('', '');
    await showSplash(
      tester,
      language: 'de',
      brightness: Brightness.light,
    );

    expect(find.textContaining('Version '), findsNothing);
    expect(find.text('FilaLog'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
