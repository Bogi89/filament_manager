import 'package:filament_manager_v2/auth/widgets/account_deletion/deletion_authentication_section.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/deletion_confirmation_section.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/deletion_information_card.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/deletion_progress_section.dart';
import 'package:filament_manager_v2/auth/widgets/account_deletion/deletion_subscription_notice.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/services/account_deletion_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> showWidget(WidgetTester tester, WidgetBuilder builder,
    {String language = 'en'}) async {
  await tester.pumpWidget(MaterialApp(
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: SingleChildScrollView(child: Builder(builder: builder))),
  ));
  await tester.pumpAndSettle();
}

void main() {
  for (final language in ['de', 'en']) {
    testWidgets('information card displays all data notices ($language)', (tester) async {
      late AppLocalizations l10n;
      await showWidget(tester, (context) {
        l10n = AppLocalizations.of(context)!;
        return DeletionInformationCard(
          title: l10n.accountDeletionDataTitle,
          items: [l10n.accountDeletionDataAccount, l10n.accountDeletionDataInventory,
            l10n.accountDeletionDataJobs],
          retentionNotice: l10n.accountDeletionRetention,
        );
      }, language: language);
      for (final text in [l10n.accountDeletionDataTitle, l10n.accountDeletionDataAccount,
        l10n.accountDeletionDataInventory, l10n.accountDeletionDataJobs,
        l10n.accountDeletionRetention]) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.byIcon(Icons.remove_circle_outline), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('subscription notice displays cancellation information ($language)', (tester) async {
      late AppLocalizations l10n;
      await showWidget(tester, (context) {
        l10n = AppLocalizations.of(context)!;
        return DeletionSubscriptionNotice(title: l10n.accountDeletionPremiumTitle,
          message: l10n.accountDeletionPremiumNotice);
      }, language: language);
      expect(find.text(l10n.accountDeletionPremiumTitle), findsOneWidget);
      expect(find.text(l10n.accountDeletionPremiumNotice), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });
  }

  group('Authentication', () {
    late TextEditingController password;
    late List<DeletionAuthentication> changes;
    setUp(() {
      password = TextEditingController();
      changes = [];
    });
    tearDown(() => password.dispose());

    Future<void> showAuth(WidgetTester tester, {
      Set<DeletionAuthentication> methods = const {DeletionAuthentication.password, DeletionAuthentication.google},
      DeletionAuthentication? selected = DeletionAuthentication.password,
      bool enabled = true,
    }) => showWidget(tester, (context) => DeletionAuthenticationSection(
      title: 'Authentication', description: 'Confirm identity', passwordLabel: 'Password',
      passwordMethodLabel: 'Password method', googleMethodLabel: 'Google method',
      unavailableMessage: 'No method available', methods: methods,
      selectedMethod: selected, passwordController: password, enabled: enabled,
      onMethodChanged: changes.add,
    ));

    testWidgets('no methods shows unavailable message and no inputs', (tester) async {
      await showAuth(tester, methods: {}, selected: null);
      expect(find.text('No method available'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });
    testWidgets('password only hides Google and protects input', (tester) async {
      await showAuth(tester, methods: {DeletionAuthentication.password});
      expect(find.text('Google method'), findsNothing);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.obscureText, isTrue);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.enableIMEPersonalizedLearning, isFalse);
      expect(field.enabled, isTrue);
    });
    testWidgets('Google only hides password input', (tester) async {
      await showAuth(tester, methods: {DeletionAuthentication.google}, selected: DeletionAuthentication.google);
      expect(find.text('Password method'), findsNothing);
      expect(find.text('Google method'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });
    testWidgets('unavailable selected password cannot expose input', (tester) async {
      await showAuth(tester, methods: {DeletionAuthentication.google});
      expect(find.byType(TextField), findsNothing);
    });
    testWidgets('switch to Google clears password and reports method', (tester) async {
      await showAuth(tester);
      await tester.enterText(find.byType(TextField), 'test-only-password');
      await tester.tap(find.text('Google method'));
      await tester.pump();
      expect(password.text, isEmpty);
      expect(changes, [DeletionAuthentication.google]);
    });
    testWidgets('selecting current method does not clear input', (tester) async {
      await showAuth(tester);
      await tester.enterText(find.byType(TextField), 'test-only-password');
      await tester.tap(find.text('Password method'));
      await tester.pump();
      expect(password.text, 'test-only-password');
      expect(changes, isEmpty);
    });
    testWidgets('disabled authentication blocks inputs and method changes', (tester) async {
      await showAuth(tester, enabled: false);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      for (final button in tester.widgetList<OutlinedButton>(find.byType(OutlinedButton))) {
        expect(button.onPressed, isNull);
      }
      expect(changes, isEmpty);
    });
  });

  group('Confirmation', () {
    late List<bool> confirmations;
    late int submits;
    late int cancels;
    setUp(() { confirmations = []; submits = 0; cancels = 0; });
    Future<void> showConfirmation(WidgetTester tester, {bool confirmed = false,
      bool enabled = true, bool canSubmit = true}) => showWidget(tester, (_) =>
        DeletionConfirmationSection(confirmationLabel: 'Confirm deletion',
          deleteLabel: 'Delete', cancelLabel: 'Cancel', confirmed: confirmed,
          enabled: enabled, canSubmit: canSubmit, onConfirmedChanged: confirmations.add,
          onSubmit: () => submits++, onCancel: () => cancels++));

    testWidgets('unchecked confirmation disables submit', (tester) async {
      await showConfirmation(tester);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
      await tester.tap(find.byType(CheckboxListTile));
      expect(confirmations, [true]);
      expect(submits, 0);
    });
    testWidgets('checked confirmation can be revoked', (tester) async {
      await showConfirmation(tester, confirmed: true);
      await tester.tap(find.byType(CheckboxListTile));
      expect(confirmations, [false]);
    });
    testWidgets('confirmed but missing prerequisites disables submit', (tester) async {
      await showConfirmation(tester, confirmed: true, canSubmit: false);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    });
    testWidgets('confirmed and eligible invokes submit', (tester) async {
      await showConfirmation(tester, confirmed: true);
      await tester.tap(find.byType(FilledButton));
      expect(submits, 1);
      expect(cancels, 0);
    });
    testWidgets('cancel invokes only cancellation', (tester) async {
      await showConfirmation(tester);
      await tester.tap(find.byType(TextButton));
      expect(cancels, 1);
      expect(submits, 0);
    });
    testWidgets('disabled section blocks all three actions', (tester) async {
      await showConfirmation(tester, confirmed: true, enabled: false);
      expect(tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).onChanged, isNull);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
      expect(tester.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
      expect(confirmations, isEmpty);
      expect(submits, 0);
      expect(cancels, 0);
    });
  });

  group('Progress', () {
    testWidgets('busy displays indicator and message', (tester) async {
      // Do not settle an indeterminate progress animation.
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body:
        DeletionProgressSection(message: 'Processing', busy: true))));
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Processing'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });
    testWidgets('error displays message and error icon without progress', (tester) async {
      await showWidget(tester, (_) => const DeletionProgressSection(message: 'Error', busy: false, isError: true));
      expect(find.text('Error'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
    testWidgets('nonbusy status displays message without error or progress', (tester) async {
      await showWidget(tester, (_) => const DeletionProgressSection(message: 'Status', busy: false));
      expect(find.text('Status'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  });
}
