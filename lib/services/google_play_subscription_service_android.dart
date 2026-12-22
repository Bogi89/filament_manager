import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/app_environment.dart';
import 'google_play_session_guard.dart';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

class GooglePlaySubscriptionException implements Exception {
  final String message;

  const GooglePlaySubscriptionException(this.message);

  @override
  String toString() => message;
}

class GooglePlaySubscriptionProduct {
  final String title;
  final String price;
  final String basePlanId;

  const GooglePlaySubscriptionProduct({
    required this.title,
    required this.price,
    required this.basePlanId,
  });
}

class GooglePlaySubscriptionService {
  GooglePlaySubscriptionService._();

  static const String premiumProductId = 'filalog_premium';
  static const String monthlyBasePlanId = 'monthly';
  static const String yearlyBasePlanId = 'yearly';

  static final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  static final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'europe-west1',
  );

  static final StreamController<void> _purchaseCompletedController =
      StreamController<void>.broadcast(sync: true);

  static final StreamController<GooglePlaySubscriptionException>
  _purchaseFailedController =
      StreamController<GooglePlaySubscriptionException>.broadcast(sync: true);

  static StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;

  static GooglePlayProductDetails? _monthlyProduct;
  static GooglePlayProductDetails? _yearlyProduct;

  static bool _initialized = false;
  static Future<void>? _initialization;
  static Future<void> _updates = Future<void>.value();
  static StreamSubscription<User?>? _authSubscription;
  static final _sessions = GooglePlaySessionGuard();
  static bool _operationRunning = false;
  static bool _purchasePending = false;
  static int? _purchaseGeneration;

  static String? _currentUid() {
    final user = FirebaseAuth.instance.currentUser;
    return user == null || user.isAnonymous ? null : user.uid;
  }

  static void _observe(String? uid) => _sessions.observe(uid);

  static void _watchAuth() {
    _observe(_currentUid());
    _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen(
      (user) => _observe(user == null || user.isAnonymous ? null : user.uid),
      onError: (Object _) => _sessions.invalidate(),
    );
  }

  static bool _sameSession(String uid, int generation) {
    _observe(_currentUid());
    return _sessions.matches(uid, generation);
  }

  static void _requireSession(String uid, int generation) {
    if (!_sameSession(uid, generation)) {
      throw const GooglePlaySubscriptionException(
        'Die Anmeldung hat sich geändert. Bitte versuche es erneut.',
      );
    }
  }

  static Stream<void> get purchaseCompleted =>
      _purchaseCompletedController.stream;

  static Stream<GooglePlaySubscriptionException> get purchaseFailed =>
      _purchaseFailedController.stream;

  static Future<void> initialize() async {
    if (!Platform.isAndroid || !AppEnvironment.allowsExternalPayments) {
      throw const GooglePlaySubscriptionException(
        'Google Play Billing ist hier nicht verfügbar.',
      );
    }
    if (_initialized) return;
    final existing = _initialization;
    if (existing != null) return existing;
    final task = _initializeOnce();
    _initialization = task;
    try {
      await task;
    } finally {
      _initialization = null;
    }
  }

  static Future<void> _initializeOnce() async {
    _watchAuth();
    try {
      if (!await _inAppPurchase.isAvailable()) {
        throw const GooglePlaySubscriptionException(
          'Google Play Billing ist auf diesem Gerät nicht verfügbar.',
        );
      }
      _purchaseSubscription ??= _inAppPurchase.purchaseStream.listen(
        _enqueueUpdates,
        onError: (Object _) {
          final generation = _purchaseGeneration;
          _purchasePending = false;
          _purchaseGeneration = null;
          if (generation == _sessions.generation && _currentUid() != null) {
            _purchaseFailedController.add(const GooglePlaySubscriptionException(
              'Google Play konnte den Kaufstatus nicht abrufen.',
            ));
          }
        },
      );
      await _loadProducts();
      _initialized = true;
    } on GooglePlaySubscriptionException {
      rethrow;
    } catch (_) {
      throw const GooglePlaySubscriptionException(
        'Google Play Billing konnte nicht initialisiert werden.',
      );
    }
  }

  static Future<void> _loadProducts() async {
    final response = await _inAppPurchase.queryProductDetails(const <String>{
      premiumProductId,
    });

    if (response.error != null) {
      throw const GooglePlaySubscriptionException('Google Play Produkte konnten nicht geladen werden.');
    }

    _monthlyProduct = null;
    _yearlyProduct = null;

    for (final product in response.productDetails) {
      if (product is! GooglePlayProductDetails) {
        continue;
      }

      final basePlanId = _basePlanId(product);

      if (basePlanId == monthlyBasePlanId) {
        _monthlyProduct = product;
      } else if (basePlanId == yearlyBasePlanId) {
        _yearlyProduct = product;
      }
    }
  }

  static String? _basePlanId(GooglePlayProductDetails product) {
    final subscriptionIndex = product.subscriptionIndex;
    final offers = product.productDetails.subscriptionOfferDetails;

    if (subscriptionIndex == null ||
        offers == null ||
        subscriptionIndex < 0 ||
        subscriptionIndex >= offers.length) {
      return null;
    }

    return offers[subscriptionIndex].basePlanId;
  }

  static Future<GooglePlaySubscriptionProduct?> getMonthlyProduct() async {
    await initialize();

    final product = _monthlyProduct;

    if (product == null) {
      return null;
    }

    return GooglePlaySubscriptionProduct(
      title: product.title,
      price: product.price,
      basePlanId: monthlyBasePlanId,
    );
  }

  static Future<GooglePlaySubscriptionProduct?> getYearlyProduct() async {
    await initialize();

    final product = _yearlyProduct;

    if (product == null) {
      return null;
    }

    return GooglePlaySubscriptionProduct(
      title: product.title,
      price: product.price,
      basePlanId: yearlyBasePlanId,
    );
  }

  static Future<void> purchaseMonthly() => _purchase(monthlyBasePlanId);

  static Future<void> purchaseYearly() => _purchase(yearlyBasePlanId);

  static Future<void> _runOperation(
    Future<void> Function(String uid, int generation) action,
  ) async {
    if (!Platform.isAndroid || !AppEnvironment.allowsExternalPayments) {
      throw const GooglePlaySubscriptionException('Google Play Billing ist hier nicht verfügbar.');
    }
    _watchAuth();
    final uid = _currentUid();
    if (uid == null) {
      throw const GooglePlaySubscriptionException('Bitte melde dich zuerst an.');
    }
    if (_operationRunning || _purchasePending) {
      throw const GooglePlaySubscriptionException(
        'Ein Google-Play-Vorgang läuft bereits.',
      );
    }
    final generation = _sessions.generation;
    _operationRunning = true;
    try {
      await initialize();
      _requireSession(uid, generation);
      await action(uid, generation);
    } on GooglePlaySubscriptionException {
      rethrow;
    } catch (_) {
      throw const GooglePlaySubscriptionException(
        'Der Google-Play-Vorgang konnte nicht abgeschlossen werden.',
      );
    } finally {
      _operationRunning = false;
    }
  }

  static Future<void> _purchase(String plan) => _runOperation((uid, generation) async {
    final product = plan == monthlyBasePlanId ? _monthlyProduct : _yearlyProduct;
    if (product == null) {
      throw const GooglePlaySubscriptionException('Das gewählte Abo ist nicht verfügbar.');
    }
    final param = GooglePlayPurchaseParam(
      productDetails: product,
      offerToken: product.offerToken,
      applicationUserName: sha256.convert(utf8.encode(uid)).toString(),
    );
    _requireSession(uid, generation);
    _purchasePending = true;
    _purchaseGeneration = generation;
    try {
      if (!await _inAppPurchase.buyNonConsumable(purchaseParam: param)) {
        throw const GooglePlaySubscriptionException('Der Kauf konnte nicht gestartet werden.');
      }
    } catch (_) {
      _purchasePending = false;
      _purchaseGeneration = null;
      rethrow;
    }
  });

  static Future<void> restorePurchases() => _runOperation((uid, generation) async {
    _requireSession(uid, generation);
    await _inAppPurchase.restorePurchases();
    await _updates;
    _requireSession(uid, generation);
  });

  static void _enqueueUpdates(List<PurchaseDetails> purchases) {
    _observe(_currentUid());
    final uid = _currentUid();
    final generation = _sessions.generation;
    final operationGeneration = _purchaseGeneration;
    _updates = _updates.then((_) => _handlePurchaseUpdates(
      purchases, uid, generation, operationGeneration,
    ));
  }

  static Future<void> _handlePurchaseUpdates(
    List<PurchaseDetails> purchases, String? uid, int generation,
    int? operationGeneration,
  ) async {
    for (final purchase in purchases) {
      if (purchase.productID != premiumProductId) continue;
      if (purchase.status == PurchaseStatus.pending) continue;
      if (operationGeneration != null && _purchaseGeneration == operationGeneration) {
        _purchasePending = false;
        _purchaseGeneration = null;
      }
      if (uid == null || !_sameSession(uid, generation) ||
          (operationGeneration != null && operationGeneration != generation)) {
        continue;
      }
      try {
        switch (purchase.status) {
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            final token = purchase.verificationData.serverVerificationData;
            if (token.isEmpty || token.length > 4096) {
              throw const GooglePlaySubscriptionException('Ungültiger Google-Play-Kauftoken.');
            }
            _requireSession(uid, generation);
            final result = await _functions.httpsCallable('verifyGooglePlaySubscription').call(
              <String, dynamic>{'purchaseToken': token},
            );
            _requireSession(uid, generation);
            final data = result.data;
            if (data is! Map || data['verified'] != true || data['premiumActive'] != true) {
              throw const GooglePlaySubscriptionException('Das Google-Play-Abo konnte nicht bestätigt werden.');
            }
            if (purchase.pendingCompletePurchase) {
              await _inAppPurchase.completePurchase(purchase);
            }
            if (_sameSession(uid, generation)) _purchaseCompletedController.add(null);
            break;
          case PurchaseStatus.error:
            throw const GooglePlaySubscriptionException('Bei Google Play ist ein Fehler aufgetreten.');
          case PurchaseStatus.canceled:
            throw const GooglePlaySubscriptionException('Der Google-Play-Kauf wurde abgebrochen.');
          case PurchaseStatus.pending:
            break;
        }
      } catch (error) {
        if (_sameSession(uid, generation)) {
          _purchaseFailedController.add(error is GooglePlaySubscriptionException
              ? error : const GooglePlaySubscriptionException('Das Google-Play-Abo konnte nicht bestätigt werden.'));
        }
      }
    }
  }

  static Future<void> dispose() async {
    _sessions.invalidate();
    try {
      await _initialization;
    } catch (_) {
      // Failed initialization must not prevent listener cleanup.
    }
    await _purchaseSubscription?.cancel();
    await _authSubscription?.cancel();
    await _updates;
    _purchaseSubscription = null;
    _authSubscription = null;
    _initialized = false;
    _purchasePending = false;
    _purchaseGeneration = null;
    _monthlyProduct = null;
    _yearlyProduct = null;
  }
}
