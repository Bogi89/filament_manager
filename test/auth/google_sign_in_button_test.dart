import 'package:filament_manager_v2/auth/widgets/google_sign_in_button.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpButton(
    WidgetTester tester, {
    required String language,
    required Brightness brightness,
    required VoidCallback? onPressed,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          body: Center(child: GoogleSignInButton(onPressed: onPressed)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('German button has official logo and invokes its callback', (
    tester,
  ) async {
    var calls = 0;
    await pumpButton(
      tester,
      language: 'de',
      brightness: Brightness.light,
      onPressed: () => calls++,
    );
    expect(find.text('Mit Google fortfahren'), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, GoogleSignInButton.logoAsset);
    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(button.style!.textStyle!.resolve({})!.fontFamily, 'GoogleSans');
    await tester.tap(find.byType(OutlinedButton));
    expect(calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('English dark mode preserves the white branded background', (
    tester,
  ) async {
    await pumpButton(
      tester,
      language: 'en',
      brightness: Brightness.dark,
      onPressed: () {},
    );
    expect(find.text('Continue with Google'), findsOneWidget);
    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(button.style!.backgroundColor!.resolve({}), Colors.white);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled button cannot start a second request', (tester) async {
    await pumpButton(
      tester,
      language: 'de',
      brightness: Brightness.light,
      onPressed: null,
    );
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('logo, font and font licence are bundled locally', (
    tester,
  ) async {
    final assets = await tester.runAsync(() async {
      final logo = await rootBundle.load(GoogleSignInButton.logoAsset);
      final font = await rootBundle.load('assets/fonts/GoogleSans-Medium.ttf');
      final licence = await rootBundle.loadString(
        'assets/fonts/GoogleSans-OFL.txt',
      );
      return (logo.lengthInBytes, font.lengthInBytes, licence);
    });
    expect(assets, isNotNull);
    final bundled = assets!;
    expect(bundled.$1, greaterThan(0));
    expect(bundled.$2, greaterThan(0));
    expect(bundled.$3, contains('SIL OPEN FONT LICENSE'));
  });
}
