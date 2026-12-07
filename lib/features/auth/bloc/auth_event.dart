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
  });

  final String account;
  final String password;

  /// 密码不进 props，避免被日志或 toString 带出。
  @override
  List<Object?> get props => [account];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
