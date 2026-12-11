import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_photo_request.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class WorkOrderDetailState extends Equatable {
  const WorkOrderDetailState({
    required this.order,
    this.isSubmitting = false,
    this.failure,
    this.history = const [],
    this.isHistoryLoading = false,
    this.historyFailure,
    this.photoRequest,
    this.partsConfirmationRequested = false,
    this.partsConfirmedForDepart = false,
    this.confirmedPartIds = const <String>{},
    this.checklistFingerprint = '',
  });

  final WorkOrder order;
  final bool isSubmitting;
  final Failure? failure;
  final List<WorkOrderHistoryItem> history;
  final bool isHistoryLoading;
  final Failure? historyFailure;

  /// Set when the pressed action needs evidence; the UI opens the camera.
  final WorkOrderPhotoRequest? photoRequest;
  final bool partsConfirmationRequested;
  final bool partsConfirmedForDepart;

  /// 已勾选的零件；与 [order.parts] 求交后保存，工单零件被 Web 改动时自动收敛。
  final Set<String> confirmedPartIds;

  /// 当前 [order.parts] 的指纹，用于标记草稿对应哪一版清单。
  final String checklistFingerprint;

  WorkOrderDetailState copyWith({
    WorkOrder? order,
    bool? isSubmitting,
    Failure? failure,
    bool clearFailure = false,
    List<WorkOrderHistoryItem>? history,
    bool? isHistoryLoading,
    Failure? historyFailure,
    bool clearHistoryFailure = false,
    WorkOrderPhotoRequest? photoRequest,
    bool clearPhotoRequest = false,
    bool? partsConfirmationRequested,
    bool? partsConfirmedForDepart,
    Set<String>? confirmedPartIds,
    String? checklistFingerprint,
  }) {
    return WorkOrderDetailState(
      order: order ?? this.order,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : (failure ?? this.failure),
      history: history ?? this.history,
      isHistoryLoading: isHistoryLoading ?? this.isHistoryLoading,
      historyFailure: clearHistoryFailure
          ? null
          : (historyFailure ?? this.historyFailure),
      photoRequest: clearPhotoRequest
          ? null
          : (photoRequest ?? this.photoRequest),
      partsConfirmationRequested:
          partsConfirmationRequested ?? this.partsConfirmationRequested,
      partsConfirmedForDepart:
          partsConfirmedForDepart ?? this.partsConfirmedForDepart,
      confirmedPartIds: confirmedPartIds ?? this.confirmedPartIds,
      checklistFingerprint: checklistFingerprint ?? this.checklistFingerprint,
    );
  }

  @override
  List<Object?> get props => [
    order,
    isSubmitting,
    failure,
    history,
    isHistoryLoading,
    historyFailure,
    photoRequest,
    partsConfirmationRequested,
    partsConfirmedForDepart,
    // Set 默认按引用比较；排序成 List 让 Equatable 做内容比较。
    confirmedPartIds.toList()..sort(),
    checklistFingerprint,
  ];
}
