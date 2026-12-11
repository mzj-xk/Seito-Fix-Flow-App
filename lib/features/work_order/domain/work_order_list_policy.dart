import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_filter.dart';

const _inProgressStatuses = {
  WorkOrderStatus.accepted,
  WorkOrderStatus.enRoute,
  WorkOrderStatus.onSite,
  WorkOrderStatus.repairing,
  WorkOrderStatus.waitingParts,
  WorkOrderStatus.awaitingCustomerConfirm,
};

List<WorkOrder> filterWorkOrders(
  List<WorkOrder> orders,
  WorkOrderFilter filter,
  String keyword,
) {
  final byStatus = switch (filter) {
    WorkOrderFilter.all => orders,
    WorkOrderFilter.pending =>
      orders.where((order) => order.status == WorkOrderStatus.pending).toList(),
    WorkOrderFilter.inProgress =>
      orders
          .where((order) => _inProgressStatuses.contains(order.status))
          .toList(),
    WorkOrderFilter.completed =>
      orders
          .where((order) => order.status == WorkOrderStatus.completed)
          .toList(),
  };

  final query = keyword.trim().toLowerCase();
  if (query.isEmpty) return byStatus;

  return byStatus
      .where(
        (order) =>
            order.jobNo.toLowerCase().contains(query) ||
            order.customerName.toLowerCase().contains(query) ||
            order.address.toLowerCase().contains(query) ||
            order.contactName.toLowerCase().contains(query) ||
            order.contactPhone.toLowerCase().contains(query),
      )
      .toList();
}
