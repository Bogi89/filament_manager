import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Shared, localized Google-branded button for Web and Android.
/// Uses the official Google mark and Google Sans Medium font, bundled locally.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  static const logoAsset = 'assets/images/google/google_logo.png';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F1F1F),
        disabledBackgroundColor: Colors.white,
        disabledForegroundColor: const Color(0xFF5F6368),
        side: const BorderSide(color: Color(0xFF747775)),
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: const StadiumBorder(),
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: const TextStyle(
          fontFamily: 'GoogleSans',
          fontWeight: FontWeight.w500,
          fontSize: 14,
          height: 20 / 14,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            logoAsset,
            width: 20,
            height: 20,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 10),
          Flexible(child: Text(l10n.continueWithGoogle)),
        ],
      ),
    );
  }
}
