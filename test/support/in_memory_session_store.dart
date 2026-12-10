import 'package:seito_fix_flow/shared/auth/session_store.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';

class InMemorySessionStore implements SessionStore {
  InMemorySessionStore({String? token, User? user})
      : _token = token,
        _user = user;

  String? _token;
  User? _user;

  String? get token => _token;

  User? get user => _user;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    _token = token;
  }

  @override
  Future<User?> readUser() async => _user;

  @override
  Future<void> writeUser(User user) async {
    _user = user;
  }

  @override
  Future<String> readDeviceId() async => 'test-device';

  @override
  Future<void> clear() async {
    _token = null;
    _user = null;
  }
}
