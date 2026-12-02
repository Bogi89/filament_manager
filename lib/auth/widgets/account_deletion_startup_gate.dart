import 'dart:async';

import 'package:flutter/material.dart';
import '../../services/account_deletion_dependencies.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../../services/account_deletion_recovery_service.dart';
import '../../services/account_deletion_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../pages/account_deletion_recovery_page.dart';
import '../services/auth_loading_service.dart';
import '../services/account_deletion_transition_service.dart';
import 'account_deletion_startup_dependencies.dart';

class AccountDeletionStartupGate extends StatefulWidget {
  const AccountDeletionStartupGate({super.key, required this.recovery, required this.child,
    this.dependencies = const AccountDeletionStartupDependencies(),
  });
  final AccountDeletionRecoveryService recovery;
  final Widget child;
  final AccountDeletionStartupDependencies dependencies;

  @override
  State<AccountDeletionStartupGate> createState() => _AccountDeletionStartupGateState();
}

class _AccountDeletionStartupGateState extends State<AccountDeletionStartupGate> {
  bool _busy = true;
  bool _failed = false;
  AccountDeletionRecoveryResult? _result;
  bool _running = false;
  AppState? _appState;
  AccountDeletionService? _deletion;
  AccountDeletionTransitionService? _transition;
  Future<void>? _handoff;
  bool _handoffBlocked = false;
  bool _retirementFailed = false;

  Future<void> _enterRecovery() {
    final existing = _handoff;
    if (existing != null) return existing;
    final state = _appState;
    final transition = _transition;
    if (!mounted || state == null || transition == null) {
      return Future<void>.error(StateError('No active AppState'));
    }
    final completion = Completer<void>();
    _handoff = completion.future;
    setState(() { _handoffBlocked = true; _busy = true; });
    unawaited(_finishHandoff(state, transition, completion));
    return completion.future;
  }

  Future<void> _finishHandoff(AppState state,
      AccountDeletionTransitionService transition,
      Completer<void> completion) async {
    try {
      await transition.enterRecovery();
      if (!mounted) { completion.complete(); return; }
      // Remove all consumers before disposing the previous state.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) { completion.complete(); return; }
      _appState = null;
      _deletion = null;
      _transition = null;
      state.dispose();
      _handoff = null;
      setState(() { _handoffBlocked = false; _result = null; });
      await _recover();
      completion.complete();
    } catch (error, stack) {
      if (mounted) {
        setState(() {
          _retirementFailed = true;
          _busy = false;
          _failed = true;
        });
      }
      completion.completeError(error, stack);
    }
  }


  @override
  void initState() {
    super.initState();
    _recover();
  }

  Future<void> _recover({DeletionAuthentication? authentication, String? password}) async {
    if (_running || !mounted || _appState != null || _retirementFailed) return;
    _running = true;
    setState(() { _busy = true; _failed = false; });
    AppState? candidate;
    try {
      final result = await widget.recovery.recover(authentication: authentication, password: password);
      if (!mounted) return;
      if (result != AccountDeletionRecoveryResult.ready) {
        setState(() { _busy = false; _result = result; });
        return;
      }
      final state = widget.dependencies.createAppState();
      candidate = state;
      await state.initialization;
      if (!mounted) { state.dispose(); return; }
      final deletion = widget.dependencies.createDeletionService(state, widget.recovery.journal);
      final transition = widget.dependencies.createTransitionService(state);
      setState(() { _appState = state; _deletion = deletion; _transition = transition; _busy = false; });
      candidate = null;
    } catch (_) {
      candidate?.dispose();
      if (mounted) setState(() { _busy = false; _failed = true; });
    } finally {
      _running = false;
    }
  }

  @override
  void dispose() {
    _appState?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _appState;
    if (state != null && !_handoffBlocked) {
      return MultiProvider(providers: [
        ChangeNotifierProvider.value(value: state),
        Provider<AccountDeletionService>.value(value: _deletion!),
        Provider<AccountDeletionRecoveryHandoff>.value(
          value: AccountDeletionRecoveryHandoff(_enterRecovery),
        ),
        ChangeNotifierProvider(create: (_) => AuthLoadingService()),
      ], child: widget.child);
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      supportedLocales: const [Locale('de'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AccountDeletionRecoveryPage(busy: _busy, failed: _failed,
        result: _result, onRetry: () => _recover(),
        passwordAvailable: widget.dependencies.passwordAvailable,
        googleAvailable: widget.dependencies.googleAvailable,
        onAuthenticate: (method, password) => _recover(authentication: method, password: password)),
    );
  }
}
