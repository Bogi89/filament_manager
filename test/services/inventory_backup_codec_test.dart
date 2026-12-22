import 'dart:convert';
import 'dart:typed_data';

import 'package:filament_manager_v2/models/print_job.dart';
import 'package:filament_manager_v2/services/inventory_backup_codec.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _filament() => {
  'id': 'filament-1',
  'brand': 'Test',
  'material': 'PLA',
  'variant': 'Silk',
  'diameter': 1.75,
  'density': 1.24,
  'totalWeight': 2000,
  'remainingWeight': 1150,
  'price': 19.99,
  'nozzleTemp': 210,
  'bedTemp': 55,
  'color': 0xFF0000FF,
  'colorType': 'multi',
  'colors': [0xFF0000FF, 0xFFFF00FF],
  'colorNames': ['Blue', 'Purple'],
  'filamentColors': [
    {'name': 'Blue', 'hex': '#0000FF', 'isCustom': false},
    {'name': 'Purple', 'hex': '#FF00FF', 'isCustom': true},
  ],
  'spools': [
    {
      'id': 'spool-1',
      'weight': 400,
      'price': 9.99,
      'storageLocation': 'Regal',
      'storagePosition': 'A1',
    },
    {
      'id': 'spool-2',
      'weight': 750,
      'storageLocation': 'Regal',
      'storagePosition': 'A2',
    },
  ],
};

Map<String, dynamic> _job() => {
  'projectName': 'Druckauftrag äöü',
  'filamentId': 'filament-1',
  'filamentBrand': 'Test',
  'material': 'PLA',
  'variant': 'Silk',
  'color': 0xFF0000FF,
  'colors': [0xFF0000FF, 0xFFFF00FF],
  'colorNames': ['Blue', 'Purple'],
  'weightUsed': 150,
  'printMinutes': 90,
  'printHours': 1.5,
  'totalCost': 4.5,
  'date': '2026-11-10T12:00:00.000Z',
  'extendedCosts': {
    'enabled': true,
    'selected': ['maintenance', 'profitMarkup'],
    'values': {'maintenance': 1.2},
  },
  'costBreakdown': {'filamentCost': 1.5, 'productionCost': 4.5},
  'sellingPrice': 5.2,
  'stockDeducted': true,
  'spoolUsage': {'spool-1': 100, 'spool-2': 50},
  'calculationInputs': {'watt': 150, 'spoolWeight': 1000},
};

Uint8List _bytes(Object? data) =>
    Uint8List.fromList(utf8.encode(jsonEncode(data)));

Map<String, dynamic> _backup({
  List<Object?>? filaments,
  List<Object?>? jobs,
}) => {
  'filaments': filaments ?? [_filament()],
  'jobs': jobs ?? [_job()],
  'exportDate': '2026-12-22T06:00:00.000Z',
};

void main() {
  test('current format round-trip preserves inventory and history', () {
    final initial = InventoryBackupCodec.decode(_bytes(_backup()));
    final encoded = InventoryBackupCodec.encode(
      filaments: initial.filaments,
      jobs: initial.jobs,
      exportedAt: DateTime.utc(2026, 12, 22),
    );
    final raw = jsonDecode(utf8.decode(encoded)) as Map<String, dynamic>;
    expect(raw.keys, unorderedEquals(['filaments', 'jobs', 'exportDate']));
    final restored = InventoryBackupCodec.decode(encoded);
    expect(restored.filaments.single.toJson(), initial.filaments.single.toJson());
    expect(restored.jobs.single.toJson(), initial.jobs.single.toJson());
    expect(restored.filaments.single.density, 1.24);
    expect(restored.filaments.single.spools.last.id, 'spool-2');
    expect(restored.filaments.single.spools.first.price, 9.99);
    expect(restored.filaments.single.spools.last.price, isNull);
    expect(restored.jobs.single.spoolUsage, {'spool-1': 100, 'spool-2': 50});
    expect(restored.jobs.single.printMinutes, 90);
    expect(restored.jobs.single.calculationInputs['watt'], 150);
    expect(restored.jobs.single.extendedCosts.enabled, isTrue);
    expect(restored.jobs.single.stockDeducted, isTrue);
    expect(restored.jobs.single.sellingPrice, 5.2);
    expect(restored.jobs.single.toJson()['printHours'], 1.5);
    expect(identical(initial.filaments.single, restored.filaments.single), isFalse);
  });

  test('legacy hours, missing spool data, IDs and density remain readable', () {
    final filament = _filament()
      ..remove('id')
      ..remove('density')
      ..remove('spools')
      ..remove('filamentColors')
      ..remove('colors')
      ..remove('colorNames')
      ..remove('variant');
    final job = _job()
      ..remove('printMinutes')
      ..remove('extendedCosts')
      ..remove('costBreakdown')
      ..remove('spoolUsage')
      ..remove('calculationInputs')
      ..remove('stockDeducted')
      ..remove('colors')
      ..remove('colorNames')
      ..remove('sellingPrice')
      ..['printHours'] = '1,5';
    final backup = InventoryBackupCodec.decode(
      _bytes(_backup(filaments: [filament], jobs: [job])..remove('exportDate')),
    );
    expect(backup.filaments.single.id, isNotEmpty);
    expect(backup.filaments.single.density, isNull);
    expect(backup.filaments.single.variant, 'Standard');
    expect(backup.filaments.single.spools.single.weight, 1150);
    expect(backup.filaments.single.spools.single.id, isNotEmpty);
    expect(backup.jobs.single.printMinutes, 90);
    expect(backup.jobs.single.extendedCosts.enabled, isFalse);
    expect(backup.jobs.single.spoolUsage, isEmpty);
  });

  test('empty backup and historical jobs without current spool are accepted', () {
    final empty = InventoryBackupCodec.decode(
      _bytes(_backup(filaments: [], jobs: [])),
    );
    expect(empty.filaments, isEmpty);
    expect(empty.jobs, isEmpty);
    final historic = InventoryBackupCodec.decode(_bytes(_backup(filaments: [])));
    expect(historic.filaments, isEmpty);
    expect(historic.jobs.single.filamentId, 'filament-1');
  });

  test('signed manual adjustment and actual profit survive serialization', () {
    final job = _job()
      ..['costBreakdown'] = {
        'manualAdjustment': -2.0,
        'actualProfit': '-0,5',
        'productionCost': 4.5,
      };
    final parsed = InventoryBackupCodec.decode(_bytes(_backup(jobs: [job])));
    final restored = InventoryBackupCodec.decode(
      InventoryBackupCodec.encode(filaments: parsed.filaments, jobs: parsed.jobs),
    );
    expect(restored.jobs.single.costBreakdown['manualAdjustment'], -2);
    expect(restored.jobs.single.costBreakdown['actualProfit'], -0.5);
    expect(restored.jobs.single.costBreakdown['productionCost'], 4.5);
    // Existing permissive model decoding still ignores unrelated negatives.
    final model = PrintJob.fromJson(
      _job()..['costBreakdown'] = {'filamentCost': -1, 'manualAdjustment': -2},
    );
    expect(model.costBreakdown, {'manualAdjustment': -2});
  });

  test('invalid JSON, invalid UTF-8 and oversized files are rejected', () {
    for (final bytes in [
      Uint8List(0),
      Uint8List.fromList([0xFF]),
      Uint8List.fromList(utf8.encode('{"filaments":')),
      Uint8List(InventoryBackupCodec.maxBytes + 1),
    ]) {
      expect(() => InventoryBackupCodec.decode(bytes), throwsFormatException);
    }
  });

  test('missing or non-array inventory and history fields are rejected', () {
    for (final raw in [
      [],
      {'filaments': []},
      {'jobs': []},
      {'filaments': [], 'jobs': {}},
      {'filaments': 'invalid', 'jobs': []},
      {'filaments': [], 'jobs': null},
    ]) {
      expect(() => InventoryBackupCodec.decode(_bytes(raw)), throwsFormatException);
    }
  });

  test('malformed second inventory or history record rejects whole file', () {
    for (final raw in [
      _backup(filaments: [_filament(), 42]),
      _backup(filaments: [_filament(), _filament()..remove('material')]),
      _backup(jobs: [_job(), _job()..remove('date')]),
      _backup(jobs: [_job(), 'invalid']),
    ]) {
      expect(() => InventoryBackupCodec.decode(_bytes(raw)), throwsFormatException);
    }
  });

  test('duplicate inventory and per-filament spool identifiers are rejected', () {
    expect(
      () => InventoryBackupCodec.decode(_bytes(_backup(filaments: [_filament(), _filament()]))),
      throwsFormatException,
    );
    final filament = _filament()
      ..['spools'] = [
        {'id': 'duplicate', 'weight': 100},
        {'id': 'duplicate', 'weight': 200},
      ];
    expect(
      () => InventoryBackupCodec.decode(_bytes(_backup(filaments: [filament]))),
      throwsFormatException,
    );
  });

  test('invalid colors, spool entries and prices are not silently dropped', () {
    for (final filament in [
      _filament()..['colors'] = [0xFF000000, 'invalid'],
      _filament()..['color'] = 0x100000000,
      _filament()..['filamentColors'] = [{'name': 'Test', 'hex': 'invalid'}],
      _filament()..['spools'] = [42],
      _filament()..['spools'] = [{'weight': 10, 'price': 'invalid'}],
      _filament()..['remainingWeight'] = -1,
      _filament()..['nozzleTemp'] = 210.5,
    ]) {
      expect(
        () => InventoryBackupCodec.decode(_bytes(_backup(filaments: [filament]))),
        throwsFormatException,
      );
    }
  });

  test('invalid job duration, date and nested costs are rejected', () {
    for (final job in [
      _job()..['date'] = 'invalid',
      _job()..['printMinutes'] = -1,
      _job()..remove('printMinutes')..remove('printHours'),
      _job()..['costBreakdown'] = {'filamentCost': -1},
      _job()..['calculationInputs'] = {'watt': 'NaN'},
      _job()..['extendedCosts'] = {'selected': ['unknown']},
      _job()..['spoolUsage'] = {'spool-1': 0},
      _job()..['stockDeducted'] = 'true',
    ]) {
      expect(
        () => InventoryBackupCodec.decode(_bytes(_backup(jobs: [job]))),
        throwsFormatException,
      );
    }
  });

  test('non-finite numbers and overflowing legacy hours are rejected', () {
    final json = jsonEncode(_backup()).replaceFirst('"price":19.99', '"price":1e999');
    expect(
      () => InventoryBackupCodec.decode(Uint8List.fromList(utf8.encode(json))),
      throwsFormatException,
    );
    final job = _job()..remove('printMinutes')..['printHours'] = 1e308;
    expect(
      () => InventoryBackupCodec.decode(_bytes(_backup(jobs: [job]))),
      throwsFormatException,
    );
  });

  test('encoding refuses invalid model state instead of writing unusable backup', () {
    final valid = InventoryBackupCodec.decode(_bytes(_backup()));
    valid.filaments.single.price = -1;
    expect(
      () => InventoryBackupCodec.encode(filaments: valid.filaments, jobs: valid.jobs),
      throwsFormatException,
    );
  });

  test('UTF-8 BOM is accepted and minutes take precedence over old hours', () {
    final job = _job()..['printHours'] = 2;
    final bytes = _bytes(_backup(jobs: [job]));
    final decoded = InventoryBackupCodec.decode(
      Uint8List.fromList([0xEF, 0xBB, 0xBF, ...bytes]),
    );
    expect(decoded.jobs.single.printMinutes, 90);
  });
}
