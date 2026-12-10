import 'package:equatable/equatable.dart';

/// UI-facing failure kinds. Business codes are mapped in
/// `shared/network/api_error_codes.dart`; unknown codes fall back to [unknown].
enum FailureCode {
  // 本地校验
  accountRequired,
  passwordRequired,
  passwordTooShort,

  // 业务
  invalidCredentials,
  illegalTransition,
  accountInUse,
  sessionReplaced,
  validation,
  unauthenticated,
  forbidden,
  notFound,
  conflict,
  businessRule,
  photoRequired,
  tooManyRequests,

  // 传输
  network,
  timeout,
  server,

  unknown,
}

class Failure extends Equatable {
  const Failure(this.code);

  final FailureCode code;

  @override
  List<Object?> get props => [code];
}
