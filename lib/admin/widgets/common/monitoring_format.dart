import 'package:intl/intl.dart';

/// Presentation only; never changes the underlying aggregate values.
class MonitoringFormat {
  MonitoringFormat._();

  static final _integer = NumberFormat.decimalPattern('de_DE');
  static final _decimal = NumberFormat('0.0', 'de_DE');

  static String? count(int? value) =>
      value == null ? null : _integer.format(value);

  static String percent(double fraction) =>
      '${_decimal.format(fraction * 100)} %';

  static String? money(int? cents, String? currency) {
    if (cents == null || currency != 'EUR' || cents < 0) return null;
    return '${_integer.format(cents ~/ 100)},${(cents % 100).toString().padLeft(2, '0')} €';
  }

  static String date(DateTime value) {
    final utc = value.toUtc();
    return '${_two(utc.day)}.${_two(utc.month)}.${utc.year}';
  }

  static String timestamp(DateTime value) {
    final utc = value.toUtc();
    return '${date(utc)}, ${_two(utc.hour)}:${_two(utc.minute)} Uhr (UTC)';
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
