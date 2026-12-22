import 'dart:convert';
import 'dart:typed_data';

import '../models/extended_costs.dart';
import '../models/filament.dart';
import '../models/print_job.dart';

/// Parsed inventory and history, independent of the currently loaded AppState.
/// The lists cannot be structurally modified; their model instances are local
/// to this decoded backup.
class InventoryBackup {
  final List<Filament> filaments;
  final List<PrintJob> jobs;

  InventoryBackup._(List<Filament> filaments, List<PrintJob> jobs)
    : filaments = List.unmodifiable(filaments),
      jobs = List.unmodifiable(jobs);
}

/// Validates the existing JSON backup format before any inventory is changed.
/// This service performs no local storage, authentication or network operations.
class InventoryBackupCodec {
  InventoryBackupCodec._();

  static const int maxBytes = 10 * 1024 * 1024;

  static Uint8List encode({
    required List<Filament> filaments,
    required List<PrintJob> jobs,
    DateTime? exportedAt,
  }) {
    final data = <String, dynamic>{
      'filaments': filaments.map((filament) => filament.toJson()).toList(),
      'jobs': jobs.map((job) => job.toJson()).toList(),
      'exportDate': (exportedAt ?? DateTime.now()).toIso8601String(),
    };
    final bytes = Uint8List.fromList(
      utf8.encode(const JsonEncoder.withIndent('  ').convert(data)),
    );
    // Never create a backup that this codec cannot read again.
    decode(bytes);
    return bytes;
  }

  static InventoryBackup decode(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > maxBytes) {
      _invalid('file size');
    }

    final Object? decoded;
    try {
      // Dart's UTF-8 decoder also accepts an initial UTF-8 BOM.
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      _invalid('JSON or UTF-8');
    }

    final root = _object(decoded, 'backup');
    final rawFilaments = _array(root['filaments'], 'filaments');
    final rawJobs = _array(root['jobs'], 'jobs');
    if (root['exportDate'] != null) {
      _date(root['exportDate'], 'exportDate');
    }
    final filaments = <Filament>[];
    final jobs = <PrintJob>[];
    final filamentIds = <String>{};

    for (var i = 0; i < rawFilaments.length; i++) {
      final path = 'filaments[$i]';
      final raw = _object(rawFilaments[i], path);
      _validateFilament(raw, path);
      final filament = Filament.fromJson(raw);
      if (!filamentIds.add(filament.id)) {
        _invalid('$path.id (duplicate)');
      }
      final spoolIds = <String>{};
      for (final spool in filament.spools) {
        if (!spoolIds.add(spool.id)) {
          _invalid('$path.spools (duplicate id)');
        }
      }
      filaments.add(filament);
    }
    for (var i = 0; i < rawJobs.length; i++) {
      final path = 'jobs[$i]';
      final raw = _object(rawJobs[i], path);
      _validateJob(raw, path);
      jobs.add(PrintJob.fromJson(raw));
    }

    // Historical jobs may legitimately refer to deleted filaments or spools.
    return InventoryBackup._(filaments, jobs);
  }

  static void _validateFilament(Map<String, dynamic> raw, String path) {
    _string(raw['brand'], '$path.brand');
    _string(raw['material'], '$path.material');
    _optionalId(raw['id'], '$path.id');
    _optionalString(raw['variant'], '$path.variant');
    _optionalString(raw['colorType'], '$path.colorType');
    for (final key in [
      'diameter',
      'totalWeight',
      'remainingWeight',
      'price',
    ]) {
      _number(raw[key], '$path.$key');
    }
    for (final key in ['nozzleTemp', 'bedTemp']) {
      _integer(raw[key], '$path.$key');
    }
    if (raw['density'] != null) {
      _number(raw['density'], '$path.density');
    }
    if (raw['color'] != null) {
      _color(raw['color'], '$path.color');
    }
    _validateColorLists(raw, path);

    final rawDetails = raw['filamentColors'];
    if (rawDetails != null) {
      final details = _array(rawDetails, '$path.filamentColors');
      for (var i = 0; i < details.length; i++) {
        final field = '$path.filamentColors[$i]';
        final entry = _object(details[i], field);
        _string(entry['name'], '$field.name');
        final hex = entry['hex'];
        if (hex is! String ||
            !RegExp(r'^#?(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$')
                .hasMatch(hex.trim())) {
          _invalid('$field.hex');
        }
        _optionalBool(entry['isCustom'], '$field.isCustom');
      }
    }

    final rawSpools = raw['spools'];
    if (rawSpools != null) {
      final spools = _array(rawSpools, '$path.spools');
      for (var i = 0; i < spools.length; i++) {
        final field = '$path.spools[$i]';
        final entry = _object(spools[i], field);
        _optionalId(entry['id'], '$field.id');
        _number(entry['weight'], '$field.weight');
        if (entry['price'] != null) {
          _number(entry['price'], '$field.price');
        }
        _optionalString(entry['storageLocation'], '$field.storageLocation');
        _optionalString(entry['storagePosition'], '$field.storagePosition');
      }
    }
  }

  static void _validateJob(Map<String, dynamic> raw, String path) {
    for (final key in ['projectName', 'filamentBrand', 'material', 'variant']) {
      // Older models allowed absent text fields, but never structured values.
      _optionalString(raw[key], '$path.$key');
    }
    _optionalId(raw['filamentId'], '$path.filamentId');
    _color(raw['color'], '$path.color');
    _validateColorLists(raw, path);
    _number(raw['weightUsed'], '$path.weightUsed');
    _number(raw['totalCost'], '$path.totalCost');
    _date(raw['date'], '$path.date');
    final minutes = raw['printMinutes'];
    final hours = raw['printHours'];
    if (minutes == null && hours == null) {
      _invalid('$path.printMinutes/printHours');
    }
    if (minutes != null) {
      _number(minutes, '$path.printMinutes', allowString: true);
    }
    if (hours != null) {
      final value = _number(hours, '$path.printHours', allowString: true);
      if (!(value * 60).isFinite) {
        _invalid('$path.printHours');
      }
    }

    _optionalBool(raw['stockDeducted'], '$path.stockDeducted');
    if (raw['sellingPrice'] != null) {
      _number(raw['sellingPrice'], '$path.sellingPrice', allowString: true);
    }
    _numericMap(
      raw['costBreakdown'],
      '$path.costBreakdown',
      signedKeys: PrintJob.signedCostBreakdownKeys,
    );
    _numericMap(raw['calculationInputs'], '$path.calculationInputs');
    _numericMap(
      raw['spoolUsage'],
      '$path.spoolUsage',
      strictlyPositive: true,
      allowDecimalComma: false,
    );
    if (raw['extendedCosts'] != null) {
      final costs = _object(raw['extendedCosts'], '$path.extendedCosts');
      _optionalBool(costs['enabled'], '$path.extendedCosts.enabled');
      if (costs['selected'] != null) {
        final selected = _array(
          costs['selected'],
          '$path.extendedCosts.selected',
        );
        final known = ExtendedCostType.values.map((type) => type.name).toSet();
        for (var i = 0; i < selected.length; i++) {
          if (!known.contains(selected[i])) {
            _invalid('$path.extendedCosts.selected[$i]');
          }
        }
      }
      _numericMap(costs['values'], '$path.extendedCosts.values');
    }
  }

  static void _validateColorLists(Map<String, dynamic> raw, String path) {
    if (raw['colors'] != null) {
      final colors = _array(raw['colors'], '$path.colors');
      for (var i = 0; i < colors.length; i++) {
        _color(colors[i], '$path.colors[$i]');
      }
    }
    if (raw['colorNames'] != null) {
      final names = _array(raw['colorNames'], '$path.colorNames');
      for (var i = 0; i < names.length; i++) {
        _string(names[i], '$path.colorNames[$i]');
      }
    }
  }

  static void _numericMap(
    Object? raw,
    String path, {
    Set<String> signedKeys = const {},
    bool strictlyPositive = false,
    bool allowDecimalComma = true,
  }) {
    if (raw == null) return;
    final map = _object(raw, path);
    for (final entry in map.entries) {
      // Do not put user-controlled keys or values into the error message.
      if (entry.key.isEmpty) _invalid(path);
      final number = _number(
        entry.value,
        path,
        allowString: true,
        allowDecimalComma: allowDecimalComma,
        signed: signedKeys.contains(entry.key),
      );
      if (strictlyPositive && number <= 0) _invalid(path);
    }
  }

  static Map<String, dynamic> _object(Object? value, String path) {
    if (value is! Map<String, dynamic>) _invalid(path);
    return value;
  }

  static List<dynamic> _array(Object? value, String path) {
    if (value is! List) _invalid(path);
    return value;
  }

  static void _string(Object? value, String path) {
    if (value is! String) _invalid(path);
  }

  static void _optionalString(Object? value, String path) {
    if (value != null) _string(value, path);
  }

  static void _optionalId(Object? value, String path) {
    if (value != null && (value is! String || value.trim().isEmpty)) {
      _invalid(path);
    }
  }

  static void _optionalBool(Object? value, String path) {
    if (value != null && value is! bool) _invalid(path);
  }

  static double _number(
    Object? value,
    String path, {
    bool allowString = false,
    bool allowDecimalComma = true,
    bool signed = false,
  }) {
    final double? number;
    if (value is num) {
      number = value.toDouble();
    } else if (allowString && value is String) {
      number = double.tryParse(
        allowDecimalComma ? value.replaceAll(',', '.') : value,
      );
    } else {
      number = null;
    }
    if (number == null || !number.isFinite || (!signed && number < 0)) {
      _invalid(path);
    }
    return number;
  }

  static void _integer(Object? value, String path) {
    final number = _number(value, path);
    if (number.truncateToDouble() != number) _invalid(path);
  }

  static void _color(Object? value, String path) {
    final number = _number(value, path);
    if (number > 0xFFFFFFFF || number.truncateToDouble() != number) {
      _invalid(path);
    }
  }

  static void _date(Object? value, String path) {
    if (value is! String || DateTime.tryParse(value) == null) {
      _invalid(path);
    }
  }

  static Never _invalid(String path) {
    throw FormatException('Invalid inventory backup: $path');
  }
}
