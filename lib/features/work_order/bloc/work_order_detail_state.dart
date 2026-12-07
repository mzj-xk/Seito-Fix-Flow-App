import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class WorkOrderDetailState extends Equatable {
  const WorkOrderDetailState({
    required this.order,
    this.isSubmitting = false,
    this.failure,
  });

  final WorkOrder order;
  final bool isSubmitting;
  final Failure? failure;

  WorkOrderDetailState copyWith({
    WorkOrder? order,
    bool? isSubmitting,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return WorkOrderDetailState(
      order: order ?? this.order,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [order, isSubmitting, failure];
}
