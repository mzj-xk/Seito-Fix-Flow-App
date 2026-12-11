import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/work_order_sorter.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class LoadWorkOrders {
  const LoadWorkOrders(this._repository);

  final WorkOrderRepository _repository;

  Future<List<WorkOrder>> call() async {
    try {
      final orders = await _repository.loadWorkOrders();
      return sortWorkOrders(orders);
    } on WorkOrderException {
      rethrow;
    } catch (_) {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }
}
