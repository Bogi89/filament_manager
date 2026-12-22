import 'monitoring_values.dart';

import 'monitoring_usage.dart';
import 'monitoring_inventory.dart';
import 'monitoring_premium.dart';
import 'monitoring_financial.dart';

class MonitoringAccounts {
  const MonitoringAccounts._({
    required this.total,
    required this.newToday,
    required this.newLast7Days,
    required this.newLast30Days,
    required this.anonymousAuthAccounts,
  });

  final int? total;
  final int? newToday;
  final int? newLast7Days;
  final int? newLast30Days;
  final int? anonymousAuthAccounts;

  static MonitoringAccounts? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringAccounts._(
      total: monitoringCount(map['total']),
      newToday: monitoringCount(map['newToday']),
      newLast7Days: monitoringCount(map['newLast7Days']),
      newLast30Days: monitoringCount(map['newLast30Days']),
      anonymousAuthAccounts: monitoringCount(map['anonymousAuthAccounts']),
    );
  }
}

class MonitoringGuests {
  const MonitoringGuests._({
    required this.startsToday,
    required this.startsTotal,
  });

  final int? startsToday;
  final int? startsTotal;

  static MonitoringGuests? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringGuests._(
      startsToday: monitoringCount(map['startsToday']),
      startsTotal: monitoringCount(map['startsTotal']),
    );
  }
}

class MonitoringOperational {
  const MonitoringOperational._({
    required this.registered,
    required this.inventory,
    required this.premium,
    required this.financial,
  });

  final MonitoringRegisteredInventory? registered;
  final MonitoringInventory? inventory;
  final MonitoringPremium? premium;
  final MonitoringFinancial? financial;

  static MonitoringOperational? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringOperational._(
      registered: MonitoringRegisteredInventory.parse(map['registered']),
      inventory: MonitoringInventory.parse(map['inventory']),
      premium: MonitoringPremium.parse(map['premium']),
      financial: MonitoringFinancial.parse(
        monitoringMap(map['purchases'])?['financial'],
      ),
    );
  }
}

/// Disabled responses never retain any statistics.
class MonitoringOverview {
  const MonitoringOverview._({
    required this.enabled,
    this.calculatedAt,
    this.accounts,
    this.guests,
    this.usage,
    this.platforms,
    this.dailySeries,
    this.periods,
    this.unclassifiedEvents,
    this.operational,
  });

  final bool enabled;
  final DateTime? calculatedAt;
  final MonitoringAccounts? accounts;
  final MonitoringGuests? guests;
  final MonitoringUsage? usage;
  final Map<String, MonitoringUsage>? platforms;
  final List<MonitoringDay>? dailySeries;
  final MonitoringPeriods? periods;
  final int? unclassifiedEvents;
  final MonitoringOperational? operational;

  factory MonitoringOverview.fromResponse(Object? value) {
    final map = monitoringMap(value);
    if (map == null || map['version'] != 2 || map['enabled'] is! bool) {
      throw const FormatException('Invalid monitoring response');
    }
    if (map['enabled'] == false) {
      return const MonitoringOverview._(enabled: false);
    }
    if (map['timezone'] != 'UTC' || map['scope'] != 'aggregate_events_only') {
      throw const FormatException('Unsupported monitoring scope');
    }
    final timestamp = monitoringString(map['calculatedAt']);
    return MonitoringOverview._(
      enabled: true,
      calculatedAt: timestamp != null && timestamp.endsWith('Z')
          ? DateTime.tryParse(timestamp)
          : null,
      accounts: MonitoringAccounts.parse(map['accounts']),
      guests: MonitoringGuests.parse(map['guests']),
      usage: MonitoringUsage.parse(map['usage']),
      platforms: parseMonitoringPlatforms(map['platforms']),
      dailySeries: parseMonitoringDays(map['dailySeries']),
      periods: MonitoringPeriods.parse(map['periods']),
      unclassifiedEvents: monitoringCount(map['unclassifiedEvents']),
      operational: MonitoringOperational.parse(map['operational']),
    );
  }
}
