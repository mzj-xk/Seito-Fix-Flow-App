import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';

class WorkOrderDetailBloc
    extends Bloc<WorkOrderDetailEvent, WorkOrderDetailState> {
  WorkOrderDetailBloc({
    required WorkOrder order,
    required AdvanceWorkOrder advanceWorkOrder,
  })  : _advance = advanceWorkOrder,
        super(WorkOrderDetailState(order: order)) {
    on<WorkOrderActionPressed>(
      _onActionPressed,
      transformer: droppable(),
    );
  }

  final AdvanceWorkOrder _advance;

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
      emit(WorkOrderDetailState(order: updated));
    } on WorkOrderException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(isSubmitting: false, failure: error.failure));
    }
  }
}
