import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/logout.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/restore_session.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required Login login,
    required Logout logout,
    RestoreSession? restoreSession,
  })  : _login = login,
        _logout = logout,
        _restore = restoreSession,
        super(const AuthInitial()) {
    on<AuthLoginSubmitted>(_onLoginSubmitted, transformer: droppable());
    on<AuthLogoutRequested>(_onLogoutRequested, transformer: sequential());
    on<AuthSessionRestoreRequested>(
      _onRestoreRequested,
      transformer: droppable(),
    );
  }

  final Login _login;
  final Logout _logout;
  final RestoreSession? _restore;

  Future<void> _onRestoreRequested(
    AuthSessionRestoreRequested event,
    Emitter<AuthState> emit,
  ) async {
    final restore = _restore;
    if (restore == null) {
      emit(const AuthInitial());
      return;
    }

    emit(const AuthRestoring());
    final user = await restore();
    if (emit.isDone) return;

    emit(user == null ? const AuthInitial() : AuthAuthenticated(user));
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthSubmitting());
    try {
      final user = await _login(
        account: event.account,
        password: event.password,
        takeover: event.takeover,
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
