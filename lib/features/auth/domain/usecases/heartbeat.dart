import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';

/// Renews the active server-side session lease.
class Heartbeat {
  const Heartbeat(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.heartbeat();
}
