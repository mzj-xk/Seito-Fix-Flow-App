import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_filter.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';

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

final class WorkOrderListKeywordChanged extends WorkOrderListEvent {
  const WorkOrderListKeywordChanged(this.keyword);

  final String keyword;

  @override
  List<Object?> get props => [keyword];
}

/// Internal: a `/ws` push arrived and must be merged into the list.
final class WorkOrderListPushReceived extends WorkOrderListEvent {
  const WorkOrderListPushReceived(this.event);

  final WorkOrderEvent event;

  @override
  List<Object?> get props => [event];
}
