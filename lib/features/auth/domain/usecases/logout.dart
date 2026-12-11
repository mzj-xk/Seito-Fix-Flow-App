import 'dart:async';

import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/shared/auth/session_store.dart';

/// Clears the persisted session (token + profile).
class Logout {
  const Logout(this._session, {this.repository, this.onLoggedOut});

  final SessionStore _session;
  final AuthRepository? repository;

  /// Extra cleanup (e.g. closing the realtime socket, clearing local drafts).
  final FutureOr<void> Function()? onLoggedOut;

  Future<void> call() async {
    await repository?.logout();
    await _session.clear();
    await onLoggedOut?.call();
  }
}
