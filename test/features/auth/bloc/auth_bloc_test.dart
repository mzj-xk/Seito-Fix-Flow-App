import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import '../../../support/fake_auth_repository.dart';
import '../../../support/in_memory_session_store.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/heartbeat.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/logout.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/restore_session.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';

class _FailingHeartbeat implements Heartbeat {
  const _FailingHeartbeat(this.code);

  final FailureCode code;

  @override
  Future<void> call() async => throw AuthException(Failure(code));
}

void main() {
  late Login login;
  late InMemorySessionStore session;
  late Logout logout;

  setUp(() {
    login = Login(const FakeAuthRepository(delay: Duration.zero));
    session = InMemorySessionStore(token: 'token-abc');
    logout = Logout(session);
  });

  blocTest<AuthBloc, AuthState>(
    'should emit submitting then authenticated when credentials are valid',
    build: () => AuthBloc(login: login, logout: logout),
    act: (bloc) => bloc.add(
      const AuthLoginSubmitted(account: '0088001', password: '123456'),
    ),
    expect: () => [
      isA<AuthSubmitting>(),
      isA<AuthAuthenticated>().having(
        (state) => state.user.id,
        'user.id',
        'E001',
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'should emit failure when the account is empty',
    build: () => AuthBloc(login: login, logout: logout),
    act: (bloc) =>
        bloc.add(const AuthLoginSubmitted(account: '  ', password: '123456')),
    expect: () => [
      isA<AuthSubmitting>(),
      isA<AuthFailure>().having(
        (state) => state.failure.code,
        'failure.code',
        FailureCode.accountRequired,
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'should emit failure when the password is too short',
    build: () => AuthBloc(login: login, logout: logout),
    act: (bloc) =>
        bloc.add(const AuthLoginSubmitted(account: '0088001', password: '123')),
    expect: () => [
      isA<AuthSubmitting>(),
      isA<AuthFailure>().having(
        (state) => state.failure.code,
        'failure.code',
        FailureCode.passwordTooShort,
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'should emit failure when the credentials are invalid',
    build: () => AuthBloc(login: login, logout: logout),
    act: (bloc) => bloc.add(
      const AuthLoginSubmitted(account: '0088001', password: '000000'),
    ),
    expect: () => [
      isA<AuthSubmitting>(),
      isA<AuthFailure>().having(
        (state) => state.failure.code,
        'failure.code',
        FailureCode.invalidCredentials,
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'should drop duplicate login events while one is running',
    build: () => AuthBloc(login: login, logout: logout),
    act: (bloc) => bloc
      ..add(const AuthLoginSubmitted(account: '0088001', password: '123456'))
      ..add(const AuthLoginSubmitted(account: '0088001', password: '123456')),
    expect: () => [isA<AuthSubmitting>(), isA<AuthAuthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'should emit initial when logout is requested',
    build: () => AuthBloc(login: login, logout: logout),
    seed: () => const AuthAuthenticated(
      User(id: 'E001', name: 'Mike Mai', role: UserRole.engineer),
    ),
    act: (bloc) => bloc.add(const AuthLogoutRequested()),
    expect: () => [isA<AuthInitial>()],
  );

  blocTest<AuthBloc, AuthState>(
    'logout clears the persisted token',
    build: () => AuthBloc(login: login, logout: logout),
    seed: () => const AuthAuthenticated(
      User(id: 'E001', name: 'Mike Mai', role: UserRole.engineer),
    ),
    act: (bloc) => bloc.add(const AuthLogoutRequested()),
    expect: () => [isA<AuthInitial>()],
    verify: (_) {
      expect(session.token, isNull);
      expect(session.user, isNull);
    },
  );

  blocTest<AuthBloc, AuthState>(
    'restores a saved session and emits authenticated',
    build: () => AuthBloc(
      login: login,
      logout: logout,
      restoreSession: RestoreSession(
        const FakeAuthRepository(delay: Duration.zero),
        InMemorySessionStore(token: 'token-abc'),
      ),
    ),
    act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
    wait: const Duration(milliseconds: 50),
    expect: () => [isA<AuthRestoring>(), isA<AuthAuthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'stays on the login page when there is no saved token',
    build: () => AuthBloc(
      login: login,
      logout: logout,
      restoreSession: RestoreSession(
        const FakeAuthRepository(delay: Duration.zero),
        InMemorySessionStore(),
      ),
    ),
    act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
    wait: const Duration(milliseconds: 50),
    expect: () => [isA<AuthRestoring>(), isA<AuthInitial>()],
  );

  blocTest<AuthBloc, AuthState>(
    'clears an expired session and returns to login',
    build: () {
      session = InMemorySessionStore(token: 'expired');
      return AuthBloc(
        login: login,
        logout: logout,
        restoreSession: RestoreSession(
          const FailingMeAuthRepository(FailureCode.unauthenticated),
          session,
        ),
      );
    },
    act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
    wait: const Duration(milliseconds: 50),
    expect: () => [isA<AuthRestoring>(), isA<AuthInitial>()],
    verify: (_) => expect(session.token, isNull),
  );
  blocTest<AuthBloc, AuthState>(
    'heartbeat 401005 clears the session and emits expired',
    build: () => AuthBloc(
      login: login,
      logout: logout,
      heartbeat: const _FailingHeartbeat(FailureCode.sessionReplaced),
    ),
    seed: () => const AuthAuthenticated(
      User(id: 'E001', name: 'Mike Mai', role: UserRole.engineer),
    ),
    act: (bloc) => bloc.add(const AuthHeartbeatTicked()),
    wait: const Duration(milliseconds: 20),
    expect: () => [isA<AuthSessionExpired>()],
    verify: (_) => expect(session.token, isNull),
  );

  blocTest<AuthBloc, AuthState>(
    'session invalidated clears the session and emits expired',
    build: () => AuthBloc(login: login, logout: logout),
    seed: () => const AuthAuthenticated(
      User(id: 'E001', name: 'Mike Mai', role: UserRole.engineer),
    ),
    act: (bloc) => bloc.add(const AuthSessionInvalidated()),
    wait: const Duration(milliseconds: 20),
    expect: () => [isA<AuthSessionExpired>()],
    verify: (_) => expect(session.token, isNull),
  );
}
