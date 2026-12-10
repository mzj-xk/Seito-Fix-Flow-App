import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/restore_session.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

import '../../../support/in_memory_session_store.dart';

const _user = User(id: 'E001', name: 'Mike Mai', role: UserRole.engineer);

class _StubAuthRepository implements AuthRepository {
  _StubAuthRepository({this.result, this.error});

  final User? result;
  final Object? error;
  int meCalls = 0;

  @override
  Future<User> login({
    required String account,
    required String password,
    bool takeover = false,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> heartbeat() async {}

  @override
  Future<void> logout() async {}

  @override
  Future<User> me() async {
    meCalls += 1;
    final failure = error;
    if (failure != null) throw failure;
    return result!;
  }
}

void main() {
  test('returns null and never calls the API when there is no token', () async {
    final repository = _StubAuthRepository(result: _user);
    final session = InMemorySessionStore();

    final user = await RestoreSession(repository, session)();

    expect(user, isNull);
    expect(repository.meCalls, 0);
  });

  test('returns the user for a valid token', () async {
    final repository = _StubAuthRepository(result: _user);
    final session = InMemorySessionStore(token: 'token-abc');

    final user = await RestoreSession(repository, session)();

    expect(user, _user);
    expect(repository.meCalls, 1);
    expect(session.token, 'token-abc');
  });

  test('clears the session when the token is rejected (401)', () async {
    final repository = _StubAuthRepository(
      error: const AuthException(Failure(FailureCode.unauthenticated)),
    );
    final session = InMemorySessionStore(token: 'expired', user: _user);

    final user = await RestoreSession(repository, session)();

    expect(user, isNull);
    expect(session.token, isNull);
    expect(session.user, isNull);
  });

  test('keeps the token on a network failure so the user is not logged out', () async {
    final repository = _StubAuthRepository(
      error: const AuthException(Failure(FailureCode.network)),
    );
    final session = InMemorySessionStore(token: 'token-abc', user: _user);

    final user = await RestoreSession(repository, session)();

    expect(user, isNull);
    expect(session.token, 'token-abc');
    expect(session.user, _user);
  });

  test('keeps the token when the profile is temporarily unavailable (5xx)', () async {
    final repository = _StubAuthRepository(
      error: const AuthException(Failure(FailureCode.server)),
    );
    final session = InMemorySessionStore(token: 'token-abc');

    expect(await RestoreSession(repository, session)(), isNull);
    expect(session.token, 'token-abc');
  });
}
