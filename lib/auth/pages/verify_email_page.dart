import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/verify_email_controller.dart';
import '../widgets/account_deletion/account_deletion_entry.dart';
import 'verify_email_dependencies.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key, this.dependencies});

  final VerifyEmailDependencies? dependencies;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  late final VerifyEmailDependencies _dependencies;
  late final VerifyEmailController _controller;
  late final VerifyEmailDeletionDependencies _entryDependencies;

  bool get _busy => _controller.busy;
  bool get _isChecking => _controller.action == VerifyEmailAction.checking;
  bool get _isResending => _controller.action == VerifyEmailAction.resending;

  @override
  void initState() {
    super.initState();
    _dependencies = widget.dependencies ?? FirebaseVerifyEmailDependencies();
    _controller = VerifyEmailController(
      dependencies: _dependencies,
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
    _entryDependencies = VerifyEmailDeletionDependencies(_dependencies, _controller);
  }

  Future<void> _checkEmailVerification() async {
    final result = await _controller.check(navigate: () {
      if (!mounted || !_controller.sameSession ||
          ModalRoute.of(context)?.isCurrent != true) {
        return false;
      }
      _dependencies.openMainNavigation(context);
      return true;
    });
    if (!mounted || !_controller.sameSession) return;
    _showResult(result);
  }

  Future<void> _sendVerificationEmail() async {
    final result = await _controller.resend();
    if (!mounted || !_controller.sameSession) return;
    _showResult(result);
  }

  void _showResult(VerifyEmailResult result) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (result) {
      VerifyEmailResult.ignored => null,
      VerifyEmailResult.notVerified => l10n.verifyEmailNotVerified,
      VerifyEmailResult.resent => l10n.verifyEmailResent,
      VerifyEmailResult.checkFailed => l10n.verifyEmailCheckFailed,
      VerifyEmailResult.sendFailed => l10n.verifyEmailSendFailed,
    };
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.verifyEmailTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.mark_email_read_outlined,
                    size: 72,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.verifyEmailAlmostDone,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.verifyEmailInstructions,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: _busy ? null : _checkEmailVerification,
                    icon: _isChecking
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(
                      _isChecking
                          ? l10n.verifyEmailChecking
                          : l10n.verifyEmailCheckAgain,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _sendVerificationEmail,
                    icon: _isResending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.mail_outline),
                    label: Text(
                      _isResending
                          ? l10n.verifyEmailSending
                          : l10n.verifyEmailResend,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AccountDeletionEntry(
                    enabled: !_busy,
                    dependencies: _entryDependencies,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
