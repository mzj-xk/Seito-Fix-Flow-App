import 'package:equatable/equatable.dart';

enum UserRole { engineer, dispatcher, admin }

class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.role,
    this.employeeCode,
  });

  final String id;
  final String name;
  final UserRole role;

  /// 7 位工号，如 `0088001`；历史账号可能为空。
  final String? employeeCode;

  /// 水印里只放语言中立的工号。
  String get watermarkId => employeeCode ?? '';

  @override
  List<Object?> get props => [id, name, role, employeeCode];
}
