import 'dart:async';

/// Collapses a burst of calls into one trailing call.
///
/// Use for inputs that fire on every keystroke; always [cancel] on dispose.
class Debouncer {
  Debouncer({required this.duration});

  final Duration duration;

  Timer? _timer;
  void Function()? _pending;

  bool get isPending => _timer?.isActive ?? false;

  /// Schedules [action]; a newer call replaces the pending one.
  void run(void Function() action) {
    _pending = action;
    _timer?.cancel();
    _timer = Timer(duration, () {
      _timer = null;
      final next = _pending;
      _pending = null;
      next?.call();
    });
  }

  /// Runs the pending action immediately (e.g. user pressed Enter).
  void flush() {
    if (_pending == null) {
      return;
    }
    _timer?.cancel();
    _timer = null;
    final next = _pending;
    _pending = null;
    next?.call();
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _pending = null;
  }
}
