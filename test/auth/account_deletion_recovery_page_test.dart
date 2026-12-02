import 'package:filament_manager_v2/auth/pages/account_deletion_recovery_page.dart';
import 'package:filament_manager_v2/services/account_deletion_dependencies.dart';
import 'package:filament_manager_v2/services/account_deletion_recovery_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<DeletionAuthentication> methods;
  late List<String?> passwords;
  late int retries;

  setUp(() {
    methods = [];
    passwords = [];
    retries = 0;
  });

  Future<void> showPage(
    WidgetTester tester, {
    bool busy = false,
    bool failed = false,
    bool passwordAvailable = true,
    bool googleAvailable = true,
    AccountDeletionRecoveryResult? result =
        AccountDeletionRecoveryResult.authenticationRequired,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('de')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AccountDeletionRecoveryPage(
        busy: busy,
        result: result,
        failed: failed,
        onRetry: () => retries++,
        onAuthenticate: (method, password) {
          methods.add(method);
          passwords.add(password);
        },
        passwordAvailable: passwordAvailable,
        googleAvailable: googleAvailable,
      ),
    ));
    await tester.pump();
  }

  testWidgets('busy state hides all actions', (tester) async {
    await showPage(tester, busy: true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(methods, isEmpty);
  });

  testWidgets('pending status offers only retry', (tester) async {
    await showPage(tester, result: AccountDeletionRecoveryResult.pending);
    expect(find.textContaining('has not been confirmed'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    await tester.tap(find.text('Check again'));
    expect(retries, 1);
    expect(methods, isEmpty);
  });

  testWidgets('different account cannot authenticate', (tester) async {
    await showPage(tester, result: AccountDeletionRecoveryResult.differentAccount);
    expect(find.textContaining('A different account'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('empty password disables confirmation', (tester) async {
    await showPage(tester);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    expect(tester.widget<TextField>(find.byType(TextField)).obscureText, isTrue);
  });

  testWidgets('password authentication forwards and clears password', (tester) async {
    await showPage(tester);
    await tester.enterText(find.byType(TextField), 'test-password');
    await tester.pump();
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(methods, [DeletionAuthentication.password]);
    expect(passwords, ['test-password']);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('Google authentication forwards no password', (tester) async {
    await showPage(tester, passwordAvailable: false);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byType(OutlinedButton));
    expect(methods, [DeletionAuthentication.google]);
    expect(passwords, [null]);
  });

  testWidgets('password-only account hides Google action', (tester) async {
    await showPage(tester, googleAvailable: false);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('retry clears entered password', (tester) async {
    await showPage(tester);
    await tester.enterText(find.byType(TextField), 'test-password');
    await tester.pump();
    await tester.ensureVisible(find.text('Check again'));
    await tester.tap(find.text('Check again'));
    await tester.pump();
    expect(retries, 1);
    expect(methods, isEmpty);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('failure displays retry message', (tester) async {
    await showPage(tester, failed: true, result: null);
    expect(find.textContaining('could not be completed'), findsOneWidget);
    expect(find.text('Check again'), findsOneWidget);
  });

  testWidgets('German locale displays German controls', (tester) async {
    await showPage(tester, locale: const Locale('de'));
    expect(find.text('Kontolöschung'), findsOneWidget);
    expect(find.text('Passwort'), findsOneWidget);
    expect(find.text('Erneut prüfen'), findsOneWidget);
    expect(find.text('Mit Google bestätigen und Löschung fortsetzen'), findsOneWidget);
  });
}
