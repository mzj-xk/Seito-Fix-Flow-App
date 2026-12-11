import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_event.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_filter.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/work_order_sorter.dart';

class WorkOrderListBloc extends Bloc<WorkOrderListEvent, WorkOrderListState> {
  WorkOrderListBloc({
    required LoadWorkOrders loadWorkOrders,
    WatchWorkOrders? watchWorkOrders,
    required String currentUserId,
  }) : _load = loadWorkOrders,
       _watch = watchWorkOrders,
       _currentUserId = currentUserId,
       super(const WorkOrderListInitial()) {
    on<WorkOrderListStarted>(_onStarted, transformer: droppable());
    on<WorkOrderListPushReceived>(_onPushReceived, transformer: sequential());
    on<WorkOrderListRefreshed>(_onRefreshed, transformer: droppable());
    on<WorkOrderListFilterChanged>(_onFilterChanged);
    on<WorkOrderListKeywordChanged>(_onKeywordChanged);
  }

  final LoadWorkOrders _load;
  final WatchWorkOrders? _watch;
  final String _currentUserId;

  StreamSubscription<WorkOrderEvent>? _subscription;
  int _noticeSeq = 0;

  /// 本次会话里新到的工单：推送新增后置顶，接单/推进后移除。
  final Set<String> _pinnedOrderIds = {};

  Future<void> _onStarted(
    WorkOrderListStarted event,
    Emitter<WorkOrderListState> emit,
  ) async {
    _subscribeToPush();
    emit(const WorkOrderListInProgress());
    await _loadOrders(emit);
  }

  /// Realtime push: merge, re-sort, and expose a one-shot notice via state.
  void _subscribeToPush() {
    final watch = _watch;
    if (watch == null || _subscription != null) {
      return;
    }
    _subscription = watch().listen(
      (event) => add(WorkOrderListPushReceived(event)),
    );
  }

  void _onPushReceived(
    WorkOrderListPushReceived message,
    Emitter<WorkOrderListState> emit,
  ) {
    final current = state;
    if (current is! WorkOrderListSuccess) {
      return;
    }

    final event = message.event;
    final orders = [...current.orders];
    final index = orders.indexWhere((order) => order.id == event.order.id);
    final previous = index >= 0 ? orders[index] : null;
    WorkOrderListNotice? notice;

    switch (event.type) {
      case WorkOrderEventType.created:
        if (_isAssignedToOther(event.order)) return;
        if (index == -1) {
          orders.add(event.order);
          _pinnedOrderIds.add(event.order.id);
          notice = _notice(
            event.order.assigneeId == _currentUserId
                ? WorkOrderListNoticeType.assigned
                : WorkOrderListNoticeType.created,
            event.order,
          );
        }
      case WorkOrderEventType.updated:
        if (_isAssignedToOther(event.order)) {
          if (index >= 0) {
            orders.removeAt(index);
            _pinnedOrderIds.remove(event.order.id);
          }
          break;
        }
        if (index == -1) {
          if (event.order.assigneeId == null) {
            orders.add(event.order);
            _pinnedOrderIds.add(event.order.id);
          } else if (event.order.assigneeId == _currentUserId) {
            orders.add(event.order);
            _pinnedOrderIds.add(event.order.id);
            notice = _notice(WorkOrderListNoticeType.assigned, event.order);
          }
          break;
        }
        orders[index] = event.order;
        // 接单/推进后不再是“新到”，回到日历队列。
        if (event.order.status != WorkOrderStatus.pending) {
          _pinnedOrderIds.remove(event.order.id);
        }
        if (previous?.assigneeId != _currentUserId &&
            event.order.assigneeId == _currentUserId) {
          notice = _notice(WorkOrderListNoticeType.assigned, event.order);
        }
    }

    emit(
      current.copyWith(
        orders: sortWorkOrders(orders, pinnedIds: _pinnedOrderIds),
        notice: notice,
      ),
    );
  }

  WorkOrderListNotice _notice(WorkOrderListNoticeType type, WorkOrder order) =>
      WorkOrderListNotice(id: ++_noticeSeq, type: type, order: order);

  bool _isAssignedToOther(WorkOrder order) =>
      order.assigneeId != null && order.assigneeId != _currentUserId;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    _subscription = null;
    return super.close();
  }

  Future<void> _onRefreshed(
    WorkOrderListRefreshed event,
    Emitter<WorkOrderListState> emit,
  ) async {
    final current = state;
    if (current is! WorkOrderListSuccess) return;

    emit(current.copyWith(isRefreshing: true));
    await _loadOrders(emit, filter: current.filter, keyword: current.keyword);
  }

  void _onFilterChanged(
    WorkOrderListFilterChanged event,
    Emitter<WorkOrderListState> emit,
  ) {
    final current = state;
    if (current is! WorkOrderListSuccess) return;

    emit(current.copyWith(filter: event.filter));
  }

  void _onKeywordChanged(
    WorkOrderListKeywordChanged event,
    Emitter<WorkOrderListState> emit,
  ) {
    final current = state;
    if (current is! WorkOrderListSuccess) return;

    emit(current.copyWith(keyword: event.keyword));
  }

  Future<void> _loadOrders(
    Emitter<WorkOrderListState> emit, {
    WorkOrderFilter filter = WorkOrderFilter.all,
    String keyword = '',
  }) async {
    try {
      final orders = await _load();
      if (emit.isDone) return;
      // 刷新后清掉已不在列表里的置顶 id，避免集合无限增长。
      _pinnedOrderIds.removeWhere(
        (id) => !orders.any((order) => order.id == id),
      );
      emit(
        WorkOrderListSuccess(
          orders: sortWorkOrders(orders, pinnedIds: _pinnedOrderIds),
          filter: filter,
          keyword: keyword,
        ),
      );
    } on WorkOrderException catch (error) {
      if (emit.isDone) return;
      emit(WorkOrderListFailure(error.failure));
    }
  }
}
