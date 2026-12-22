import 'dart:async';

import 'monitoring_v2_service.dart';

/// Optional telemetry must never interrupt the business operation.
void trackOptionalMonitoringEvent(String eventName) {
  unawaited(_trackSafely(eventName));
}

Future<void> _trackSafely(String eventName) async {
  try {
    await MonitoringV2Service().trackEvent(eventName);
  } catch (_) {
    // Monitoring is best effort, including service initialization.
  }
}
