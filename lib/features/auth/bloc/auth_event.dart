import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

final class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({
    required this.account,
    required this.password,
    this.takeover = false,
  });

  final String account;
  final String password;
  final bool takeover;

  /// 密码不进 props，避免被日志或 toString 带出。
  @override
  List<Object?> get props => [account, takeover];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// 心跳到期或收到 401005 后，由 Bloc 统一清理会话。
final class AuthSessionInvalidated extends AuthEvent {
  const AuthSessionInvalidated();
}

/// 由 App shell 定时/回到前台触发，UI 不直接调数据层。
final class AuthHeartbeatTicked extends AuthEvent {
  const AuthHeartbeatTicked();
}

/// 启动时尝试用本地 token 恢复会话。
final class AuthSessionRestoreRequested extends AuthEvent {
  const AuthSessionRestoreRequested();
}
