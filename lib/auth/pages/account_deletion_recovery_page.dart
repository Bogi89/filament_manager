import 'package:flutter/material.dart';

import '../../services/account_deletion_dependencies.dart';
import '../../services/account_deletion_recovery_service.dart';

class AccountDeletionRecoveryPage extends StatefulWidget {
  const AccountDeletionRecoveryPage({super.key, required this.busy,
    required this.result, required this.failed, required this.onRetry,
    required this.onAuthenticate, required this.passwordAvailable,
    required this.googleAvailable});

  final bool busy;
  final AccountDeletionRecoveryResult? result;
  final bool failed;
  final VoidCallback onRetry;
  final void Function(DeletionAuthentication, String?) onAuthenticate;
  final bool passwordAvailable;
  final bool googleAvailable;

  @override
  State<AccountDeletionRecoveryPage> createState() => _AccountDeletionRecoveryPageState();
}

class _AccountDeletionRecoveryPageState extends State<AccountDeletionRecoveryPage> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final de = Localizations.localeOf(context).languageCode == 'de';
    String tr(String german, String english) => de ? german : english;
    final authRequired = widget.result == AccountDeletionRecoveryResult.authenticationRequired;
    final message = widget.busy
        ? tr('Die Kontolöschung wird geprüft. Bitte warte.', 'Checking account deletion. Please wait.')
        : widget.failed
            ? tr('Der Vorgang konnte nicht abgeschlossen werden. Bitte versuche es erneut.', 'The operation could not be completed. Please try again.')
            : switch (widget.result) {
                AccountDeletionRecoveryResult.differentAccount => tr('Ein anderes Konto ist angemeldet. Die ausstehende Löschung bleibt gesperrt.', 'A different account is signed in. Pending deletion remains locked.'),
                AccountDeletionRecoveryResult.authenticationRequired => tr('Bestätige deine Identität, um die ursprüngliche Kontolöschung fortzusetzen.', 'Confirm your identity to resume the original account deletion.'),
                _ => tr('Die Kontolöschung ist noch nicht bestätigt. Deine Daten bleiben bis zur Klärung gesperrt.', 'Account deletion has not been confirmed. Your data remains locked until resolved.'),
              };
    return Scaffold(
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (widget.busy) const CircularProgressIndicator() else const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 24),
            Text(tr('Kontolöschung', 'Account deletion'), style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            if (!widget.busy) ...[
              if (authRequired && widget.passwordAvailable) ...[
                const SizedBox(height: 24),
                TextField(controller: _password, obscureText: true,
                  autocorrect: false, enableSuggestions: false,
                  decoration: InputDecoration(labelText: tr('Passwort', 'Password')),
                  onChanged: (_) => setState(() {})),
                const SizedBox(height: 12),
                FilledButton(onPressed: _password.text.isEmpty ? null : () {
                  final password = _password.text;
                  _password.clear();
                  widget.onAuthenticate(DeletionAuthentication.password, password);
                }, child: Text(tr('Identität bestätigen und Löschung fortsetzen', 'Confirm identity and resume deletion'))),
              ],
              if (authRequired && widget.googleAvailable) ...[
                const SizedBox(height: 12),
                OutlinedButton(onPressed: () {
                  _password.clear();
                  widget.onAuthenticate(DeletionAuthentication.google, null);
                }, child: Text(tr('Mit Google bestätigen und Löschung fortsetzen', 'Confirm with Google and resume deletion'))),
              ],
              const SizedBox(height: 24),
              TextButton(onPressed: () {
                _password.clear();
                widget.onRetry();
              }, child: Text(tr('Erneut prüfen', 'Check again'))),
            ],
          ]),
        ),
      ))),
    );
  }
}
