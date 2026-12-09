import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../config/app_environment.dart';
import '../firebase_options.dart';
import 'firebase_app_check_setup.dart';

/// Initializes Firebase before any application service accesses it.
abstract final class FirebaseInitializationService {
  static const String _emulatorHost = '127.0.0.1';

  static const FirebaseOptions _demoOptions = FirebaseOptions(
    apiKey: 'demo-filalog-deletion-api-key',
    appId: '1:123456789:web:1234567890abcdef',
    messagingSenderId: '123456789',
    projectId: AppEnvironment.demoProjectId,
  );

  static Future<void> initialize() async {
    AppEnvironment.validate();

    if (AppEnvironment.isProduction) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await FirebaseAppCheckSetup.initialize();
      return;
    }

    // Never reuse a pre-existing app in emulator mode.
    if (Firebase.apps.isNotEmpty) {
      throw StateError('Firebase was initialized before emulator setup.');
    }

    final app = await Firebase.initializeApp(options: _demoOptions);
    if (app.options.projectId != AppEnvironment.demoProjectId) {
      throw StateError('Unexpected Firebase project in emulator mode.');
    }

    await FirebaseAuth.instanceFor(app: app).useAuthEmulator(
      _emulatorHost,
      AppEnvironment.authEmulatorPort,
    );
    FirebaseFirestore.instanceFor(app: app).useFirestoreEmulator(
      _emulatorHost,
      AppEnvironment.firestoreEmulatorPort,
    );
    FirebaseFunctions.instanceFor(
      app: app,
      region: AppEnvironment.functionsRegion,
    ).useFunctionsEmulator(
      _emulatorHost,
      AppEnvironment.functionsEmulatorPort,
    );
  }
}
