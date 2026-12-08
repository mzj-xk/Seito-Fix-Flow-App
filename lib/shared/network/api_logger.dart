/// Structured logging for the network layer.
///
/// Rules (see `logging.md` §7): log **who/what/result**, never secrets or PII.
/// Callers must not pass tokens, passwords, customer names or addresses.
enum ApiLogLevel { debug, info, warn, error }

abstract interface class ApiLogger {
  void log(ApiLogLevel level, String event, {Map<String, Object?> fields});
}

/// Prints one line per event: `[api] WARN response.failed method=GET ...`.
///
/// Debug lines are suppressed in release builds by [minLevel].
class ConsoleApiLogger implements ApiLogger {
  const ConsoleApiLogger({this.minLevel = ApiLogLevel.debug, this.sink});

  final ApiLogLevel minLevel;
  final void Function(String line)? sink;

  @override
  void log(
    ApiLogLevel level,
    String event, {
    Map<String, Object?> fields = const {},
  }) {
    if (level.index < minLevel.index) {
      return;
    }

    final buffer = StringBuffer('[api] ${level.name.toUpperCase()} $event');
    for (final entry in fields.entries) {
      buffer.write(' ${entry.key}=${_format(entry.value)}');
    }
    (sink ?? _defaultSink)(buffer.toString());
  }

  static void _defaultSink(String line) {
    // ignore: avoid_print
    print(line);
  }

  static String _format(Object? value) {
    if (value == null) {
      return '-';
    }
    final text = value.toString();
    return text.contains(' ') ? '"$text"' : text;
  }
}

/// Silent logger for tests and previews.
class NoopApiLogger implements ApiLogger {
  const NoopApiLogger();

  @override
  void log(
    ApiLogLevel level,
    String event, {
    Map<String, Object?> fields = const {},
  }) {}
}
