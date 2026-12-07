import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class LoadWorkOrders {
  const LoadWorkOrders(this._repository);

  final WorkOrderRepository _repository;

  Future<List<WorkOrder>> call() async {
    try {
      final orders = await _repository.loadWorkOrders();
      final sorted = [...orders];
      sorted.sort((a, b) {
        final statusRank = _statusRank(a.status).compareTo(_statusRank(b.status));
        if (statusRank != 0) return statusRank;

        final priorityRank =
            _priorityRank(a.priority).compareTo(_priorityRank(b.priority));
        if (priorityRank != 0) return priorityRank;

        return a.scheduledAt.compareTo(b.scheduledAt);
      });
      return sorted;
    } on WorkOrderException {
      rethrow;
    } catch (_) {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }

  static int _statusRank(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.pending => 0,
        WorkOrderStatus.accepted ||
        WorkOrderStatus.enRoute ||
        WorkOrderStatus.onSite ||
        WorkOrderStatus.repairing ||
        WorkOrderStatus.waitingParts ||
        WorkOrderStatus.awaitingCustomerConfirm =>
          1,
        WorkOrderStatus.completed || WorkOrderStatus.cancelled => 2,
      };

  static int _priorityRank(WorkOrderPriority priority) =>
      priority == WorkOrderPriority.urgent ? 0 : 1;
}
