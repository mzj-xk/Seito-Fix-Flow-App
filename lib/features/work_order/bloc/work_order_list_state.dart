import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_filter.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

sealed class WorkOrderListState extends Equatable {
  const WorkOrderListState();

  @override
  List<Object?> get props => const [];
}

final class WorkOrderListInitial extends WorkOrderListState {
  const WorkOrderListInitial();
}

final class WorkOrderListLoading extends WorkOrderListState {
  const WorkOrderListLoading();
}

final class WorkOrderListFailure extends WorkOrderListState {
  const WorkOrderListFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class WorkOrderListLoaded extends WorkOrderListState {
  const WorkOrderListLoaded({
    required this.orders,
    this.filter = WorkOrderFilter.all,
    this.keyword = '',
    this.isRefreshing = false,
  });

  final List<WorkOrder> orders;
  final WorkOrderFilter filter;
  final String keyword;
  final bool isRefreshing;

  List<WorkOrder> get visibleOrders {
    final byStatus = switch (filter) {
      WorkOrderFilter.all => orders,
      WorkOrderFilter.pending => orders
          .where((order) => order.status == WorkOrderStatus.pending)
          .toList(),
      WorkOrderFilter.inProgress => orders
          .where((order) => _inProgressStatuses.contains(order.status))
          .toList(),
      WorkOrderFilter.completed => orders
          .where((order) => order.status == WorkOrderStatus.completed)
          .toList(),
    };

    final query = keyword.trim().toLowerCase();
    if (query.isEmpty) {
      return byStatus;
    }
    return byStatus
        .where(
          (order) =>
              order.jobNo.toLowerCase().contains(query) ||
              order.customerName.toLowerCase().contains(query) ||
              order.address.toLowerCase().contains(query) ||
              order.contactName.toLowerCase().contains(query) ||
              order.contactPhone.toLowerCase().contains(query),
        )
        .toList();
  }

  static const _inProgressStatuses = {
    WorkOrderStatus.accepted,
    WorkOrderStatus.enRoute,
    WorkOrderStatus.onSite,
    WorkOrderStatus.repairing,
    WorkOrderStatus.waitingParts,
    WorkOrderStatus.awaitingCustomerConfirm,
  };

  WorkOrderListLoaded copyWith({
    List<WorkOrder>? orders,
    WorkOrderFilter? filter,
    String? keyword,
    bool? isRefreshing,
  }) {
    return WorkOrderListLoaded(
      orders: orders ?? this.orders,
      filter: filter ?? this.filter,
      keyword: keyword ?? this.keyword,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [orders, filter, keyword, isRefreshing];
}
