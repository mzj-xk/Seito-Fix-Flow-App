import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_filter.dart';

sealed class WorkOrderListEvent extends Equatable {
  const WorkOrderListEvent();

  @override
  List<Object?> get props => const [];
}

final class WorkOrderListStarted extends WorkOrderListEvent {
  const WorkOrderListStarted();
}

final class WorkOrderListRefreshed extends WorkOrderListEvent {
  const WorkOrderListRefreshed();
}

final class WorkOrderListFilterChanged extends WorkOrderListEvent {
  const WorkOrderListFilterChanged(this.filter);

  final WorkOrderFilter filter;

  @override
  List<Object?> get props => [filter];
}
