import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';

class WorkOrderDetailBloc
    extends Bloc<WorkOrderDetailEvent, WorkOrderDetailState> {
  WorkOrderDetailBloc({
    required WorkOrder order,
    required AdvanceWorkOrder advanceWorkOrder,
    LoadWorkOrderHistory? loadHistory,
  })  : _advance = advanceWorkOrder,
        _loadHistory = loadHistory,
        super(WorkOrderDetailState(order: order)) {
    on<WorkOrderActionPressed>(
      _onActionPressed,
      transformer: droppable(),
    );
    on<WorkOrderDetailHistoryRequested>(
      _onHistoryRequested,
      transformer: droppable(),
    );
  }

  final AdvanceWorkOrder _advance;
  final LoadWorkOrderHistory? _loadHistory;

  Future<void> _onHistoryRequested(
    WorkOrderDetailHistoryRequested event,
    Emitter<WorkOrderDetailState> emit,
  ) async {
    final load = _loadHistory;
    if (load == null) {
      return;
    }

    emit(state.copyWith(isHistoryLoading: true, clearHistoryFailure: true));
    try {
      final items = await load(state.order.id);
      if (emit.isDone) return;
      emit(state.copyWith(history: items, isHistoryLoading: false));
    } on WorkOrderException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          isHistoryLoading: false,
          historyFailure: error.failure,
        ),
      );
    }
  }

  Future<void> _onActionPressed(
    WorkOrderActionPressed event,
    Emitter<WorkOrderDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    try {
      final updated = await _advance(
        orderId: state.order.id,
        action: event.action,
      );
      if (emit.isDone) return;
      emit(WorkOrderDetailState(order: updated, history: state.history));
      add(const WorkOrderDetailHistoryRequested());
    } on WorkOrderException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(isSubmitting: false, failure: error.failure));
    }
  }
}
