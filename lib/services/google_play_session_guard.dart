/// Invalidates outstanding work even when a user signs out and back in.
class GooglePlaySessionGuard {
  String? _uid;
  int _generation = 0;

  void observe(String? uid) {
    if (_uid != uid) {
      _uid = uid;
      _generation++;
    }
  }

  int get generation => _generation;

  bool matches(String uid, int generation) =>
      _uid == uid && _generation == generation;

  void invalidate() => _generation++;
}
