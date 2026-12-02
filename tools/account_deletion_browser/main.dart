import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:filament_manager_v2/services/account_deletion_status_service.dart';
import 'package:filament_manager_v2/services/account_deletion_lock/journal_lock.dart';

// Separate storage namespace: never touch the production deletion journal.
class BrowserTestStore implements AccountDeletionStatusStore {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  String _key(String key) => 'browser_test_only_$key';
  @override
  Future<String?> getString(String key) => _prefs.getString(_key(key));
  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(_key(key), value);
  @override
  Future<void> remove(String key) => _prefs.remove(_key(key));
}

void main() => runApp(const MaterialApp(home: BrowserTestPage()));

class BrowserTestPage extends StatefulWidget {
  const BrowserTestPage({super.key});
  @override
  State<BrowserTestPage> createState() => _BrowserTestPageState();
}

class _BrowserTestPageState extends State<BrowserTestPage> {
  final _store = BrowserTestStore();
  late final _service = AccountDeletionStatusService(store: _store);
  final _lines = <String>[];
  bool _busy = false;

  void _log(String message) {
    if (mounted) {
      setState(() => _lines.insert(0, '${DateTime.now().toIso8601String()} $message'));
    }
  }

  Future<void> _run(String name, Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    _log('START $name');
    try {
      await action();
      _log('OK $name');
    } catch (error) {
      _log('ERROR $name: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<AccountDeletionStatus> _require() async {
    final status = await _service.read();
    if (status == null) throw StateError('No test journal');
    return status;
  }

  Widget _button(String label, Future<void> Function() action) =>
      ElevatedButton(onPressed: _busy ? null : () => _run(label, action), child: Text(label));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('FilaLog – isolated browser test')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('TEST ONLY – no Firebase, no real accounts'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _button('Prepare A', () async { await _service.prepare('test-a'); }),
          _button('Prepare B', () async { await _service.prepare('test-b'); }),
          _button('Read', () async {
            final s = await _service.read();
            _log(s == null ? 'EMPTY' : '${s.uid} ${s.phase.name} ${s.statusKey}');
          }),
          _button('Wrong key', () async {
            final s = await _require();
            await _service.markSubmitted(s.uid, 'wrong-key');
          }),
          _button('Submit', () async {
            final s = await _require();
            await _service.markSubmitted(s.uid, s.statusKey);
          }),
          _button('Hold lock 30s', () async {
            await withJournalLock(() async {
              _log('LOCK ACQUIRED');
              await Future<void>.delayed(const Duration(seconds: 30));
              _log('LOCK RELEASING');
            });
          }),
          _button('Reset test journal', () async {
            await withJournalLock(() => _store.remove(AccountDeletionStatusService.storageKey));
          }),
        ]),
        const Divider(),
        Expanded(child: ListView(children: _lines.map((line) => SelectableText(line)).toList())),
      ]),
    ),
  );
}
