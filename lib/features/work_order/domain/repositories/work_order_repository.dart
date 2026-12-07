import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';

abstract interface class WorkOrderRepository {
  Future<List<WorkOrder>> loadWorkOrders();

  Future<WorkOrder> findById(String orderId);

  Future<WorkOrder> updateStatus({
    required String orderId,
    required WorkOrderStatus status,
  });
}
