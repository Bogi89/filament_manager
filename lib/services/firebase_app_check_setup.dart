import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Configures Firebase App Check without blocking normal app startup.
///
/// Web builds require --dart-define=FIREBASE_APPCHECK_WEB_SITE_KEY=...
/// and a corresponding Firebase Console registration. Monitoring stays
/// disabled independently until the consent and rollout requirements are met.
class FirebaseAppCheckSetup {
  const FirebaseAppCheckSetup._();

  static const String _webSiteKey = String.fromEnvironment(
    'FIREBASE_APPCHECK_WEB_SITE_KEY',
  );

  static Future<bool> initialize() async {
    try {
      if (kIsWeb) {
        if (_webSiteKey.isEmpty) {
          debugPrint('App Check: Web-Konfiguration noch nicht hinterlegt.');
          return false;
        }
        await FirebaseAppCheck.instance.activate(
          webProvider: ReCaptchaV3Provider(_webSiteKey),
        );
        return true;
      }

      if (defaultTargetPlatform == TargetPlatform.android) {
        await FirebaseAppCheck.instance.activate(
          androidProvider: kDebugMode
              ? AndroidProvider.debug
              : AndroidProvider.playIntegrity,
        );
        return true;
      }

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await FirebaseAppCheck.instance.activate(
          appleProvider: kDebugMode
              ? AppleProvider.debug
              : AppleProvider.deviceCheck,
        );
        return true;
      }

      return false;
    } catch (_) {
      debugPrint('App Check: Initialisierung fehlgeschlagen.');
      return false;
    }
  }
}
