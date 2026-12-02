import 'dart:js_interop';

@JS('navigator.locks')
external _LockManager? get _locks;

extension type _LockManager(JSObject _) implements JSObject {
  external JSPromise<JSAny?> request(JSString name, JSFunction callback);
}

Future<T> withJournalLock<T>(Future<T> Function() action) async {
  final locks = _locks;
  if (locks == null) {
    throw UnsupportedError('Account deletion requires browser Web Locks');
  }
  late T result;
  Object? failure;
  StackTrace? failureStack;
  Future<JSAny?> run() async {
    try {
      result = await action();
    } catch (error, stack) {
      failure = error;
      failureStack = stack;
    }
    return null;
  }
  await locks.request('filalog-account-deletion-journal-v1'.toJS,
      ((JSAny? lock) => run().toJS).toJS).toDart;
  if (failure != null) Error.throwWithStackTrace(failure!, failureStack!);
  return result;
}
