import 'package:seito_fix_flow/shared/entities/user.dart';

abstract interface class AuthRepository {
  Future<User> login({
    required String account,
    required String password,
  });
}
