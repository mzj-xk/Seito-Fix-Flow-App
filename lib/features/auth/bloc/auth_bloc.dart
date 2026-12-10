import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/heartbeat.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/logout.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/restore_session.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required Login login,
    required Logout logout,
    Heartbeat? heartbeat,
    RestoreSession? restoreSession,
  }) : _login = login,
       _logout = logout,
       _heartbeat = heartbeat,
       _restore = restoreSession,
       super(const AuthInitial()) {
    on<AuthLoginSubmitted>(_onLoginSubmitted, transformer: droppable());
    on<AuthLogoutRequested>(_onLogoutRequested, transformer: sequential());
    on<AuthSessionInvalidated>(
      _onSessionInvalidated,
      transformer: sequential(),
    );
    on<AuthHeartbeatTicked>(_onHeartbeatTicked, transformer: droppable());
    on<AuthSessionRestoreRequested>(
      _onRestoreRequested,
      transformer: droppable(),
    );
  }

  final Login _login;
  final Logout _logout;
  final Heartbeat? _heartbeat;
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

  Future<void> _onSessionInvalidated(
    AuthSessionInvalidated event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! AuthAuthenticated) return;
    await _logout();
    if (emit.isDone) return;
    emit(const AuthSessionExpired());
  }

  Future<void> _onHeartbeatTicked(
    AuthHeartbeatTicked event,
    Emitter<AuthState> emit,
  ) async {
    final heartbeat = _heartbeat;
    if (heartbeat == null || state is! AuthAuthenticated) return;
    try {
      await heartbeat();
    } on AuthException catch (error) {
      if (emit.isDone) return;
      if (error.failure.code == FailureCode.sessionReplaced ||
          error.failure.code == FailureCode.unauthenticated) {
        await _logout();
        if (emit.isDone) return;
        emit(const AuthSessionExpired());
      }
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
