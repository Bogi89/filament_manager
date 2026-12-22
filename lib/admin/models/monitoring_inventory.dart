import 'monitoring_values.dart';

class MonitoringInventory {
  const MonitoringInventory._({
    required this.filaments,
    required this.spools,
    required this.printJobs,
  });

  final int? filaments;
  final int? spools;
  final int? printJobs;

  static MonitoringInventory? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringInventory._(
      filaments: monitoringCount(map['filaments']),
      spools: monitoringCount(map['spools']),
      printJobs: monitoringCount(map['printJobs']),
    );
  }
}

class MonitoringRegisteredInventory {
  const MonitoringRegisteredInventory._({
    required this.withFilaments,
    required this.withoutFilaments,
    required this.totalWithAppData,
  });

  final int? withFilaments;
  final int? withoutFilaments;
  final int? totalWithAppData;

  static MonitoringRegisteredInventory? parse(Object? value) {
    final map = monitoringMap(value);
    if (map == null) return null;
    return MonitoringRegisteredInventory._(
      withFilaments: monitoringCount(map['withFilaments']),
      withoutFilaments: monitoringCount(map['withoutFilaments']),
      totalWithAppData: monitoringCount(map['totalWithAppData']),
    );
  }
}
