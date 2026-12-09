import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_filter.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';

class WorkOrderListBloc extends Bloc<WorkOrderListEvent, WorkOrderListState> {
  WorkOrderListBloc({
    required LoadWorkOrders loadWorkOrders,
    WatchWorkOrders? watchWorkOrders,
  })  : _load = loadWorkOrders,
        _watch = watchWorkOrders,
        super(const WorkOrderListInitial()) {
    on<WorkOrderListStarted>(_onStarted, transformer: droppable());
    on<WorkOrderListPushReceived>(_onPushReceived, transformer: sequential());
    on<WorkOrderListRefreshed>(_onRefreshed, transformer: droppable());
    on<WorkOrderListFilterChanged>(_onFilterChanged);
    on<WorkOrderListKeywordChanged>(_onKeywordChanged);
  }

  final LoadWorkOrders _load;
  final WatchWorkOrders? _watch;

  StreamSubscription<WorkOrderEvent>? _subscription;

  /// Emits newly pushed orders so the UI can show a snackbar.
  final StreamController<WorkOrder> _createdOrders =
      StreamController<WorkOrder>.broadcast();

  Stream<WorkOrder> get createdOrders => _createdOrders.stream;

  Future<void> _onStarted(
    WorkOrderListStarted event,
    Emitter<WorkOrderListState> emit,
  ) async {
    _subscribeToPush();
    emit(const WorkOrderListLoading());
    await _loadOrders(emit);
  }

  /// Realtime push: prepend `created`, replace `updated`.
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
    if (current is! WorkOrderListLoaded) {
      return;
    }

    final event = message.event;
    final orders = [...current.orders];
    final index = orders.indexWhere((order) => order.id == event.order.id);

    switch (event.type) {
      case WorkOrderEventType.created:
        if (index == -1) {
          orders.insert(0, event.order);
          _createdOrders.add(event.order);
        }
      case WorkOrderEventType.updated:
        if (index == -1) {
          return;
        }
        orders[index] = event.order;
    }

    emit(current.copyWith(orders: orders));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    _subscription = null;
    await _createdOrders.close();
    return super.close();
  }

  Future<void> _onRefreshed(
    WorkOrderListRefreshed event,
    Emitter<WorkOrderListState> emit,
  ) async {
    final current = state;
    if (current is! WorkOrderListLoaded) return;

    emit(current.copyWith(isRefreshing: true));
    await _loadOrders(
      emit,
      filter: current.filter,
      keyword: current.keyword,
    );
  }

  void _onFilterChanged(
    WorkOrderListFilterChanged event,
    Emitter<WorkOrderListState> emit,
  ) {
    final current = state;
    if (current is! WorkOrderListLoaded) return;

    emit(current.copyWith(filter: event.filter));
  }

  void _onKeywordChanged(
    WorkOrderListKeywordChanged event,
    Emitter<WorkOrderListState> emit,
  ) {
    final current = state;
    if (current is! WorkOrderListLoaded) return;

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
      emit(
        WorkOrderListLoaded(
          orders: orders,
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
