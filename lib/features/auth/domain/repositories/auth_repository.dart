import 'package:seito_fix_flow/shared/entities/user.dart';

abstract interface class AuthRepository {
  Future<User> login({
    required String account,
    required String password,
    bool takeover = false,
  });

  /// Validates the stored token and returns the current profile.
  Future<User> me();

  /// Renews the active session lease.
  Future<void> heartbeat();

  /// Revokes the current server-side session.
  Future<void> logout();
}
