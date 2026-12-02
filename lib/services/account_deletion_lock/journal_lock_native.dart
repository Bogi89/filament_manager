// Shared across service instances in the same Dart isolate.
Future<void>? _tail;

Future<T> withJournalLock<T>(Future<T> Function() action) {
  final previous = _tail;
  final result = previous == null
      ? Future<T>.sync(action)
      : previous.then((_) => action());
  late final Future<void> tail;
  void release() {
    if (identical(_tail, tail)) {
      _tail = null;
    }
  }

  tail = result.then<void>((_) => release(),
      onError: (Object error, StackTrace stack) => release());
  _tail = tail;
  return result;
}
