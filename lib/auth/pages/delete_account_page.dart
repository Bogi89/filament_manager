import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/subscription_cancellation_link.dart';
import '../../services/account_deletion_dependencies.dart';
import '../../services/account_deletion_service.dart';
import '../controllers/account_deletion_controller.dart';
import '../widgets/account_deletion/deletion_authentication_section.dart';
import '../widgets/account_deletion/deletion_confirmation_section.dart';
import '../widgets/account_deletion/deletion_information_card.dart';
import '../widgets/account_deletion/deletion_progress_section.dart';
import '../widgets/account_deletion/deletion_subscription_notice.dart';
import '../widgets/account_deletion_startup_dependencies.dart';

/// Must be opened within the authenticated application under StartupGate.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key, this.createController});

  /// Optional factory for isolated widget tests. The page owns the controller.
  final AccountDeletionController Function()? createController;

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _password = TextEditingController();
  AccountDeletionController? _controller;
  DeletionAuthentication? _method;

  @override
  void initState() {
    super.initState();
    try {
      final controller = widget.createController?.call() ??
          AccountDeletionController.firebase(
            service: context.read<AccountDeletionService>(),
            handoff: context.read<AccountDeletionRecoveryHandoff>(),
          );
      _controller = controller;
      if (controller.methods.contains(DeletionAuthentication.password)) {
        _method = DeletionAuthentication.password;
      } else if (controller.methods.contains(DeletionAuthentication.google)) {
        _method = DeletionAuthentication.google;
      }
      controller.addListener(_refresh);
    } on StateError {
      // A session may have ended before this route was mounted.
    }
    _password.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  void _selectMethod(DeletionAuthentication method) {
    final controller = _controller;
    if (controller == null || !controller.canLeave ||
        !controller.methods.contains(method)) {
      return;
    }
    _password.clear();
    setState(() => _method = method);
  }

  bool get _hasCredentials => _method == DeletionAuthentication.google ||
      (_method == DeletionAuthentication.password && _password.text.isNotEmpty);

  void _submit() {
    final controller = _controller;
    final method = _method;
    if (controller == null || method == null ||
        !controller.canSubmit || !_hasCredentials) {
      return;
    }
    final password = method == DeletionAuthentication.password
        ? _password.text : null;
    FocusScope.of(context).unfocus();
    _password.clear();
    unawaited(controller.submit(method, password: password));
  }

  void _cancel() {
    if (_controller?.canLeave == false) {
      return;
    }
    _password.clear();
    unawaited(Navigator.of(context).maybePop());
  }

  @override
  void dispose() {
    _controller?.removeListener(_refresh);
    _controller?.dispose();
    _password.removeListener(_refresh);
    _password.dispose();
    super.dispose();
  }

  String _errorMessage(AppLocalizations l10n, AccountDeletionUiError error) => switch (error) {
    AccountDeletionUiError.authentication => l10n.accountDeletionErrorAuthentication,
    AccountDeletionUiError.cancelled => l10n.accountDeletionErrorCancelled,
    AccountDeletionUiError.sessionChanged => l10n.accountDeletionErrorSession,
    AccountDeletionUiError.unavailable => l10n.accountDeletionErrorUnavailable,
    AccountDeletionUiError.recoveryRequired => l10n.accountDeletionErrorRecovery,
  };

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final enabled = controller?.canLeave ?? true;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final phase = controller?.phase;
    final error = controller?.error;
    final busy = phase == AccountDeletionUiPhase.submitting ||
        phase == AccountDeletionUiPhase.handingOff;
    return PopScope(
      canPop: enabled,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.accountDeletionTitle),
          automaticallyImplyLeading: enabled,
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Icon(Icons.person_remove_outlined, size: 48,
                    color: theme.colorScheme.error),
                  const SizedBox(height: 12),
                  Text(l10n.accountDeletionHeading,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(l10n.accountDeletionIrreversible,
                    textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  DeletionInformationCard(
                    title: l10n.accountDeletionDataTitle,
                    items: [l10n.accountDeletionDataAccount,
                      l10n.accountDeletionDataInventory,
                      l10n.accountDeletionDataJobs],
                    retentionNotice: l10n.accountDeletionRetention,
                  ),
                  const SizedBox(height: 12),
                  DeletionSubscriptionNotice(
                    title: l10n.accountDeletionPremiumTitle,
                    message: l10n.accountDeletionPremiumNotice,
                  ),
                  SubscriptionCancellationLink(enabled: enabled),
                  const SizedBox(height: 24),
                  if (controller == null) ...[
                    DeletionProgressSection(
                      message: l10n.accountDeletionNoAccount,
                      busy: false, isError: true),
                    TextButton(onPressed: _cancel, child: Text(l10n.accountDeletionCancel)),
                  ] else ...[
                    DeletionAuthenticationSection(
                      title: l10n.accountDeletionAuthTitle,
                      description: l10n.accountDeletionAuthDescription,
                      passwordLabel: l10n.accountDeletionPassword,
                      passwordMethodLabel: l10n.accountDeletionPasswordMethod,
                      googleMethodLabel: l10n.accountDeletionGoogleMethod,
                      unavailableMessage: l10n.accountDeletionNoMethod,
                      methods: controller.methods,
                      selectedMethod: _method,
                      passwordController: _password,
                      enabled: enabled,
                      onMethodChanged: _selectMethod,
                    ),
                    const SizedBox(height: 16),
                    if (error != null)
                      DeletionProgressSection(message: _errorMessage(l10n, error),
                        busy: false, isError: true),
                    if (busy)
                      DeletionProgressSection(
                        message: phase == AccountDeletionUiPhase.handingOff
                            ? l10n.accountDeletionHandoff
                            : l10n.accountDeletionProcessing,
                        busy: true),
                    if (phase == AccountDeletionUiPhase.completed)
                      DeletionProgressSection(message: l10n.accountDeletionCompleted, busy: false),
                    if (phase == AccountDeletionUiPhase.recovery)
                      DeletionProgressSection(message: l10n.accountDeletionRecovery, busy: false),
                    DeletionConfirmationSection(
                      confirmationLabel: l10n.accountDeletionConfirm,
                      deleteLabel: l10n.accountDeletionSubmit,
                      cancelLabel: l10n.accountDeletionCancel,
                      confirmed: controller.confirmed,
                      enabled: enabled,
                      canSubmit: controller.canSubmit && _hasCredentials,
                      onConfirmedChanged: controller.setConfirmed,
                      onSubmit: _submit,
                      onCancel: _cancel,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
