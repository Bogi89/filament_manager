import 'package:flutter/material.dart';

import '../../auth/widgets/account_deletion/account_deletion_entry.dart';
import '../../l10n/app_localizations.dart';
import '../common/app_hover_card.dart';
import 'account_settings_dependencies.dart';
import 'account_settings_controller.dart';
import 'expandable_settings_card.dart';

class AccountSettingsCard extends StatefulWidget {
  const AccountSettingsCard({super.key, this.dependencies});
  final AccountSettingsDependencies? dependencies;

  @override
  State<AccountSettingsCard> createState() => _AccountSettingsCardState();
}

class _AccountSettingsCardState extends State<AccountSettingsCard> {
  late final AccountSettingsDependencies _auth;
  late final AccountSettingsController _controller;
  bool get _blocked => _controller.blocked;

  @override
  void initState() {
    super.initState();
    _auth = widget.dependencies ?? FirebaseAccountSettingsDependencies();
    _controller = AccountSettingsController(dependencies: _auth, onChanged: () {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _signOut(int generation, String uid) => _controller.signOut(
    generation, uid,
    onSuccess: () {
      if (mounted) {
        _auth.openWelcome(context);
      }
    },
    onError: (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.signOutFailed(error.toString()))),
        );
      }
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppHoverCard(
      child: ExpandableSettingsCard(
        title: l10n.account,
        icon: Icons.person_outline,
        child: Builder(builder: (context) {
            final user = _controller.session;
            final generation = _controller.generation;
            if (!_controller.available) {
              return const SizedBox.shrink();
            }
            return Column(children: [
              if (user == null) ...[
                ListTile(
                  leading: const Icon(Icons.login),
                  title: Text(l10n.signIn),
                  subtitle: Text(l10n.signInSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  enabled: !_blocked,
                  onTap: _blocked ? null : () => _controller.openGuest(generation, () => _auth.openLogin(context)),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.person_add_alt_1),
                  title: Text(l10n.createAccount),
                  subtitle: Text(l10n.createAccountSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  enabled: !_blocked,
                  onTap: _blocked ? null : () => _controller.openGuest(generation, () => _auth.openRegistration(context)),
                ),
              ] else ...[
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(l10n.signOut),
                  subtitle: Text(l10n.signOutSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  enabled: !_blocked,
                  onTap: _blocked ? null : () => _signOut(generation, user.uid),
                ),
                if (!user.isAnonymous) ...[
                  const Divider(),
                  AccountDeletionEntry(
                    style: AccountDeletionEntryStyle.listTile,
                    key: ValueKey(generation),
                    dependencies: SettingsDeletionDependencies(_controller, generation),
                    enabled: !_blocked,
                  ),
                ],
              ],
            ]);
          },
        ),
      ),
    );
  }
}
