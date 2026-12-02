import 'journal_lock_native.dart'
    if (dart.library.js_interop) 'journal_lock_web.dart' as platform;

Future<T> withJournalLock<T>(Future<T> Function() action) =>
    platform.withJournalLock(action);
