import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_state_machine.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class AdvanceWorkOrder {
  const AdvanceWorkOrder(this._repository);

  final WorkOrderRepository _repository;

  Future<WorkOrder> call({
    required String orderId,
    required WorkOrderAction action,
  }) async {
    try {
      final order = await _repository.findById(orderId);
      if (!WorkOrderStateMachine.can(order.status, action)) {
        throw const WorkOrderException(
          Failure(FailureCode.illegalTransition),
        );
      }

      // Server re-validates the transition and appends the audit row.
      return await _repository.updateStatus(
        orderId: orderId,
        action: action,
      );
    } on WorkOrderException {
      rethrow;
    } catch (_) {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }
}
