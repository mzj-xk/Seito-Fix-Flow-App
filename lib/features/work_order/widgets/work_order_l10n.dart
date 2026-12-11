import 'package:flutter/widgets.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_filter.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';

extension WorkOrderL10n on BuildContext {
  String workOrderStatusLabel(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.pending => l10n.workOrderStatusPending,
        WorkOrderStatus.accepted => l10n.workOrderStatusAccepted,
        WorkOrderStatus.enRoute => l10n.workOrderStatusEnRoute,
        WorkOrderStatus.onSite => l10n.workOrderStatusOnSite,
        WorkOrderStatus.repairing => l10n.workOrderStatusRepairing,
        WorkOrderStatus.waitingParts => l10n.workOrderStatusWaitingParts,
        WorkOrderStatus.awaitingCustomerConfirm =>
          l10n.workOrderStatusAwaitingCustomerConfirm,
        WorkOrderStatus.completed => l10n.workOrderStatusCompleted,
        WorkOrderStatus.cancelled => l10n.workOrderStatusCancelled,
      };

  String workOrderFilterLabel(WorkOrderFilter filter) => switch (filter) {
        WorkOrderFilter.all => l10n.workOrderFilterAll,
        WorkOrderFilter.pending => l10n.workOrderFilterPending,
        WorkOrderFilter.inProgress => l10n.workOrderFilterInProgress,
        WorkOrderFilter.completed => l10n.workOrderFilterCompleted,
      };

  String workOrderActionLabel(WorkOrderAction action) => switch (action) {
        WorkOrderAction.accept => l10n.workOrderActionAccept,
        WorkOrderAction.depart => l10n.workOrderActionDepart,
        WorkOrderAction.arrive => l10n.workOrderActionArrive,
        WorkOrderAction.startRepair => l10n.workOrderActionStartRepair,
        WorkOrderAction.waitForParts => l10n.workOrderActionWaitForParts,
        WorkOrderAction.resumeRepair => l10n.workOrderActionResumeRepair,
        WorkOrderAction.submitForConfirm =>
          l10n.workOrderActionSubmitForConfirm,
        WorkOrderAction.customerConfirm =>
          l10n.workOrderActionCustomerConfirm,
        WorkOrderAction.rework => l10n.workOrderActionRework,
        WorkOrderAction.reassign => l10n.workOrderActionReassign,
        WorkOrderAction.cancel => l10n.workOrderActionCancel,
      };

  /// 历史记录里的动作是字符串；未知动作回退原值，避免新动作导致崩溃。
  String workOrderActionLabelByName(String name) {
    for (final action in WorkOrderAction.values) {
      if (action.name == name) {
        return workOrderActionLabel(action);
      }
    }
    return name;
  }

  String workOrderServiceTypeLabel(WorkOrderServiceType type) => switch (type) {
        WorkOrderServiceType.remote => l10n.workOrderServiceTypeRemote,
        WorkOrderServiceType.onSite => l10n.workOrderServiceTypeOnSite,
      };
}
