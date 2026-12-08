import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class LoadWorkOrderHistory {
  const LoadWorkOrderHistory(this._repository);

  final WorkOrderRepository _repository;

  Future<List<WorkOrderHistoryItem>> call(String orderId) async {
    try {
      return await _repository.loadHistory(orderId);
    } on WorkOrderException {
      rethrow;
    } catch (_) {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }
}
