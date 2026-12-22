/// Evaluates server-owned subscription metadata at the time of access.
abstract final class PremiumEntitlement {
  static bool isActive(Map<String, dynamic> data, DateTime now) {
    bool future(dynamic value) =>
        value is String && (DateTime.tryParse(value)?.isAfter(now) ?? false);

    final google = const {
      'SUBSCRIPTION_STATE_ACTIVE',
      'SUBSCRIPTION_STATE_IN_GRACE_PERIOD',
      'SUBSCRIPTION_STATE_CANCELED',
    }.contains(data['googlePlaySubscriptionState']) &&
        future(data['googlePlayExpiryTime']);
    final paddle = data['paddleEnvironment'] == 'live' &&
        data['paddleSubscriptionStatus'] == 'active' &&
        future(data['paddleCurrentPeriodEnd']);
    final provider = data['premiumProvider'];
    final legacy = data['premiumActive'] == true &&
        (provider == 'paypal' ||
            (provider == null &&
                data['paddleEnvironment'] == null &&
                data['paddleSubscriptionId'] == null &&
                data['googlePlaySubscriptionState'] == null &&
                data['googlePlayExpiryTime'] == null));
    return google || paddle || legacy;
  }
}
