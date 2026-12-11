import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';

/// Shared list ordering: pending first, then active, then closed.
/// Within a group urgent work orders come first, then earliest scheduled.
List<WorkOrder> sortWorkOrders(Iterable<WorkOrder> orders) {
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
}

int _statusRank(WorkOrderStatus status) => switch (status) {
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

int _priorityRank(WorkOrderPriority priority) =>
    priority == WorkOrderPriority.urgent ? 0 : 1;
