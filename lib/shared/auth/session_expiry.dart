import 'dart:async';

/// Cross-feature signal: the access token was rejected (401002/401003/401004).
///
/// Repositories do not log out by themselves; `AuthGate` owns the session and
/// reacts to this stream once, regardless of which feature hit the 401.
class SessionExpiryNotifier {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void notify() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  Future<void> dispose() => _controller.close();
}
