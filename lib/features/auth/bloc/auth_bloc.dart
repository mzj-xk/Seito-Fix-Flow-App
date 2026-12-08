import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/logout.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required Login login, required Logout logout})
      : _login = login,
        _logout = logout,
        super(const AuthInitial()) {
    on<AuthLoginSubmitted>(_onLoginSubmitted, transformer: droppable());
    on<AuthLogoutRequested>(_onLogoutRequested, transformer: sequential());
  }

  final Login _login;
  final Logout _logout;

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthSubmitting());
    try {
      final user = await _login(
        account: event.account,
        password: event.password,
      );
      if (emit.isDone) return;
      emit(AuthAuthenticated(user));
    } on AuthException catch (error) {
      if (emit.isDone) return;
      emit(AuthFailure(error.failure));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Drop the token first so no later request can reuse it.
    await _logout();
    if (emit.isDone) return;
    emit(const AuthInitial());
  }
}
