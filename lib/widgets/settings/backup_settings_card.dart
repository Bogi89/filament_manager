import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/inventory_backup_cloud_limits.dart';
import '../../services/inventory_backup_codec.dart';
import '../../services/inventory_backup_file_service.dart';
import '../../state/app_state.dart';
import 'expandable_settings_card.dart';

class BackupSettingsCard extends StatefulWidget {
  const BackupSettingsCard({
    super.key,
    required this.appState,
    this.fileService = const InventoryBackupFileService(),
    this.initiallyExpanded = false,
  });

  final AppState appState;
  final InventoryBackupFileService fileService;
  final bool initiallyExpanded;

  @override
  State<BackupSettingsCard> createState() => _BackupSettingsCardState();
}

class _BackupSettingsCardState extends State<BackupSettingsCard> {
  bool _busy = false;

  bool _isCurrent(AppState appState) =>
      mounted && identical(appState, widget.appState);

  void _message(AppState appState, String Function(AppLocalizations) text) {
    if (!_isCurrent(appState)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text(AppLocalizations.of(context)!))),
    );
  }

  Future<void> _exportBackup() async {
    final appState = widget.appState;
    if (_busy || appState.inventoryEditingBlocked) return;
    setState(() => _busy = true);
    try {
      final bytes = InventoryBackupCodec.encode(
        filaments: appState.filaments,
        jobs: appState.jobs,
      );
      final result = await widget.fileService.saveBackup(
        bytes: bytes,
        dialogTitle: AppLocalizations.of(context)!.backupSaveDialog,
      );
      switch (result) {
        case InventoryBackupExportResult.saved:
          _message(appState, (l10n) => l10n.backupCreated);
          break;
        case InventoryBackupExportResult.browserDownload:
          _message(appState, (l10n) => l10n.backupBrowserDownload);
          break;
        case InventoryBackupExportResult.cancelled:
          break;
      }
    } catch (_) {
      _message(appState, (l10n) => l10n.backupExportError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importBackup() async {
    final appState = widget.appState;
    if (_busy || appState.inventoryEditingBlocked) return;
    setState(() => _busy = true);
    try {
      // Capture before the picker. AppState rejects stale sessions and
      // changed inventories even when an old confirmation remains open.
      final InventoryBackupImportTicket ticket;
      try {
        ticket = appState.beginInventoryBackupImport();
      } catch (_) {
        _message(appState, (l10n) => l10n.backupUnavailable);
        return;
      }
      final existingFilaments = appState.filaments.length;
      final existingJobs = appState.jobs.length;

      final bytes = await widget.fileService.pickBackup();
      if (!_isCurrent(appState) || bytes == null) return;

      // UI preview only. AppState independently checks the bytes again.
      final backup = InventoryBackupCodec.decode(bytes);
      if (appState.inventoryEditingBlocked) {
        _message(appState, (l10n) => l10n.backupUnavailable);
        return;
      }

      // Explicit mounted check also protects the BuildContext across await.
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          final l10n = AppLocalizations.of(dialogContext)!;
          return AlertDialog(
            scrollable: true,
            title: Text(l10n.backupReplaceTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.backupReplaceWarning),
                const SizedBox(height: 16),
                Text(l10n.backupCurrentCounts(existingFilaments, existingJobs)),
                const SizedBox(height: 8),
                Text(l10n.backupIncomingCounts(
                  backup.filaments.length,
                  backup.jobs.length,
                )),
                const SizedBox(height: 16),
                Text(l10n.backupExportBeforeReplace),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                key: const ValueKey('backup-confirm-replace'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.backupReplaceAction),
              ),
            ],
          );
        },
      );
      if (!_isCurrent(appState) || confirmed != true) return;

      try {
        await appState.restoreInventoryBackup(bytes: bytes, ticket: ticket);
      } on InventoryBackupCloudSizeException {
        _message(appState, (l10n) => l10n.backupCloudSizeError);
        return;
      } catch (_) {
        // A cloud write might have completed despite a lost response.
        // Never announce either confirmed success or a blanket rollback.
        _message(appState, (l10n) => l10n.backupRestoreNotConfirmed);
        return;
      }
      _message(appState, (l10n) => l10n.backupLoaded);
    } on InventoryBackupFileSizeException {
      _message(appState, (l10n) => l10n.backupFileSizeError);
    } on FormatException {
      _message(appState, (l10n) => l10n.backupInvalidFile);
    } catch (_) {
      _message(appState, (l10n) => l10n.backupLoadError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final blocked = widget.appState.inventoryEditingBlocked;
        final disabled = _busy || blocked;
        return ExpandableSettingsCard(
          title: l10n.backup,
          icon: Icons.backup_outlined,
          initiallyExpanded: widget.initiallyExpanded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                key: const ValueKey('backup-export'),
                icon: const Icon(Icons.download),
                label: Text(l10n.backupExport),
                onPressed: disabled ? null : _exportBackup,
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                key: const ValueKey('backup-import'),
                icon: const Icon(Icons.upload),
                label: Text(l10n.backupImport),
                onPressed: disabled ? null : _importBackup,
              ),
              if (_busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Text(l10n.backupWorking),
              ] else if (blocked) ...[
                const SizedBox(height: 12),
                Text(l10n.backupUnavailable),
              ],
              const SizedBox(height: 12),
              Text(
                l10n.backupDescription,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}
