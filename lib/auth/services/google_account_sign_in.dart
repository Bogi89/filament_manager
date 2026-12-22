import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import 'auth_loading_service.dart';
import 'google_auth_service.dart';
import 'guest_service.dart';

/// One Google authentication path for both entry pages.
/// Neither this flow nor the button changes trial or entitlement data.
class GoogleAccountSignIn {
  const GoogleAccountSignIn({
    this.authenticate = _authenticateWithGoogle,
    this.disableGuestMode = GuestService.disableGuestMode,
  });

  final Future<bool> Function() authenticate;
  final Future<void> Function() disableGuestMode;

  static Future<bool> _authenticateWithGoogle() async {
    final auth = FirebaseAuth.instance;
    if (kIsWeb) {
      await auth.setPersistence(Persistence.LOCAL);
      await auth.signInWithPopup(GoogleAuthProvider());
    } else {
      await GoogleAuthService.initialize();
      final googleUser = await GoogleSignIn.instance.authenticate();
      final credential = GoogleAuthProvider.credential(
        idToken: googleUser.authentication.idToken,
      );
      await auth.signInWithCredential(credential);
    }
    return auth.currentUser != null;
  }

  Future<void> run(
    BuildContext context, {
    required VoidCallback onAuthenticated,
    required VoidCallback onContinue,
  }) async {
    final loadingService = context.read<AuthLoadingService>();
    if (loadingService.loading) return;

    final failureMessage = AppLocalizations.of(context)!.signInFailed;
    loadingService.startLoading();
    try {
      if (!await authenticate()) {
        if (context.mounted) _showError(context, failureMessage);
        return;
      }

      await disableGuestMode();
      // Optional aggregate monitoring must not prevent authentication.
      try {
        onAuthenticated();
      } catch (_) {
        // Nothing to record from a failed optional monitoring callback.
      }
      if (context.mounted) onContinue();
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled && context.mounted) {
        _showError(context, error.toString());
      }
    } on FirebaseAuthException catch (error) {
      if (error.code != 'popup-closed-by-user' &&
          error.code != 'cancelled-popup-request' &&
          context.mounted) {
        _showError(context, error.message ?? error.code);
      }
    } catch (_) {
      if (context.mounted) _showError(context, failureMessage);
    } finally {
      loadingService.stopLoading();
    }
  }

  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
