import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';

/// Persists the access token + last known profile.
///
/// Temporary: token in `SharedPreferences`; switch to `flutter_secure_storage`
/// before release (see `docs/04-api-contract.md` §6.5).
abstract interface class SessionStore {
  Future<String?> readToken();

  Future<void> writeToken(String token);

  Future<User?> readUser();

  Future<void> writeUser(User user);

  Future<String> readDeviceId();

  Future<void> clear();
}

class SharedPreferencesSessionStore implements SessionStore {
  static const _tokenKey = 'fix-flow.access-token';
  static const _userKey = 'fix-flow.user';
  static const _deviceKey = 'fix-flow.device-id';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<String?> readToken() async {
    final prefs = await _prefs;
    final token = prefs.getString(_tokenKey);
    return token == null || token.isEmpty ? null : token;
  }

  @override
  Future<void> writeToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(_tokenKey, token);
  }

  @override
  Future<User?> readUser() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) {
        return null;
      }
      final id = json['id'];
      final name = json['name'];
      final role = json['role'];
      if (id is! String || name is! String || role is! String) {
        return null;
      }
      return User(
        id: id,
        name: name,
        role: _parseRole(role),
        employeeCode: json['employeeCode'] is String
            ? json['employeeCode'] as String
            : null,
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> writeUser(User user) async {
    final prefs = await _prefs;
    await prefs.setString(
      _userKey,
      jsonEncode({
        'id': user.id,
        'name': user.name,
        'role': user.role.name,
        'employeeCode': user.employeeCode,
      }),
    );
  }

  @override
  Future<String> readDeviceId() async {
    final prefs = await _prefs;
    final existing = prefs.getString(_deviceKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = 'device-${List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
    await prefs.setString(_deviceKey, id);
    return id;
  }

  @override
  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_deviceKey);
  }

  static UserRole _parseRole(String value) => switch (value) {
        'dispatcher' => UserRole.dispatcher,
        'admin' => UserRole.admin,
        _ => UserRole.engineer,
      };
}
