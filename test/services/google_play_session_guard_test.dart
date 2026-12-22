import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/services/google_play_session_guard.dart';

void main() {
  test('same account retains generation', () {
    final guard = GooglePlaySessionGuard()..observe('a');
    final generation = guard.generation;
    guard.observe('a');
    expect(guard.matches('a', generation), isTrue);
  });
  test('account switch invalidates outstanding work', () {
    final guard = GooglePlaySessionGuard()..observe('a');
    final generation = guard.generation;
    guard.observe('b');
    expect(guard.matches('a', generation), isFalse);
  });
  test('return to original account does not revive old work', () {
    final guard = GooglePlaySessionGuard()..observe('a');
    final generation = guard.generation;
    guard.observe(null);
    guard.observe('a');
    expect(guard.matches('a', generation), isFalse);
  });
  test('explicit invalidation retires outstanding work', () {
    final guard = GooglePlaySessionGuard()..observe('a');
    final generation = guard.generation;
    guard.invalidate();
    expect(guard.matches('a', generation), isFalse);
  });
}
