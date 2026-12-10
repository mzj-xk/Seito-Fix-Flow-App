import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/auth/data/repositories/http_auth_repository.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

import '../../../support/fake_api.dart';
import '../../../support/in_memory_session_store.dart';

Map<String, dynamic> _loginPayload() => {
      'accessToken': 'token-abc',
      'user': {
        'id': 'u-1',
        'displayName': 'Mike Mai',
        'role': 'engineer',
      },
    };

void main() {
  test('posts credentials, stores the session and returns the user', () async {
    final adapter = FakeAdapter((_) async => jsonResponse(envelope(data: _loginPayload()), 200));
    final session = InMemorySessionStore();
    final repository = HttpAuthRepository(
      api: fakeApiClient(adapter),
      sessionStore: session,
    );

    final user = await repository.login(account: '0088001', password: '123456');

    expect(user.id, 'u-1');
    expect(user.name, 'Mike Mai');
    expect(user.role, UserRole.engineer);
    expect(session.token, 'token-abc');
    expect(session.user?.name, 'Mike Mai');

    expect(adapter.lastRequest.path, '/auth/login');
    expect(adapter.lastRequest.data, {
      'employeeCode': '0088001',
      'password': '123456',
      'deviceId': 'test-device',
      'clientType': 'app',
      'takeover': false,
    });
  });

  test('maps 401001 to invalidCredentials', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(
        envelope(code: 401001, message: 'Incorrect employee code or password'),
        401,
      ),
    );
    final repository = HttpAuthRepository(
      api: fakeApiClient(adapter),
      sessionStore: InMemorySessionStore(),
    );

    await expectLater(
      repository.login(account: '0088001', password: 'wrong'),
      throwsA(
        isA<AuthException>()
            .having((e) => e.failure.code, 'code', FailureCode.invalidCredentials),
      ),
    );
  });

  test('maps a local network failure to FailureCode.network', () async {
    final adapter = FakeAdapter(
      (options) async => throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ),
    );
    final repository = HttpAuthRepository(
      api: fakeApiClient(adapter),
      sessionStore: InMemorySessionStore(),
    );

    await expectLater(
      repository.login(account: '0088001', password: '123456'),
      throwsA(
        isA<AuthException>().having((e) => e.failure.code, 'code', FailureCode.network),
      ),
    );
  });

  test('maps 5xx to FailureCode.server (not network)', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(envelope(code: 500001, message: 'boom'), 500),
    );
    final repository = HttpAuthRepository(
      api: fakeApiClient(adapter),
      sessionStore: InMemorySessionStore(),
    );

    await expectLater(
      repository.login(account: '0088001', password: '123456'),
      throwsA(
        isA<AuthException>().having((e) => e.failure.code, 'code', FailureCode.server),
      ),
    );
  });

  test('falls back to unknown for an unrecognised business code', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(envelope(code: 418001, message: 'Teapot'), 418),
    );
    final repository = HttpAuthRepository(
      api: fakeApiClient(adapter),
      sessionStore: InMemorySessionStore(),
    );

    await expectLater(
      repository.login(account: '0088001', password: '123456'),
      throwsA(
        isA<AuthException>().having((e) => e.failure.code, 'code', FailureCode.unknown),
      ),
    );
  });

  test('rejects a malformed login payload', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(envelope(data: {'accessToken': 42}), 200),
    );
    final repository = HttpAuthRepository(
      api: fakeApiClient(adapter),
      sessionStore: InMemorySessionStore(),
    );

    await expectLater(
      repository.login(account: '0088001', password: '123456'),
      throwsA(
        isA<AuthException>().having((e) => e.failure.code, 'code', FailureCode.unknown),
      ),
    );
  });
}
