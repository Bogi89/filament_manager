import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/services/paddle_checkout_state.dart';

Map<String, Object?> event(String name, String id, [String? reference]) => {
  'name': name,
  'data': {
    'id': id,
    if (reference != null) 'custom_data': {'checkoutReference': reference},
  },
};

PaddleCheckoutState opened() => PaddleCheckoutState()
  ..begin('a')
  ..setReference('ref-a')
  ..finishStart();

void main() {
  test('parallel starts are rejected before and after reference', () {
    final state = PaddleCheckoutState();
    expect(state.begin('a'), isTrue);
    expect(state.begin('a'), isFalse);
    state.setReference('ref-a');
    state.finishStart();
    expect(state.begin('a'), isFalse);
  });

  test('account switch during reference creation invalidates attempt', () {
    final state = PaddleCheckoutState()..begin('a');
    expect(state.observe('b'), isTrue);
    expect(state.matches('a'), isFalse);
    expect(state.begin('b'), isFalse);
    state.finishStart();
    expect(state.begin('b'), isTrue);
  });

  test('return to original account cannot revive checkout', () {
    final state = opened();
    state.observe('b');
    state.observe('a');
    expect(state.handle('a', event('checkout.completed', 'id', 'ref-a')),
        PaddleCheckoutOutcome.ignored);
  });

  test('wrong reference cannot bind checkout', () {
    final state = opened();
    expect(state.handle('a', event('checkout.completed', 'id', 'wrong')),
        PaddleCheckoutOutcome.ignored);
    expect(state.busy, isTrue);
  });

  test('late event for old checkout cannot complete new checkout', () {
    final state = opened();
    state.handle('a', event('checkout.closed', 'old', 'ref-a'));
    state.begin('a');
    state.setReference('ref-b');
    state.finishStart();
    state.handle('a', event('checkout.loaded', 'new', 'ref-b'));
    expect(state.handle('a', event('checkout.completed', 'old', 'ref-a')),
        PaddleCheckoutOutcome.ignored);
    expect(state.handle('a', event('checkout.completed', 'new')),
        PaddleCheckoutOutcome.completed);
  });

  test('closed checkout permits retry', () {
    final state = opened();
    expect(state.handle('a', event('checkout.closed', 'id', 'ref-a')),
        PaddleCheckoutOutcome.closed);
    expect(state.begin('a'), isTrue);
  });

  test('correlated checkout error permits retry', () {
    final state = opened();
    expect(state.handle('a', event('checkout.error', 'id', 'ref-a')),
        PaddleCheckoutOutcome.failed);
    expect(state.begin('a'), isTrue);
  });

  test('completion is emitted only once', () {
    final state = opened();
    final completed = event('checkout.completed', 'id', 'ref-a');
    expect(state.handle('a', completed), PaddleCheckoutOutcome.completed);
    expect(state.handle('a', completed), PaddleCheckoutOutcome.ignored);
  });
}
