import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/services/premium_entitlement.dart';

void main() {
  final now = DateTime.utc(2026, 12, 10);
  final paddle = <String, dynamic>{
    'premiumActive': true,
    'premiumProvider': 'paddle',
    'paddleEnvironment': 'live',
    'paddleSubscriptionStatus': 'active',
    'paddleCurrentPeriodEnd': '2027-01-01T00:00:00Z',
  };

  test('live Paddle with future expiry is active', () {
    expect(PremiumEntitlement.isActive(paddle, now), isTrue);
  });
  test('expired Paddle is inactive despite stored flag', () {
    expect(PremiumEntitlement.isActive(paddle, DateTime.utc(2027, 1, 1)), isFalse);
  });
  test('sandbox Paddle is inactive', () {
    expect(PremiumEntitlement.isActive({...paddle, 'paddleEnvironment': 'sandbox'}, now), isFalse);
  });
  test('missing billing period is inactive', () {
    expect(PremiumEntitlement.isActive({...paddle, 'paddleCurrentPeriodEnd': null}, now), isFalse);
  });
  test('valid Google Play survives expired Paddle', () {
    expect(PremiumEntitlement.isActive({
      ...paddle,
      'paddleCurrentPeriodEnd': '2020-01-01T00:00:00Z',
      'googlePlaySubscriptionState': 'SUBSCRIPTION_STATE_CANCELED',
      'googlePlayExpiryTime': '2027-01-01T00:00:00Z',
    }, now), isTrue);
  });
  test('expired Google Play is inactive', () {
    expect(PremiumEntitlement.isActive({
      'premiumActive': true,
      'premiumProvider': 'google_play',
      'googlePlaySubscriptionState': 'SUBSCRIPTION_STATE_ACTIVE',
      'googlePlayExpiryTime': '2020-01-01T00:00:00Z',
    }, now), isFalse);
  });
  test('legacy PayPal flag remains supported', () {
    expect(PremiumEntitlement.isActive({
      'premiumActive': true, 'premiumProvider': 'paypal',
    }, now), isTrue);
  });
}
