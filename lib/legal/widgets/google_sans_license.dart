import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Registers the locally bundled font notice in the existing licence dialog.
class GoogleSansLicense {
  GoogleSansLicense._();

  static bool _registered = false;

  static void register() {
    if (_registered) return;
    _registered = true;
    LicenseRegistry.addLicense(() async* {
      final notice = await rootBundle.loadString(
        'assets/fonts/GoogleSans-OFL.txt',
      );
      yield LicenseEntryWithLineBreaks(const ['Google Sans'], notice);
    });
  }
}
