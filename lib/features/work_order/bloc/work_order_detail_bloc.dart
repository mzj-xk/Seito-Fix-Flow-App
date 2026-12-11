import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/parts_checklist_draft.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_photo_request.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/parts_checklist_fingerprint.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/parts_checklist_store.dart';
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
    required String operatorId,
    LoadWorkOrderHistory? loadHistory,
    PartsChecklistStore? partsChecklistStore,
    DateTime Function()? now,
  }) : _advance = advanceWorkOrder,
       _uploadMedia = uploadMedia,
       _loadHistory = loadHistory,
       _operatorId = operatorId,
       _partsChecklistStore = partsChecklistStore,
       _now = now ?? DateTime.now,
       super(
         WorkOrderDetailState(
           order: order,
           checklistFingerprint: partsChecklistFingerprint(order.parts),
         ),
       ) {
    on<WorkOrderActionPressed>(_onActionPressed, transformer: droppable());
    on<WorkOrderPhotoCaptured>(_onPhotoCaptured, transformer: droppable());
    on<WorkOrderPhotoCancelled>(_onPhotoCancelled);
    on<WorkOrderPartsConfirmed>(_onPartsConfirmed, transformer: sequential());
    on<WorkOrderPartsConfirmationDismissed>(_onPartsConfirmationDismissed);
    // 读草稿与勾选都排队执行：先读完再写，避免启动读取覆盖用户刚点的勾选。
    on<WorkOrderPartsDraftRequested>(
      _onPartsDraftRequested,
      transformer: sequential(),
    );
    on<WorkOrderPartToggled>(_onPartToggled, transformer: sequential());
    on<WorkOrderDetailHistoryRequested>(
      _onHistoryRequested,
      transformer: droppable(),
    );
  }

  final AdvanceWorkOrder _advance;
  final UploadWorkOrderMedia _uploadMedia;
  final LoadWorkOrderHistory? _loadHistory;
  final String _operatorId;
  final PartsChecklistStore? _partsChecklistStore;
  final DateTime Function() _now;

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

  Future<void> _onPartsDraftRequested(
    WorkOrderPartsDraftRequested event,
    Emitter<WorkOrderDetailState> emit,
  ) async {
    final store = _partsChecklistStore;
    final order = state.order;
    if (store == null) {
      return;
    }

    // 零件确认只在「已接单、待出发」阶段使用；其他状态（含出发成功后的
    // enRoute）或零件已被 Web 清空时，草稿不再有意义，直接清掉。
    if (order.status != WorkOrderStatus.accepted || order.parts.isEmpty) {
      await _deleteDraft(order.id);
      return;
    }

    try {
      final draft = await store.read(_operatorId, order.id);
      if (emit.isDone) return;
      // 读取期间工单可能已推进（例如用户直接出发），此时不再回填勾选。
      final currentOrder = state.order;
      if (currentOrder.status != WorkOrderStatus.accepted) return;

      // 只保留当前工单仍存在的 partId：Web 端删掉的零件自动丢弃，
      // 新增零件不在草稿里，自然保持未确认。
      final currentIds = {for (final part in currentOrder.parts) part.partId};
      final currentFingerprint = partsChecklistFingerprint(currentOrder.parts);
      final restored = draft == null
          ? const <String>{}
          : draft.confirmedPartIds.intersection(currentIds);
      final merged = Set<String>.unmodifiable(restored);

      // 磁盘草稿里若还留着已删除的 partId（或旧指纹），回写一次；
      // 否则零件被 Web 重新加回时，旧勾选会跟着复活。
      if (draft != null &&
          (draft.confirmedPartIds.length != merged.length ||
              draft.fingerprint != currentFingerprint)) {
        await _persistDraft(merged);
        if (emit.isDone) return;
      }

      if (merged.isEmpty && state.confirmedPartIds.isEmpty) {
        // 没有可恢复的勾选，保持当前 State，避免无意义的 emit。
        return;
      }
      emit(
        state.copyWith(
          confirmedPartIds: merged,
          checklistFingerprint: currentFingerprint,
        ),
      );
    } on Exception {
      // 本地存储不可用不应阻塞详情页；保持空清单，用户重新勾选即可。
    }
  }

  Future<void> _onPartToggled(
    WorkOrderPartToggled event,
    Emitter<WorkOrderDetailState> emit,
  ) async {
    final order = state.order;
    if (order.status != WorkOrderStatus.accepted ||
        !order.parts.any((part) => part.partId == event.partId)) {
      // 工单已推进或零件已被 Web 删除，本地勾选直接丢弃。
      return;
    }

    final next = Set<String>.of(state.confirmedPartIds);
    if (!next.remove(event.partId)) {
      next.add(event.partId);
    }

    final confirmed = Set<String>.unmodifiable(next);
    emit(state.copyWith(confirmedPartIds: confirmed));
    await _persistDraft(confirmed);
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
    // 稍后继续：只关闭弹窗，草稿保留。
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

      if (_isTerminal(updated.status)) {
        await _deleteDraft(updated.id);
        if (emit.isDone) return;
      }

      emit(_stateForOrder(updated));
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

      // 出发成功后草稿已完成使命；完成/取消的工单也不再需要草稿。
      // 失败时走 catch 分支，草稿保留，工程师可以稍后继续。
      if (action == WorkOrderAction.depart || _isTerminal(updated.status)) {
        await _deleteDraft(updated.id);
        if (emit.isDone) return;
      }

      emit(_stateForOrder(updated));
      add(const WorkOrderDetailHistoryRequested());
    } on WorkOrderException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(isSubmitting: false, failure: error.failure));
    }
  }

  /// 用服务端返回的工单重建 State，并把勾选收敛到新零件清单。
  WorkOrderDetailState _stateForOrder(WorkOrder updated) {
    final currentIds = {for (final part in updated.parts) part.partId};
    return WorkOrderDetailState(
      order: updated,
      history: state.history,
      confirmedPartIds: Set.unmodifiable(
        state.confirmedPartIds.intersection(currentIds),
      ),
      checklistFingerprint: partsChecklistFingerprint(updated.parts),
    );
  }

  static bool _isTerminal(WorkOrderStatus status) =>
      status == WorkOrderStatus.completed || status == WorkOrderStatus.cancelled;

  Future<void> _persistDraft(Set<String> confirmedPartIds) async {
    final store = _partsChecklistStore;
    final order = state.order;
    if (store == null ||
        _operatorId.isEmpty ||
        order.status != WorkOrderStatus.accepted) {
      return;
    }

    try {
      if (confirmedPartIds.isEmpty) {
        // 全部取消勾选等于没有草稿，删掉可少一条存储记录。
        await store.delete(_operatorId, order.id);
        return;
      }
      await store.save(
        PartsChecklistDraft(
          userId: _operatorId,
          orderId: order.id,
          confirmedPartIds: confirmedPartIds,
          fingerprint: partsChecklistFingerprint(order.parts),
          updatedAt: _now(),
        ),
      );
    } on Exception {
      // 写失败只影响「下次继续」，不改变本次勾选，也不打断出发流程。
    }
  }

  Future<void> _deleteDraft(String orderId) async {
    final store = _partsChecklistStore;
    if (store == null || _operatorId.isEmpty) {
      return;
    }
    try {
      await store.delete(_operatorId, orderId);
    } on Exception {
      // 删除失败最多留到 7 天 TTL，不影响已经完成的状态流转。
    }
  }
}
