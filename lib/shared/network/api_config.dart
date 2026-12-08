import 'dart:io' show Platform;

/// API connection settings.
///
/// Defaults are platform aware:
/// - Android emulator → `10.0.2.2` (the host machine; `localhost` is the emulator)
/// - everything else → `localhost`
///
/// Override at build/run time:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api`
/// `flutter run --dart-define=WS_URL=http://192.168.1.10:3000/ws`
class ApiConfig {
  const ApiConfig({
    required this.baseUrl,
    this.wsUrl = 'http://localhost:3000/ws',
    this.connectTimeout = const Duration(seconds: 10),
    this.sendTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
  });

  factory ApiConfig.fromEnvironment() => ApiConfig.resolve(
        isAndroid: Platform.isAndroid,
        baseUrlOverride: const String.fromEnvironment('API_BASE_URL'),
        wsUrlOverride: const String.fromEnvironment('WS_URL'),
      );

  /// Pure resolver so the platform default can be unit tested.
  static ApiConfig resolve({
    required bool isAndroid,
    String baseUrlOverride = '',
    String wsUrlOverride = '',
  }) {
    final host = isAndroid ? '10.0.2.2' : 'localhost';
    return ApiConfig(
      baseUrl: baseUrlOverride.isEmpty
          ? 'http://$host:3000/api'
          : baseUrlOverride,
      wsUrl: wsUrlOverride.isEmpty ? 'http://$host:3000/ws' : wsUrlOverride,
    );
  }

  final String baseUrl;

  /// Socket.IO namespace URL (`/ws`).
  final String wsUrl;
  final Duration connectTimeout;
  final Duration sendTimeout;
  final Duration receiveTimeout;
}
