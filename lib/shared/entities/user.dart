import 'package:equatable/equatable.dart';

enum UserRole { engineer, dispatcher, admin }

class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final UserRole role;

  @override
  List<Object?> get props => [id, name, role];
}
