import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';

class WorkOrderStateMachine {
  const WorkOrderStateMachine._();

  /// 主流程之外的迁移（waitForParts / resumeRepair / rework / reassign / cancel）
  /// 不在 PDF v0.3 里，保留待流程优化；当前 UI 只走 [primaryActionFor]。
  static const Map<WorkOrderStatus, Map<WorkOrderAction, WorkOrderStatus>>
      transitions = {
    WorkOrderStatus.pending: {
      WorkOrderAction.accept: WorkOrderStatus.accepted,
      WorkOrderAction.cancel: WorkOrderStatus.cancelled,
    },
    WorkOrderStatus.accepted: {
      WorkOrderAction.depart: WorkOrderStatus.enRoute,
      WorkOrderAction.reassign: WorkOrderStatus.pending,
      WorkOrderAction.cancel: WorkOrderStatus.cancelled,
    },
    WorkOrderStatus.enRoute: {
      WorkOrderAction.arrive: WorkOrderStatus.onSite,
      WorkOrderAction.reassign: WorkOrderStatus.pending,
      WorkOrderAction.cancel: WorkOrderStatus.cancelled,
    },
    WorkOrderStatus.onSite: {
      WorkOrderAction.startRepair: WorkOrderStatus.repairing,
      WorkOrderAction.reassign: WorkOrderStatus.pending,
      WorkOrderAction.cancel: WorkOrderStatus.cancelled,
    },
    WorkOrderStatus.repairing: {
      WorkOrderAction.waitForParts: WorkOrderStatus.waitingParts,
      WorkOrderAction.submitForConfirm:
          WorkOrderStatus.awaitingCustomerConfirm,
      WorkOrderAction.cancel: WorkOrderStatus.cancelled,
    },
    WorkOrderStatus.waitingParts: {
      WorkOrderAction.resumeRepair: WorkOrderStatus.repairing,
      WorkOrderAction.cancel: WorkOrderStatus.cancelled,
    },
    WorkOrderStatus.awaitingCustomerConfirm: {
      WorkOrderAction.customerConfirm: WorkOrderStatus.completed,
      WorkOrderAction.rework: WorkOrderStatus.repairing,
      WorkOrderAction.cancel: WorkOrderStatus.cancelled,
    },
    WorkOrderStatus.completed: {},
    WorkOrderStatus.cancelled: {},
  };

  static bool can(WorkOrderStatus from, WorkOrderAction action) =>
      transitions[from]?.containsKey(action) ?? false;

  static WorkOrderStatus next(WorkOrderStatus from, WorkOrderAction action) {
    final to = transitions[from]?[action];
    if (to == null) {
      throw IllegalWorkOrderTransition(from: from, action: action);
    }
    return to;
  }

  static List<WorkOrderAction> actionsFrom(WorkOrderStatus status) =>
      transitions[status]?.keys.toList(growable: false) ?? const [];

  /// 当前只暴露主流程的单个前进动作；次按钮/意外分支后续再加。
  static WorkOrderAction? primaryActionFor(WorkOrderStatus status) =>
      switch (status) {
        WorkOrderStatus.pending => WorkOrderAction.accept,
        WorkOrderStatus.accepted => WorkOrderAction.depart,
        WorkOrderStatus.enRoute => WorkOrderAction.arrive,
        WorkOrderStatus.onSite => WorkOrderAction.startRepair,
        WorkOrderStatus.repairing => WorkOrderAction.submitForConfirm,
        WorkOrderStatus.waitingParts => WorkOrderAction.resumeRepair,
        WorkOrderStatus.awaitingCustomerConfirm =>
          WorkOrderAction.customerConfirm,
        WorkOrderStatus.completed || WorkOrderStatus.cancelled => null,
      };
}

class IllegalWorkOrderTransition implements Exception {
  const IllegalWorkOrderTransition({
    required this.from,
    required this.action,
  });

  final WorkOrderStatus from;
  final WorkOrderAction action;

  @override
  String toString() =>
      'IllegalWorkOrderTransition: $from --${action.name}--> ?';
}
