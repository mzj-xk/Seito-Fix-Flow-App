import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';

/// Duration from the previous audited transition to [item].
///
/// The first transition uses the work order creation time as its start.
Duration? workOrderHistoryDuration({
  required WorkOrderHistoryItem item,
  required List<WorkOrderHistoryItem> history,
  required DateTime? createdAt,
}) {
  final index = history.indexOf(item);
  if (index < 0) return null;
  final previous = index == 0 ? createdAt : history[index - 1].createdAt;
  if (previous == null) return null;

  final value = item.createdAt.difference(previous);
  return value.isNegative ? Duration.zero : value;
}
