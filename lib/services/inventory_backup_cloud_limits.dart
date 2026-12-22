import 'dart:convert';

import 'inventory_backup_codec.dart';

/// A valid JSON backup can still be too large for the cloud schema.
class InventoryBackupCloudSizeException extends FormatException {
  const InventoryBackupCloudSizeException()
      : super('Backup exceeds the cloud inventory size limit.');
}

/// Preflight for the existing single-document Firestore inventory schema.
/// This is deliberately conservative, not a guarantee of server acceptance.
/// Leave room for the document path, revision and other merged fields.
class InventoryBackupCloudLimits {
  InventoryBackupCloudLimits._();

  static const int maxEstimatedFieldBytes = 900 * 1024;

  static void validate(InventoryBackup backup) {
    final bytes = _valueSize({
      'filaments': backup.filaments.map((item) => item.toJson()).toList(),
      'jobs': backup.jobs.map((item) => item.toJson()).toList(),
      'inventoryRevision': 0,
    });
    if (bytes > maxEstimatedFieldBytes) {
      throw const InventoryBackupCloudSizeException();
    }
  }

  // Based on the Firestore storage-size calculation. Values originate from
  // validated model serialization, not arbitrary fields in the input JSON.
  // https://firebase.google.com/docs/firestore/storage-size
  static int _valueSize(Object? value) {
    if (value == null || value is bool) return 1;
    if (value is num) return 8;
    if (value is String) return utf8.encode(value).length + 1;
    if (value is List) {
      return value.fold<int>(0, (total, item) => total + _valueSize(item));
    }
    if (value is Map<String, dynamic>) {
      return value.entries.fold<int>(
        32,
        (total, entry) =>
            total + _valueSize(entry.key) + _valueSize(entry.value),
      );
    }
    throw const FormatException('Unsupported cloud inventory field.');
  }
}
