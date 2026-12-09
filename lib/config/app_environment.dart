import 'package:flutter/foundation.dart';

/// Compile-time environment configuration for FilaLog.
///
/// Emulator mode must be explicitly selected. Invalid configurations must
/// fail before Firebase initialization; callers must invoke [validate].
abstract final class AppEnvironment {
  static const String _mode = String.fromEnvironment(
    'FILALOG_ENVIRONMENT',
    defaultValue: 'production',
  );

  static const String demoProjectId = 'demo-filalog-deletion';
  static const int authEmulatorPort = 9099;
  static const int firestoreEmulatorPort = 8080;
  static const int functionsEmulatorPort = 5001;
  static const String functionsRegion = 'europe-west1';

  static bool get isEmulator => _mode == 'emulator';
  static bool get isProduction => _mode == 'production';

  /// Unknown modes also deny payment access.
  static bool get allowsExternalPayments => isProduction;

  /// Must run before initializing any Firebase or payment service.
  static void validate() {
    if (!isProduction && !isEmulator) {
      throw StateError('Invalid FILALOG_ENVIRONMENT configuration.');
    }

    if (isEmulator && !kIsWeb) {
      throw StateError('FilaLog emulator mode currently supports web only.');
    }
  }
}
