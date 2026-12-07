import 'package:seito_fix_flow/shared/error/failure.dart';

class WorkOrderException implements Exception {
  const WorkOrderException(this.failure);

  final Failure failure;

  @override
  String toString() => 'WorkOrderException(${failure.code.name})';
}
