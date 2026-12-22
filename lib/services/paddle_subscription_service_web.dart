import 'dart:async';
import 'dart:js_interop';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/app_environment.dart';
import 'paddle_checkout_state.dart';

@JS('Paddle.Environment.set')
external void _setPaddleEnvironment(String environment);

@JS('Paddle.Initialize')
external void _initializePaddle(JSObject options);

@JS('Paddle.Checkout.open')
external void _openPaddleCheckout(JSObject options);

@JS('Paddle.Checkout.close')
external void _closePaddleCheckout();

class PaddleSubscriptionException implements Exception {
  final String message;

  const PaddleSubscriptionException(this.message);

  @override
  String toString() => message;
}

class PaddleSubscriptionService {
  PaddleSubscriptionService._();

  static const String _clientToken = String.fromEnvironment(
    'PADDLE_CLIENT_TOKEN',
  );

  static const String _environment = String.fromEnvironment(
    'PADDLE_ENVIRONMENT',
    defaultValue: 'sandbox',
  );

  static const String _sandboxYearlyPriceId = 'pri_01m1d11wsxe99cv3522p6eszj3';

  static const String _liveYearlyPriceId = 'pri_01m25gb3x18a0n7h758facnr3f';

  static final StreamController<void> _checkoutCompletedController =
      StreamController<void>.broadcast(sync: true);

  static bool _initialized = false;
  static final _checkout = PaddleCheckoutState();
  static StreamSubscription<User?>? _authSubscription;

  static String? get _currentUid {
    final user = FirebaseAuth.instance.currentUser;
    return user == null || user.isAnonymous ? null : user.uid;
  }

  static bool get _sameSession => _checkout.matches(_currentUid);

  static void _closeOverlay() {
    try {
      _closePaddleCheckout();
    } catch (_) {
      // Local state is independent of the SDK overlay.
    }
  }

  static void _observeAuth() {
    _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen(
      (user) {
        final wasOpen = _checkout.hasReference;
        if (_checkout.observe(user == null || user.isAnonymous ? null : user.uid)
            && wasOpen) {
          _closeOverlay();
        }
      },
      onError: (Object _) {
        final wasOpen = _checkout.hasReference;
        _checkout.invalidate();
        if (wasOpen) _closeOverlay();
      },
    );
  }

  static Stream<void> get checkoutCompleted =>
      _checkoutCompletedController.stream;

  static String get _normalizedEnvironment {
    final value = _environment.trim().toLowerCase();

    if (value == 'live' || value == 'production') {
      return 'live';
    }

    return 'sandbox';
  }

  static String get _yearlyPriceId {
    return _normalizedEnvironment == 'live'
        ? _liveYearlyPriceId
        : _sandboxYearlyPriceId;
  }

  static void _handlePaddleEvent(JSAny? event) {
    final outcome = _checkout.handle(_currentUid, event?.dartify());
    if (outcome == PaddleCheckoutOutcome.completed) {
      _closeOverlay();
      _checkoutCompletedController.add(null);
    } else if (outcome == PaddleCheckoutOutcome.failed) {
      _closeOverlay();
    }
  }

  static Future<void> startYearlySubscription() async {
    if (!AppEnvironment.allowsExternalPayments) {
      throw const PaddleSubscriptionException(
        'Zahlungen sind in dieser Testumgebung deaktiviert.',
      );
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.isAnonymous) {
      throw const PaddleSubscriptionException(
        'Du bist nicht angemeldet. Melde dich zuerst mit deinem '
        'FilaLog-Konto an und versuche es anschließend erneut.',
      );
    }

    if (_clientToken.isEmpty) {
      throw const PaddleSubscriptionException(
        'Der Paddle Client-side Token fehlt im Web-Build.',
      );
    }

    if (!_checkout.begin(user.uid)) {
      throw const PaddleSubscriptionException(
        'Ein Checkout läuft bereits.',
      );
    }
    try {
      _observeAuth();
      final functions = FirebaseFunctions.instanceFor(region: 'europe-west1');

      final callable = functions.httpsCallable('createPaddleCheckoutReference');

      final result = await callable.call();

      if (!_sameSession) {
        throw const PaddleSubscriptionException(
          'Die Anmeldung hat sich geändert. Bitte starte den Checkout erneut.',
        );
      }
      final data = Map<String, dynamic>.from(result.data as Map);

      final checkoutReference = data['checkoutReference'] as String?;

      if (checkoutReference == null || checkoutReference.isEmpty) {
        throw const PaddleSubscriptionException(
          'Die sichere Paddle-Checkout-Referenz konnte '
          'nicht erstellt werden.',
        );
      }

      if (!_initialized) {
        if (_normalizedEnvironment == 'live') {
          _setPaddleEnvironment('production');
        } else {
          _setPaddleEnvironment('sandbox');
        }

        _initializePaddle(
          <String, Object?>{
                'token': _clientToken,
                'eventCallback': _handlePaddleEvent.toJS,
              }.jsify()
              as JSObject,
        );

        _initialized = true;
      }

      final checkoutOptions =
          <String, Object?>{
                'items': [
                  {'priceId': _yearlyPriceId, 'quantity': 1},
                ],
                'customer': {if (user.email != null) 'email': user.email},
                'customData': {'checkoutReference': checkoutReference},
                'settings': {'displayMode': 'overlay', 'variant': 'one-page'},
              }.jsify()
              as JSObject;

      if (!_sameSession) {
        throw const PaddleSubscriptionException(
          'Die Anmeldung hat sich geändert.',
        );
      }
      _checkout.setReference(checkoutReference);
      _openPaddleCheckout(checkoutOptions);
    } on FirebaseFunctionsException {
      _checkout.clear();
      throw const PaddleSubscriptionException(
        'Die sichere Paddle-Checkout-Referenz konnte nicht erstellt werden.',
      );
    } on PaddleSubscriptionException {
      _checkout.clear();
      rethrow;
    } catch (_) {
      _checkout.clear();
      throw const PaddleSubscriptionException(
        'Der Paddle-Checkout konnte nicht geöffnet werden.',
      );
    } finally {
      _checkout.finishStart();
    }
  }
}
