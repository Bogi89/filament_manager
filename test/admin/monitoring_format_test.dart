import 'package:filament_manager_v2/admin/widgets/common/monitoring_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('German counts preserve zero and missing values', () {
    expect(MonitoringFormat.count(12500), '12.500');
    expect(MonitoringFormat.count(0), '0');
    expect(MonitoringFormat.count(null), isNull);
  });
  test('German percentages use decimal comma', () {
    expect(MonitoringFormat.percent(0.755), '75,5 %');
    expect(MonitoringFormat.percent(0), '0,0 %');
  });
  test('EUR cents remain exact and unknown currency is unavailable', () {
    expect(MonitoringFormat.money(1999, 'EUR'), '19,99 €');
    expect(MonitoringFormat.money(125099, 'EUR'), '1.250,99 €');
    expect(MonitoringFormat.money(0, 'EUR'), '0,00 €');
    expect(MonitoringFormat.money(null, 'EUR'), isNull);
    expect(MonitoringFormat.money(1999, 'USD'), isNull);
  });
  test('dates and timestamps preserve UTC across midnight', () {
    final value = DateTime.parse('2026-12-16T00:15:00+01:00');
    expect(MonitoringFormat.date(value), '15.12.2026');
    expect(MonitoringFormat.timestamp(value), '15.12.2026, 23:15 Uhr (UTC)');
  });
}
