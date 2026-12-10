import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class Login {
  const Login(this._repository);

  final AuthRepository _repository;

  Future<User> call({
    required String account,
    required String password,
    bool takeover = false,
  }) async {
    final normalizedAccount = account.trim();
    if (normalizedAccount.isEmpty) {
      throw const AuthException(Failure(FailureCode.accountRequired));
    }
    if (password.isEmpty) {
      throw const AuthException(Failure(FailureCode.passwordRequired));
    }
    if (password.length < 6) {
      throw const AuthException(Failure(FailureCode.passwordTooShort));
    }

    try {
      return await _repository.login(
        account: normalizedAccount,
        password: password,
        takeover: takeover,
      );
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(Failure(FailureCode.unknown));
    }
  }
}
