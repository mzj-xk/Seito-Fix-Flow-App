import 'package:equatable/equatable.dart';

enum FailureCode {
  accountRequired,
  passwordRequired,
  passwordTooShort,
  invalidCredentials,
  network,
  unknown,
}

class Failure extends Equatable {
  const Failure(this.code);

  final FailureCode code;

  @override
  List<Object?> get props => [code];
}
