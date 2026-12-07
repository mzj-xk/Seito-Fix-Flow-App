import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';

abstract interface class WorkOrderRepository {
  Future<List<WorkOrder>> loadWorkOrders();
}
