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

/// 启动时尝试用本地 token 恢复会话。
final class AuthSessionRestoreRequested extends AuthEvent {
  const AuthSessionRestoreRequested();
}
