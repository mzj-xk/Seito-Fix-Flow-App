// =============================================================================
// MOCK DATA — 演示用假实现，接入真实接口时替换为 HttpAuthRepository。
// 演示账号：mm / 123456
// =============================================================================

import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

/// MOCK：本地假实现，接口接入前用它跑通流程。
///
/// 演示账号：mm / 123456
class FakeAuthRepository implements AuthRepository {
  const FakeAuthRepository({
    this.delay = const Duration(milliseconds: 800),
  });

  final Duration delay;

  @override
  Future<User> login({
    required String account,
    required String password,
  }) async {
    await Future<void>.delayed(delay);

    if (account == 'mm' && password == '123456') {
      return const User(
        id: 'E001',
        name: 'Mike Mai',
        role: UserRole.engineer,
      );
    }

    throw const AuthException(Failure(FailureCode.invalidCredentials));
  }
}
