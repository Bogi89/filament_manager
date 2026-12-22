import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'inventory_backup_codec.dart';

enum InventoryBackupExportResult { saved, cancelled, browserDownload }

class InventoryBackupFileSizeException extends FormatException {
  const InventoryBackupFileSizeException()
      : super('Backup file exceeds the size limit.');
}

/// File picker access only. No account data, logging or cloud writes here.
class InventoryBackupFileService {
  const InventoryBackupFileService();

  Future<Uint8List?> pickBackup() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      allowMultiple: false,
      withData: false,
      withReadStream: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    if (file.size > InventoryBackupCodec.maxBytes) {
      throw const InventoryBackupFileSizeException();
    }

    final stream = file.readStream;
    if (stream != null) return readBounded(stream);
    // Some platforms supply already-read bytes instead of a stream.
    final bytes = file.bytes;
    if (bytes == null) {
      throw StateError('Backup file cannot be read.');
    }
    if (bytes.length > InventoryBackupCodec.maxBytes) {
      throw const InventoryBackupFileSizeException();
    }
    return Uint8List.fromList(bytes);
  }

  /// Bound the read independently of the size reported by the file picker.
  static Future<Uint8List> readBounded(Stream<List<int>> stream) async {
    final builder = BytesBuilder();
    await for (final chunk in stream) {
      if (chunk.length > InventoryBackupCodec.maxBytes - builder.length) {
        throw const InventoryBackupFileSizeException();
      }
      builder.add(chunk);
    }
    return builder.takeBytes();
  }

  Future<InventoryBackupExportResult> saveBackup({
    required Uint8List bytes,
    required String dialogTitle,
  }) async {
    final path = await FilePicker.saveFile(
      dialogTitle: dialogTitle,
      fileName: 'filament_backup.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: bytes,
    );

    // In file_picker 11.x, the web implementation starts a browser download,
    // rather than confirming a file written to a particular local path.
    if (kIsWeb) return InventoryBackupExportResult.browserDownload;
    if (path == null || path.isEmpty) {
      return InventoryBackupExportResult.cancelled;
    }
    return InventoryBackupExportResult.saved;
  }
}
