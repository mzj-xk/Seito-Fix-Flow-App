import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class WorkOrderDetailState extends Equatable {
  const WorkOrderDetailState({
    required this.order,
    this.isSubmitting = false,
    this.failure,
    this.history = const [],
    this.isHistoryLoading = false,
    this.historyFailure,
  });

  final WorkOrder order;
  final bool isSubmitting;
  final Failure? failure;
  final List<WorkOrderHistoryItem> history;
  final bool isHistoryLoading;
  final Failure? historyFailure;

  WorkOrderDetailState copyWith({
    WorkOrder? order,
    bool? isSubmitting,
    Failure? failure,
    bool clearFailure = false,
    List<WorkOrderHistoryItem>? history,
    bool? isHistoryLoading,
    Failure? historyFailure,
    bool clearHistoryFailure = false,
  }) {
    return WorkOrderDetailState(
      order: order ?? this.order,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : (failure ?? this.failure),
      history: history ?? this.history,
      isHistoryLoading: isHistoryLoading ?? this.isHistoryLoading,
      historyFailure:
          clearHistoryFailure ? null : (historyFailure ?? this.historyFailure),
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
      ];
}
