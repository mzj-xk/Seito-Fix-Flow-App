import 'package:seito_fix_flow/shared/auth/session_store.dart';

/// Clears the persisted session (token + profile).
class Logout {
  const Logout(this._session);

  final SessionStore _session;

  Future<void> call() => _session.clear();
}
