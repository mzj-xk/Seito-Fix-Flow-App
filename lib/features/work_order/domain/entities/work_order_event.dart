import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';

enum WorkOrderEventType { created, updated }

/// Push event from `/ws` (`work_order.created` / `work_order.updated`).
class WorkOrderEvent extends Equatable {
  const WorkOrderEvent({required this.type, required this.order});

  final WorkOrderEventType type;
  final WorkOrder order;

  @override
  List<Object?> get props => [type, order];
}
