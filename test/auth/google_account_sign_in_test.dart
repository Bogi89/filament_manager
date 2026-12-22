import 'dart:async';

import 'package:filament_manager_v2/auth/services/auth_loading_service.dart';
import 'package:filament_manager_v2/auth/services/google_account_sign_in.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  Future<BuildContext> pumpContext(
    WidgetTester tester,
    AuthLoadingService loading,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: loading,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (current) {
                context = current;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return context;
  }

  testWidgets('success runs the shared flow once and releases loading', (
    tester,
  ) async {
    final loading = AuthLoadingService();
    addTearDown(loading.dispose);
    final context = await pumpContext(tester, loading);
    final pending = Completer<bool>();
    var authenticationCalls = 0;
    var guestCalls = 0;
    var events = 0;
    var navigationCalls = 0;
    final flow = GoogleAccountSignIn(
      authenticate: () {
        authenticationCalls++;
        return pending.future;
      },
      disableGuestMode: () async {
        guestCalls++;
      },
    );
    Future<void> start() => flow.run(
      context,
      onAuthenticated: () => events++,
      onContinue: () => navigationCalls++,
    );
    final first = start();
    expect(loading.loading, isTrue);
    await start();
    expect(authenticationCalls, 1);
    pending.complete(true);
    await first;
    expect(guestCalls, 1);
    expect(events, 1);
    expect(navigationCalls, 1);
    expect(loading.loading, isFalse);
  });

  testWidgets(
    'missing authenticated account does not clear guest or navigate',
    (tester) async {
      final loading = AuthLoadingService();
      addTearDown(loading.dispose);
      final context = await pumpContext(tester, loading);
      var guestCalls = 0;
      var events = 0;
      var navigationCalls = 0;
      final flow = GoogleAccountSignIn(
        authenticate: () async => false,
        disableGuestMode: () async {
          guestCalls++;
        },
      );
      await flow.run(
        context,
        onAuthenticated: () => events++,
        onContinue: () => navigationCalls++,
      );
      await tester.pumpAndSettle();
      expect(guestCalls, 0);
      expect(events, 0);
      expect(navigationCalls, 0);
      expect(loading.loading, isFalse);
      expect(find.byType(SnackBar), findsOneWidget);
    },
  );

  testWidgets('web popup cancellation releases loading without side effects', (
    tester,
  ) async {
    final loading = AuthLoadingService();
    addTearDown(loading.dispose);
    final context = await pumpContext(tester, loading);
    var guestCalls = 0;
    var events = 0;
    var navigationCalls = 0;
    final flow = GoogleAccountSignIn(
      authenticate: () async =>
          throw FirebaseAuthException(code: 'popup-closed-by-user'),
      disableGuestMode: () async {
        guestCalls++;
      },
    );
    await flow.run(
      context,
      onAuthenticated: () => events++,
      onContinue: () => navigationCalls++,
    );
    await tester.pumpAndSettle();
    expect(guestCalls, 0);
    expect(events, 0);
    expect(navigationCalls, 0);
    expect(loading.loading, isFalse);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('optional monitoring failure cannot block successful sign-in', (
    tester,
  ) async {
    final loading = AuthLoadingService();
    addTearDown(loading.dispose);
    final context = await pumpContext(tester, loading);
    var navigationCalls = 0;
    final flow = GoogleAccountSignIn(
      authenticate: () async => true,
      disableGuestMode: () async {},
    );
    await flow.run(
      context,
      onAuthenticated: () => throw StateError('optional monitoring'),
      onContinue: () => navigationCalls++,
    );
    expect(navigationCalls, 1);
    expect(loading.loading, isFalse);
  });
}
