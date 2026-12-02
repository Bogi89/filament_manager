import 'package:google_sign_in/google_sign_in.dart';

/// Shared initialization for native Google authentication.
class GoogleAuthService {
  GoogleAuthService._();

  static Future<void>? _initialization;

  static Future<void> initialize() async {
    final operation = _initialization ??= GoogleSignIn.instance.initialize(
      serverClientId:
          '304336909121-ofo0j445gv11u7vl84cimao6165j6k5f.apps.googleusercontent.com',
    );
    try {
      await operation;
    } catch (_) {
      if (identical(_initialization, operation)) _initialization = null;
      rethrow;
    }
  }
}
