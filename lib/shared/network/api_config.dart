/// API connection settings.
///
/// Override at build time:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api`
class ApiConfig {
  const ApiConfig({
    required this.baseUrl,
    this.wsUrl = 'http://localhost:3000/ws',
    this.connectTimeout = const Duration(seconds: 10),
    this.sendTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
  });

  factory ApiConfig.fromEnvironment() => const ApiConfig(
        baseUrl: String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'http://localhost:3000/api',
        ),
        wsUrl: String.fromEnvironment(
          'WS_URL',
          defaultValue: 'http://localhost:3000/ws',
        ),
      );

  final String baseUrl;

  /// Socket.IO namespace URL (`/ws`).
  final String wsUrl;
  final Duration connectTimeout;
  final Duration sendTimeout;
  final Duration receiveTimeout;
}
