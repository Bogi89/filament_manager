import 'dart:async';

/// Re-evaluates the latest snapshot locally, without polling the server.
Stream<T> watchTimedValue<S, T>({
  required Stream<S> source,
  required T Function(S) evaluate,
  required bool Function(T, T) equals,
  Duration interval = const Duration(seconds: 30),
}) {
  late final StreamController<T> controller;
  StreamSubscription<S>? subscription;
  Timer? timer;
  S? latest;
  T? previous;
  var hasLatest = false;
  var hasPrevious = false;

  void emit() {
    if (!hasLatest || controller.isClosed) return;
    try {
      final value = evaluate(latest as S);
      if (!hasPrevious || !equals(previous as T, value)) {
        previous = value;
        hasPrevious = true;
        controller.add(value);
      }
    } catch (error, stack) {
      controller.addError(error, stack);
    }
  }

  controller = StreamController<T>(
    onListen: () {
      subscription = source.listen(
        (value) {
          latest = value;
          hasLatest = true;
          emit();
        },
        onError: (Object error, StackTrace stack) {
          controller.addError(error, stack);
        },
        onDone: () {
          timer?.cancel();
          unawaited(controller.close());
        },
      );
      timer = Timer.periodic(interval, (_) => emit());
    },
    onCancel: () async {
      timer?.cancel();
      await subscription?.cancel();
    },
  );
  return controller.stream;
}
