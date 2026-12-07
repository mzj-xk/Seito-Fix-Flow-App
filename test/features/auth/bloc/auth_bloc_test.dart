import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

void main() {
  late Login login;

  setUp(() {
    login = Login(const FakeAuthRepository(delay: Duration.zero));
  });

  blocTest<AuthBloc, AuthState>(
    'should emit submitting then authenticated when credentials are valid',
    build: () => AuthBloc(login: login),
    act: (bloc) => bloc.add(
      const AuthLoginSubmitted(account: 'mm', password: '123456'),
    ),
    expect: () => [
      isA<AuthSubmitting>(),
      isA<AuthAuthenticated>()
          .having((state) => state.user.id, 'user.id', 'E001'),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'should emit failure when the account is empty',
    build: () => AuthBloc(login: login),
    act: (bloc) => bloc.add(
      const AuthLoginSubmitted(account: '  ', password: '123456'),
    ),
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
    build: () => AuthBloc(login: login),
    act: (bloc) => bloc.add(
      const AuthLoginSubmitted(account: 'mm', password: '123'),
    ),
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
    build: () => AuthBloc(login: login),
    act: (bloc) => bloc.add(
      const AuthLoginSubmitted(account: 'mm', password: '000000'),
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
    build: () => AuthBloc(login: login),
    act: (bloc) => bloc
      ..add(const AuthLoginSubmitted(account: 'mm', password: '123456'))
      ..add(const AuthLoginSubmitted(account: 'mm', password: '123456')),
    expect: () => [
      isA<AuthSubmitting>(),
      isA<AuthAuthenticated>(),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'should emit initial when logout is requested',
    build: () => AuthBloc(login: login),
    seed: () => const AuthAuthenticated(
      User(id: 'E001', name: 'Mike Mai', role: UserRole.engineer),
    ),
    act: (bloc) => bloc.add(const AuthLogoutRequested()),
    expect: () => [isA<AuthInitial>()],
  );
}
