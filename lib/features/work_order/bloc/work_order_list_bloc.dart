import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_filter.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';

class WorkOrderListBloc extends Bloc<WorkOrderListEvent, WorkOrderListState> {
  WorkOrderListBloc({required LoadWorkOrders loadWorkOrders})
      : _load = loadWorkOrders,
        super(const WorkOrderListInitial()) {
    on<WorkOrderListStarted>(_onStarted, transformer: droppable());
    on<WorkOrderListRefreshed>(_onRefreshed, transformer: droppable());
    on<WorkOrderListFilterChanged>(_onFilterChanged);
  }

  final LoadWorkOrders _load;

  Future<void> _onStarted(
    WorkOrderListStarted event,
    Emitter<WorkOrderListState> emit,
  ) async {
    emit(const WorkOrderListLoading());
    await _loadOrders(emit);
  }

  Future<void> _onRefreshed(
    WorkOrderListRefreshed event,
    Emitter<WorkOrderListState> emit,
  ) async {
    final current = state;
    if (current is! WorkOrderListLoaded) return;

    emit(current.copyWith(isRefreshing: true));
    await _loadOrders(emit, filter: current.filter);
  }

  void _onFilterChanged(
    WorkOrderListFilterChanged event,
    Emitter<WorkOrderListState> emit,
  ) {
    final current = state;
    if (current is! WorkOrderListLoaded) return;

    emit(current.copyWith(filter: event.filter));
  }

  Future<void> _loadOrders(
    Emitter<WorkOrderListState> emit, {
    WorkOrderFilter filter = WorkOrderFilter.all,
  }) async {
    try {
      final orders = await _load();
      if (emit.isDone) return;
      emit(WorkOrderListLoaded(orders: orders, filter: filter));
    } on WorkOrderException catch (error) {
      if (emit.isDone) return;
      emit(WorkOrderListFailure(error.failure));
    }
  }
}
