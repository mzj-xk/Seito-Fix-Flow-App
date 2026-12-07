import 'package:flutter/widgets.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_filter.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';

extension WorkOrderL10n on BuildContext {
  String workOrderStatusLabel(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.pending => l10n.workOrderStatusPending,
        WorkOrderStatus.accepted => l10n.workOrderStatusAccepted,
        WorkOrderStatus.enRoute => l10n.workOrderStatusEnRoute,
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
}
