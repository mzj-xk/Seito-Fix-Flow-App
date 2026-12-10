// =============================================================================
// MOCK DATA — 测试专用假实现（生产代码已接入 HttpAuthRepository）。
// 演示账号：0088001 / 123456
// =============================================================================

import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

/// MOCK：测试用登录仓库。
class FakeAuthRepository implements AuthRepository {
  const FakeAuthRepository({
    this.delay = const Duration(milliseconds: 800),
  });

  final Duration delay;

  @override
  Future<User> login({
    required String account,
    required String password,
    bool takeover = false,
  }) async {
    await Future<void>.delayed(delay);

    if (account == '0088001' && password == '123456') {
      return const User(
        id: 'E001',
        name: 'Mike Mai',
        role: UserRole.engineer,
      );
    }

    throw const AuthException(Failure(FailureCode.invalidCredentials));
  }

  /// 测试用：固定返回演示用户；需要「token 失效」时用 [FailingMeAuthRepository]。
  @override
  Future<void> heartbeat() async {}

  @override
  Future<void> logout() async {}

  @override
  Future<User> me() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return const User(id: 'E001', name: 'Mike Mai', role: UserRole.engineer);
  }
}

/// 测试用：`/auth/me` 返回指定失败（例如 token 过期）。
class FailingMeAuthRepository extends FakeAuthRepository {
  const FailingMeAuthRepository(this.code, {super.delay = Duration.zero});

  final FailureCode code;

  @override
  Future<User> me() async => throw AuthException(Failure(code));
}
