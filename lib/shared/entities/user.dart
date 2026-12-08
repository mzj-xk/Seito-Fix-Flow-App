import 'package:equatable/equatable.dart';

enum UserRole { engineer, dispatcher, admin }

class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.role,
    this.username,
    this.employeeCode,
  });

  final String id;
  final String name;
  final UserRole role;

  /// 登录账号；工号登录时与 [employeeCode] 相同。
  final String? username;

  /// 7 位工号，如 `0088001`；历史账号可能为空。
  final String? employeeCode;

  /// 水印里只放语言中立的标识，优先工号。
  String get watermarkId => employeeCode ?? username ?? '';

  @override
  List<Object?> get props => [id, name, role, username, employeeCode];
}
