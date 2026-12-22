import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../legal/withdrawal_page.dart';

/// Public legal entry point. Opening this page does not submit a withdrawal.
class WithdrawalAccessLink extends StatelessWidget {
  const WithdrawalAccessLink({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const WithdrawalPage(),
          ),
        );
      },
      child: Text(
        AppLocalizations.of(context)!.withdrawalAccessAction,
        textAlign: TextAlign.center,
      ),
    );
  }
}
