import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/services/timed_access_watch.dart';
import 'package:filament_manager_v2/services/premium_entitlement.dart';

void main() {
  test('expiry emits without another server snapshot', () {
    fakeAsync((async) {
      final source = StreamController<Map<String, dynamic>>();
      var now = DateTime.utc(2026, 12, 11);
      final values = <bool>[];

      final sub = watchTimedValue(
        source: source.stream,
        evaluate: (data) => PremiumEntitlement.isActive(data, now),
        equals: (a, b) => a == b,
      ).listen(values.add);

      try {
        source.add({
          'paddleEnvironment': 'live',
          'paddleSubscriptionStatus': 'active',
          'paddleCurrentPeriodEnd': '2026-12-12T00:00:00Z',
          'paddleScheduledAction': 'cancel',
        });

        async.flushMicrotasks();

        expect(values, [true]);

        now = DateTime.utc(2026, 12, 12);

        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();

        expect(values, [true, false]);

        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();

        expect(values, [true, false]);
      } finally {
        unawaited(sub.cancel());
        async.flushMicrotasks();

        unawaited(source.close());
        async.flushMicrotasks();
      }

      expect(async.periodicTimerCount, 0);
    });
  });

  test('new snapshot replaces old expiry and cancellation stops timer', () {
    fakeAsync((async) {
      final source = StreamController<int>();
      var now = 0;
      var evaluations = 0;
      final values = <bool>[];

      final sub = watchTimedValue(
        source: source.stream,
        evaluate: (end) {
          evaluations++;
          return end > now;
        },
        equals: (a, b) => a == b,
      ).listen(values.add);

      try {
        source.add(1);
        async.flushMicrotasks();

        expect(values, [true]);

        source.add(3);
        async.flushMicrotasks();

        now = 1;

        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();

        expect(values, [true]);

        now = 3;

        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();

        expect(values, [true, false]);
      } finally {
        unawaited(sub.cancel());
        async.flushMicrotasks();

        unawaited(source.close());
        async.flushMicrotasks();
      }

      final count = evaluations;

      async.elapse(const Duration(minutes: 1));
      async.flushMicrotasks();

      expect(evaluations, count);
      expect(async.periodicTimerCount, 0);
    });
  });
}
