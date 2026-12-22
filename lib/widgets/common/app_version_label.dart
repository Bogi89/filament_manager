import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../l10n/app_localizations.dart';

/// Displays the version reported by the running application's package metadata.
///
/// An unavailable version is omitted rather than replaced with a potentially
/// incorrect release number. The lookup never blocks the surrounding UI.
class AppVersionLabel extends StatefulWidget {
  const AppVersionLabel({
    super.key,
    this.style,
    this.textAlign,
    this.loadVersion,
  });

  final TextStyle? style;
  final TextAlign? textAlign;

  /// Optional lookup override for deterministic widget tests.
  final Future<String> Function()? loadVersion;

  @override
  State<AppVersionLabel> createState() => _AppVersionLabelState();
}

class _AppVersionLabelState extends State<AppVersionLabel> {
  late final Future<String?> _version;

  @override
  void initState() {
    super.initState();
    _version = _readVersion();
  }

  Future<String?> _readVersion() async {
    try {
      final loader = widget.loadVersion;
      final raw = loader == null
          ? (await PackageInfo.fromPlatform()).version
          : await loader();
      final version = raw.trim();

      if (version.isEmpty || version.toLowerCase() == 'unknown') {
        return null;
      }

      return version;
    } catch (_) {
      // App metadata is informational; loading errors must not block access
      // to legal information or settings.
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _version,
      builder: (context, snapshot) {
        final version = snapshot.data;

        if (version == null) {
          return const SizedBox.shrink();
        }

        return Text(
          AppLocalizations.of(context)!.version(version),
          style: widget.style,
          textAlign: widget.textAlign,
        );
      },
    );
  }
}
