import 'dart:typed_data';

import 'package:filament_manager_v2/services/inventory_backup_codec.dart';
import 'package:filament_manager_v2/services/inventory_backup_file_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bounded reader preserves bytes across chunks', () async {
    final result = await InventoryBackupFileService.readBounded(
      Stream.fromIterable([[123], [34, 120, 34], [125]]),
    );
    expect(result, [123, 34, 120, 34, 125]);
  });

  test('bounded reader permits the exact configured limit', () async {
    final result = await InventoryBackupFileService.readBounded(
      Stream.fromIterable([
        Uint8List(InventoryBackupCodec.maxBytes - 1),
        [1],
      ]),
    );
    expect(result.length, InventoryBackupCodec.maxBytes);
    expect(result.last, 1);
  });

  test('bounded reader rejects a stream exceeding the configured limit', () async {
    Stream<List<int>> chunks() async* {
      yield Uint8List(InventoryBackupCodec.maxBytes);
      yield [1];
    }

    await expectLater(
      InventoryBackupFileService.readBounded(chunks()),
      throwsA(isA<InventoryBackupFileSizeException>()),
    );
  });

  test('bounded reader propagates read errors without returning partial file', () async {
    Stream<List<int>> chunks() async* {
      yield [123];
      throw StateError('File read interrupted');
    }
    await expectLater(
      InventoryBackupFileService.readBounded(chunks()),
      throwsStateError,
    );
  });
}
