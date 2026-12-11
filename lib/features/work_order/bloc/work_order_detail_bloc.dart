import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_photo_request.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/upload_work_order_media.dart';

class WorkOrderDetailBloc
    extends Bloc<WorkOrderDetailEvent, WorkOrderDetailState> {
  WorkOrderDetailBloc({
    required WorkOrder order,
    required AdvanceWorkOrder advanceWorkOrder,
    required UploadWorkOrderMedia uploadMedia,
    LoadWorkOrderHistory? loadHistory,
  }) : _advance = advanceWorkOrder,
       _uploadMedia = uploadMedia,
       _loadHistory = loadHistory,
       super(WorkOrderDetailState(order: order)) {
    on<WorkOrderActionPressed>(_onActionPressed, transformer: droppable());
    on<WorkOrderPhotoCaptured>(_onPhotoCaptured, transformer: droppable());
    on<WorkOrderPhotoCancelled>(_onPhotoCancelled);
    on<WorkOrderPartsConfirmed>(_onPartsConfirmed, transformer: sequential());
    on<WorkOrderPartsConfirmationDismissed>(_onPartsConfirmationDismissed);
    on<WorkOrderDetailHistoryRequested>(
      _onHistoryRequested,
      transformer: droppable(),
    );
  }

  final AdvanceWorkOrder _advance;
  final UploadWorkOrderMedia _uploadMedia;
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
        state.copyWith(isHistoryLoading: false, historyFailure: error.failure),
      );
    }
  }

  Future<void> _onPartsConfirmed(
    WorkOrderPartsConfirmed event,
    Emitter<WorkOrderDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        partsConfirmationRequested: false,
        partsConfirmedForDepart: true,
      ),
    );
    await _submitAction(WorkOrderAction.depart, emit);
  }

  void _onPartsConfirmationDismissed(
    WorkOrderPartsConfirmationDismissed event,
    Emitter<WorkOrderDetailState> emit,
  ) {
    emit(state.copyWith(partsConfirmationRequested: false));
  }

  Future<void> _onActionPressed(
    WorkOrderActionPressed event,
    Emitter<WorkOrderDetailState> emit,
  ) async {
    if (event.action == WorkOrderAction.depart &&
        state.order.parts.isNotEmpty &&
        !state.partsConfirmedForDepart) {
      emit(state.copyWith(partsConfirmationRequested: true));
      return;
    }

    final scene = WorkOrderPhotoPolicy.sceneFor(event.action);
    if (scene != null) {
      // Never call the server first: the photo is part of the action.
      emit(
        state.copyWith(
          photoRequest: WorkOrderPhotoRequest(
            action: event.action,
            scene: scene,
          ),
          clearFailure: true,
        ),
      );
      return;
    }

    await _submitAction(event.action, emit);
  }

  Future<void> _onPhotoCaptured(
    WorkOrderPhotoCaptured event,
    Emitter<WorkOrderDetailState> emit,
  ) async {
    final request = state.photoRequest;
    if (request == null) {
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        clearPhotoRequest: true,
        clearFailure: true,
      ),
    );

    try {
      await _uploadMedia(
        orderId: state.order.id,
        scene: request.scene,
        bytes: event.bytes,
        capturedAt: event.capturedAt,
      );
      if (emit.isDone) return;

      final updated = await _advance(
        orderId: state.order.id,
        action: request.action,
      );
      if (emit.isDone) return;

      emit(WorkOrderDetailState(order: updated, history: state.history));
      add(const WorkOrderDetailHistoryRequested());
    } on WorkOrderException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(isSubmitting: false, failure: error.failure));
    }
  }

  void _onPhotoCancelled(
    WorkOrderPhotoCancelled event,
    Emitter<WorkOrderDetailState> emit,
  ) {
    if (state.photoRequest == null) {
      return;
    }
    emit(state.copyWith(clearPhotoRequest: true));
  }

  Future<void> _submitAction(
    WorkOrderAction action,
    Emitter<WorkOrderDetailState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    try {
      final updated = await _advance(orderId: state.order.id, action: action);
      if (emit.isDone) return;
      emit(WorkOrderDetailState(order: updated, history: state.history));
      add(const WorkOrderDetailHistoryRequested());
    } on WorkOrderException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(isSubmitting: false, failure: error.failure));
    }
  }
}
