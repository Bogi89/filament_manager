// Shared parsing for aggregate-only callable responses.
Map<Object?, Object?>? monitoringMap(Object? value) =>
    value is Map ? Map<Object?, Object?>.from(value) : null;

int? monitoringCount(Object? value) {
  if (value is! num ||
      !value.isFinite ||
      value < 0 ||
      value > 9007199254740991 ||
      value != value.truncate()) {
    return null;
  }
  return value.toInt();
}

String? monitoringString(Object? value) => value is String ? value : null;

DateTime? monitoringDate(Object? value) {
  if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    return null;
  }
  final date = DateTime.tryParse('${value}T00:00:00Z');
  return date != null && date.toIso8601String().substring(0, 10) == value
      ? date
      : null;
}
