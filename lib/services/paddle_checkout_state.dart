import 'google_play_session_guard.dart';

enum PaddleCheckoutOutcome { ignored, completed, closed, failed }

class PaddleCheckoutState {
  final GooglePlaySessionGuard _session = GooglePlaySessionGuard();
  String? _uid;
  int? _generation;
  String? _reference;
  String? _checkoutId;
  bool _starting = false;

  bool get busy => _starting || _reference != null;
  bool get hasReference => _reference != null;

  bool begin(String uid) {
    if (busy) return false;
    _session.observe(uid);
    _uid = uid;
    _generation = _session.generation;
    _starting = true;
    return true;
  }

  bool matches(String? uid) =>
      uid != null && uid == _uid && _generation != null &&
      _session.matches(uid, _generation!);

  bool observe(String? uid) {
    _session.observe(uid);
    if (_uid == null || matches(uid)) return false;
    invalidate();
    return true;
  }

  void invalidate() {
    _session.invalidate();
    clear();
  }

  void setReference(String reference) {
    _reference = reference;
  }

  void finishStart() {
    _starting = false;
  }

  void clear() {
    _reference = null;
    _checkoutId = null;
    _uid = null;
    _generation = null;
  }

  PaddleCheckoutOutcome handle(String? uid, Object? event) {
    if (!matches(uid) || _reference == null || event is! Map) {
      return PaddleCheckoutOutcome.ignored;
    }
    final data = event['data'];
    if (data is! Map) return PaddleCheckoutOutcome.ignored;
    final id = data['id'];
    final customData = data['custom_data'];
    final reference = customData is Map
        ? customData['checkoutReference']
        : null;
    if (reference != null && reference != _reference) {
      return PaddleCheckoutOutcome.ignored;
    }
    if (id is! String || id.isEmpty) return PaddleCheckoutOutcome.ignored;
    if (_checkoutId == null) {
      if (reference != _reference) return PaddleCheckoutOutcome.ignored;
      _checkoutId = id;
    }
    if (id != _checkoutId) return PaddleCheckoutOutcome.ignored;
    final outcome = switch (event['name']) {
      'checkout.completed' => PaddleCheckoutOutcome.completed,
      'checkout.closed' => PaddleCheckoutOutcome.closed,
      'checkout.error' => PaddleCheckoutOutcome.failed,
      _ => PaddleCheckoutOutcome.ignored,
    };
    if (outcome != PaddleCheckoutOutcome.ignored) clear();
    return outcome;
  }
}
