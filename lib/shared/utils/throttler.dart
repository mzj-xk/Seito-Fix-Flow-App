/// Leading-edge throttle: runs immediately, then at most once per [interval].
///
/// Use on refresh / retry buttons so double taps cannot flood the backend.
class Throttler {
  Throttler({
    required this.interval,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration interval;
  final DateTime Function() _clock;

  DateTime? _lastRun;

  bool get canRun {
    final last = _lastRun;
    return last == null || _clock().difference(last) >= interval;
  }

  /// Runs [action] and returns true when it fired, false when throttled.
  bool run(void Function() action) {
    if (!canRun) {
      return false;
    }
    _lastRun = _clock();
    action();
    return true;
  }

  void reset() => _lastRun = null;
}
