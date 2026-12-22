import 'dart:async';

import 'package:flutter/widgets.dart';

/// One observer for the root app, independent of authentication and routes.
class MonitoringLifecycle extends StatefulWidget {
  const MonitoringLifecycle({
    super.key,
    required this.trackEvent,
    required this.child,
  });

  final Future<bool> Function(String) trackEvent;
  final Widget child;

  @override
  State<MonitoringLifecycle> createState() => _MonitoringLifecycleState();
}

class _MonitoringLifecycleState extends State<MonitoringLifecycle>
    with WidgetsBindingObserver {
  bool _wasBackgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_track('app_started'));
  }

  Future<void> _track(String event) async {
    try {
      await widget.trackEvent(event);
    } catch (_) {
      // Monitoring must never interrupt the application.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _wasBackgrounded = true;
    } else if (state == AppLifecycleState.resumed && _wasBackgrounded) {
      _wasBackgrounded = false;
      unawaited(_track('app_resumed'));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
