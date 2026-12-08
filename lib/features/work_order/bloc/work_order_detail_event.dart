import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';

sealed class WorkOrderDetailEvent extends Equatable {
  const WorkOrderDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class WorkOrderActionPressed extends WorkOrderDetailEvent {
  const WorkOrderActionPressed(this.action);

  final WorkOrderAction action;

  @override
  List<Object?> get props => [action];
}

/// 打开详情时加载状态时间线。
final class WorkOrderDetailHistoryRequested extends WorkOrderDetailEvent {
  const WorkOrderDetailHistoryRequested();
}
