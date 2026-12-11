import 'package:seito_fix_flow/shared/error/failure.dart';

class PartsException implements Exception {
  const PartsException(this.failure);

  final Failure failure;

  @override
  String toString() => 'PartsException(${failure.code})';
}
