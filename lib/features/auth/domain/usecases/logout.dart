import 'package:seito_fix_flow/shared/auth/session_store.dart';

/// Clears the persisted session (token + profile).
class Logout {
  const Logout(this._session, {this.onLoggedOut});

  final SessionStore _session;

  /// Extra cleanup (e.g. closing the realtime socket).
  final void Function()? onLoggedOut;

  Future<void> call() async {
    await _session.clear();
    onLoggedOut?.call();
  }
}
