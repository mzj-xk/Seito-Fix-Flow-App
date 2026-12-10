import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => const [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthSubmitting extends AuthState {
  const AuthSubmitting();
}

/// 正在校验本地 token（显示启动页，避免闪一下登录页）。
final class AuthRestoring extends AuthState {
  const AuthRestoring();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class AuthSessionExpired extends AuthState {
  const AuthSessionExpired();
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
