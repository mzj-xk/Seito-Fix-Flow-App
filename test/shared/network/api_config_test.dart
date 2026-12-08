import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/network/api_config.dart';

void main() {
  group('ApiConfig.resolve', () {
    test('uses 10.0.2.2 on the Android emulator (localhost is the emulator)', () {
      final config = ApiConfig.resolve(isAndroid: true);

      expect(config.baseUrl, 'http://10.0.2.2:3000/api');
      expect(config.wsUrl, 'http://10.0.2.2:3000/ws');
    });

    test('uses localhost elsewhere', () {
      final config = ApiConfig.resolve(isAndroid: false);

      expect(config.baseUrl, 'http://localhost:3000/api');
      expect(config.wsUrl, 'http://localhost:3000/ws');
    });

    test('explicit overrides win over the platform default', () {
      final config = ApiConfig.resolve(
        isAndroid: true,
        baseUrlOverride: 'https://api.example.com/api',
        wsUrlOverride: 'https://api.example.com/ws',
      );

      expect(config.baseUrl, 'https://api.example.com/api');
      expect(config.wsUrl, 'https://api.example.com/ws');
    });
  });
}
