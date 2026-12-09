import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import 'account_deletion_entry_dependencies.dart';

enum AccountDeletionEntryStyle { listTile, button }

/// Opens the existing account deletion flow without performing any deletion.
class AccountDeletionEntry extends StatefulWidget {
  const AccountDeletionEntry({
    super.key,
    this.style = AccountDeletionEntryStyle.button,
    this.enabled = true,
    this.onRouteChanged,
    this.dependencies,
  });

  final AccountDeletionEntryStyle style;
  final bool enabled;
  final ValueChanged<bool>? onRouteChanged;
  final AccountDeletionEntryDependencies? dependencies;

  @override
  State<AccountDeletionEntry> createState() => _AccountDeletionEntryState();
}

class _AccountDeletionEntryState extends State<AccountDeletionEntry> {
  late final AccountDeletionEntryDependencies _auth;
  late final Stream<AccountEntrySession?> _authChanges;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _auth = widget.dependencies ?? FirebaseAccountDeletionEntryDependencies();
    _authChanges = _auth.authStateChanges();
  }

  Future<void> _open(String expectedUid) async {
    if (!mounted || !widget.enabled || _opening ||
        (_auth.currentSession?.uid != expectedUid ||
            _auth.currentSession?.isAnonymous != false)) {
      return;
    }

    setState(() => _opening = true);
    try {
      widget.onRouteChanged?.call(true);
      await _auth.openDeletion(context);
    } catch (_) {
      if (mounted &&
          _auth.currentSession?.uid == expectedUid &&
          _auth.currentSession?.isAnonymous == false) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        final l10n = AppLocalizations.of(context)!;
        messenger?.showSnackBar(
          SnackBar(content: Text(l10n.accountDeletionOpenFailed)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _opening = false);
        widget.onRouteChanged?.call(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final errorColor = Theme.of(context).colorScheme.error;

    return StreamBuilder<AccountEntrySession?>(
      stream: _authChanges,
      initialData: _auth.currentSession,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (snapshot.hasError || user == null || user.isAnonymous ||
            _auth.currentSession?.uid != user.uid) {
          return const SizedBox.shrink();
        }

        final VoidCallback? onPressed = widget.enabled && !_opening
            ? () => _open(user.uid)
            : null;

        if (widget.style == AccountDeletionEntryStyle.listTile) {
          return ListTile(
            enabled: onPressed != null,
            leading: Icon(Icons.delete_outline, color: errorColor),
            title: Text(
              l10n.accountDeletionTitle,
              style: TextStyle(color: errorColor),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: onPressed,
          );
        }

        return TextButton.icon(
          onPressed: onPressed,
          style: TextButton.styleFrom(foregroundColor: errorColor),
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.accountDeletionTitle),
        );
      },
    );
  }
}
