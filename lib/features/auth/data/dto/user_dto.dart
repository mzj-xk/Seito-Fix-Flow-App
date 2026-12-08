import 'package:seito_fix_flow/shared/entities/user.dart';

/// Backend `user` payload: `{ id, displayName, employeeCode, role }`.
class UserDto {
  const UserDto({
    required this.id,
    required this.displayName,
    required this.role,
    this.employeeCode,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String) {
      throw const FormatException('Malformed user payload');
    }
    final employeeCode = json['employeeCode'] is String
        ? json['employeeCode'] as String
        : null;
    return UserDto(
      id: id,
      displayName: json['displayName'] is String
          ? json['displayName'] as String
          : (employeeCode ?? ''),
      employeeCode: employeeCode,
      role: json['role'] is String ? json['role'] as String : 'engineer',
    );
  }

  final String id;
  final String displayName;
  final String? employeeCode;
  final String role;

  User toEntity() => User(
        id: id,
        name: displayName.isEmpty ? (employeeCode ?? '') : displayName,
        role: switch (role) {
          'dispatcher' => UserRole.dispatcher,
          'admin' => UserRole.admin,
          _ => UserRole.engineer,
        },
        employeeCode: employeeCode,
      );
}

/// `POST /auth/login` → `{ accessToken, user }`.
class LoginResponseDto {
  const LoginResponseDto({required this.accessToken, required this.user});

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    final token = json['accessToken'];
    final user = json['user'];
    if (token is! String || token.isEmpty || user is! Map<String, dynamic>) {
      throw const FormatException('Malformed login payload');
    }
    return LoginResponseDto(
      accessToken: token,
      user: UserDto.fromJson(user),
    );
  }

  final String accessToken;
  final UserDto user;
}
