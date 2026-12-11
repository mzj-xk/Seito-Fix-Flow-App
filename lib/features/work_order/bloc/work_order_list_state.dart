import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_filter.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

enum WorkOrderListNoticeType { created, assigned }

final class WorkOrderListNotice extends Equatable {
  const WorkOrderListNotice({
    required this.id,
    required this.type,
    required this.order,
  });

  final int id;
  final WorkOrderListNoticeType type;
  final WorkOrder order;

  @override
  List<Object?> get props => [id, type, order];
}

sealed class WorkOrderListState extends Equatable {
  const WorkOrderListState();

  @override
  List<Object?> get props => const [];
}

final class WorkOrderListInitial extends WorkOrderListState {
  const WorkOrderListInitial();
}

final class WorkOrderListInProgress extends WorkOrderListState {
  const WorkOrderListInProgress();
}

final class WorkOrderListFailure extends WorkOrderListState {
  const WorkOrderListFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class WorkOrderListSuccess extends WorkOrderListState {
  const WorkOrderListSuccess({
    required this.orders,
    this.filter = WorkOrderFilter.all,
    this.keyword = '',
    this.isRefreshing = false,
    this.notice,
  });

  final List<WorkOrder> orders;
  final WorkOrderFilter filter;
  final String keyword;
  final bool isRefreshing;
  final WorkOrderListNotice? notice;

  WorkOrderListSuccess copyWith({
    List<WorkOrder>? orders,
    WorkOrderFilter? filter,
    String? keyword,
    bool? isRefreshing,
    WorkOrderListNotice? notice,
    bool clearNotice = false,
  }) {
    return WorkOrderListSuccess(
      orders: orders ?? this.orders,
      filter: filter ?? this.filter,
      keyword: keyword ?? this.keyword,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      notice: clearNotice ? null : (notice ?? this.notice),
    );
  }

  @override
  List<Object?> get props => [orders, filter, keyword, isRefreshing];
}
