import 'monitoring_values.dart';

const monitoringEvents = <String>{
  'app_started',
  'app_resumed',
  'guest_started',
  'screen_viewed',
  'registration_opened',
  'registration_attempted',
  'registration_completed',
  'email_verified',
  'login_opened',
  'login_completed',
  'filament_added',
  'filament_updated',
  'filament_deleted',
  'spool_added',
  'spool_deleted',
  'calculation_completed',
  'print_job_save_attempted',
  'print_job_saved',
  'print_job_save_failed',
  'print_job_updated',
  'print_job_deleted',
  'trial_started',
  'trial_expired',
  'premium_page_opened',
  'premium_purchase_started',
  'premium_purchase_completed',
};
const monitoringScreens = <String>{
  'dashboard',
  'filaments',
  'calculator',
  'history',
  'statistics',
  'settings',
};
const monitoringPlatforms = <String>{
  'web',
  'android',
  'ios',
  'windows',
  'macos',
  'linux',
  'fuchsia',
};
Map<String, int?>? _counts(Object? value, Set<String> allowed) {
  final map = monitoringMap(value);
  if (map == null) return null;
  return Map.unmodifiable({
    for (final key in allowed)
      if (map.containsKey(key)) key: monitoringCount(map[key]),
  });
}

Map<String, MonitoringUsage>? _platforms(
  Object? value, {
  bool wrapped = false,
}) {
  final map = monitoringMap(value);
  if (map == null) return null;
  final result = <String, MonitoringUsage>{};
  for (final key in monitoringPlatforms) {
    final platform = monitoringMap(map[key]);
    final raw = wrapped
        ? (platform == null ? null : platform['usage'])
        : map[key];
    final usage = MonitoringUsage.parse(raw);
    if (usage != null) result[key] = usage;
  }
  return Map.unmodifiable(result);
}

class MonitoringUsage {
  const MonitoringUsage._({
    required this.totalEvents,
    required this.appStartsToday,
    required this.appResumesToday,
    required this.events,
    required this.screenViews,
  });

  final int? totalEvents;
  final int? appStartsToday;
  final int? appResumesToday;
  final Map<String, int?>? events;
  final Map<String, int?>? screenViews;

  static MonitoringUsage? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringUsage._(
      totalEvents: monitoringCount(map['totalEvents']),
      appStartsToday: monitoringCount(map['appStartsToday']),
      appResumesToday: monitoringCount(map['appResumesToday']),
      events: _counts(map['events'], monitoringEvents),
      screenViews: _counts(map['screenViews'], monitoringScreens),
    );
  }
}

class MonitoringDay {
  const MonitoringDay._({
    required this.date,
    required this.usage,
    required this.platforms,
    required this.unclassifiedEvents,
  });

  final DateTime? date;
  final MonitoringUsage? usage;
  final Map<String, MonitoringUsage>? platforms;
  final int? unclassifiedEvents;

  static MonitoringDay? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringDay._(
      date: monitoringDate(map['date']),
      usage: MonitoringUsage.parse(map),
      platforms: _platforms(map['platforms']),
      unclassifiedEvents: monitoringCount(map['unclassifiedEvents']),
    );
  }
}

class MonitoringPeriod {
  const MonitoringPeriod._({
    required this.from,
    required this.to,
    required this.usage,
    required this.platforms,
    required this.observedDays,
    required this.unclassifiedEvents,
  });

  final DateTime? from;
  final DateTime? to;
  final MonitoringUsage? usage;
  final Map<String, MonitoringUsage>? platforms;
  final int? observedDays;
  final int? unclassifiedEvents;

  static MonitoringPeriod? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringPeriod._(
      from: monitoringDate(map['from']),
      to: monitoringDate(map['to']),
      usage: MonitoringUsage.parse(map),
      platforms: _platforms(map['platforms']),
      observedDays: monitoringCount(map['observedDays']),
      unclassifiedEvents: monitoringCount(map['unclassifiedEvents']),
    );
  }
}

class MonitoringPeriods {
  const MonitoringPeriods._({
    required this.today,
    required this.yesterday,
    required this.last7Days,
    required this.last30Days,
  });

  final MonitoringPeriod? today;
  final MonitoringPeriod? yesterday;
  final MonitoringPeriod? last7Days;
  final MonitoringPeriod? last30Days;

  static MonitoringPeriods? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringPeriods._(
      today: MonitoringPeriod.parse(map['today']),
      yesterday: MonitoringPeriod.parse(map['yesterday']),
      last7Days: MonitoringPeriod.parse(map['last7Days']),
      last30Days: MonitoringPeriod.parse(map['last30Days']),
    );
  }
}

Map<String, MonitoringUsage>? parseMonitoringPlatforms(Object? value) =>
    _platforms(value, wrapped: true);

List<MonitoringDay>? parseMonitoringDays(Object? value) {
  if (value is! List) return null;
  final days = <DateTime, MonitoringDay>{};
  for (final raw in value) {
    final day = MonitoringDay.parse(raw);
    final date = day?.date;
    if (day != null && date != null) days.putIfAbsent(date, () => day);
  }
  final sorted = days.values.toList()
    ..sort((a, b) => a.date!.compareTo(b.date!));
  return List.unmodifiable(sorted);
}
