import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/shared/auth/session_store.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

/// 启动时恢复会话：
/// - 没有 token → null（停在登录页）
/// - token 有效 → 返回用户
/// - token 失效（401）→ 清 session 并返回 null
/// - 网络失败 → **保留 token**，返回 null（下次启动再试，避免断网即登出）
class RestoreSession {
  const RestoreSession(this._repository, this._session);

  final AuthRepository _repository;
  final SessionStore _session;

  Future<User?> call() async {
    final token = await _session.readToken();
    if (token == null) {
      return null;
    }

    try {
      return await _repository.me();
    } on AuthException catch (error) {
      if (error.failure.code == FailureCode.unauthenticated) {
        await _session.clear();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
