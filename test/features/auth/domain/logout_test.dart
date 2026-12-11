import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/logout.dart';

import '../../../support/in_memory_session_store.dart';

void main() {
  test('awaits extra cleanup after the session is cleared', () async {
    final session = InMemorySessionStore(token: 'token-abc');
    var cleaned = false;

    await Logout(
      session,
      onLoggedOut: () async {
        // 清理必须发生在 token 清空之后，避免并发请求复用旧 token。
        expect(session.token, isNull);
        cleaned = true;
      },
    )();

    expect(cleaned, isTrue);
    expect(session.token, isNull);
  });
}
