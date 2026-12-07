import 'package:seito_fix_flow/shared/error/failure.dart';

class AuthException implements Exception {
  const AuthException(this.failure);

  final Failure failure;

  @override
  String toString() => 'AuthException(${failure.code.name})';
}
