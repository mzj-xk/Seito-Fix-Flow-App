import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_state_machine.dart';

void main() {
  test('covers every status in the transition table', () {
    for (final status in WorkOrderStatus.values) {
      expect(
        WorkOrderStateMachine.transitions.containsKey(status),
        isTrue,
        reason: '$status is missing from the transition table',
      );
    }
  });

  test('every (status, action) pair has a deterministic result', () {
    for (final status in WorkOrderStatus.values) {
      for (final action in WorkOrderAction.values) {
        final can = WorkOrderStateMachine.can(status, action);
        if (can) {
          expect(
            () => WorkOrderStateMachine.next(status, action),
            returnsNormally,
          );
        } else {
          expect(
            () => WorkOrderStateMachine.next(status, action),
            throwsA(isA<IllegalWorkOrderTransition>()),
          );
        }
      }
    }
  });

  test('terminal statuses have no outgoing actions', () {
    expect(
      WorkOrderStateMachine.actionsFrom(WorkOrderStatus.completed),
      isEmpty,
    );
    expect(
      WorkOrderStateMachine.actionsFrom(WorkOrderStatus.cancelled),
      isEmpty,
    );
  });

  test('main flow advances through onSite', () {
    expect(
      WorkOrderStateMachine.next(
        WorkOrderStatus.pending,
        WorkOrderAction.accept,
      ),
      WorkOrderStatus.accepted,
    );
    expect(
      WorkOrderStateMachine.next(
        WorkOrderStatus.accepted,
        WorkOrderAction.depart,
      ),
      WorkOrderStatus.enRoute,
    );
    expect(
      WorkOrderStateMachine.next(
        WorkOrderStatus.enRoute,
        WorkOrderAction.arrive,
      ),
      WorkOrderStatus.onSite,
    );
    expect(
      WorkOrderStateMachine.next(
        WorkOrderStatus.onSite,
        WorkOrderAction.startRepair,
      ),
      WorkOrderStatus.repairing,
    );
    expect(
      WorkOrderStateMachine.next(
        WorkOrderStatus.repairing,
        WorkOrderAction.submitForConfirm,
      ),
      WorkOrderStatus.awaitingCustomerConfirm,
    );
    expect(
      WorkOrderStateMachine.next(
        WorkOrderStatus.awaitingCustomerConfirm,
        WorkOrderAction.customerConfirm,
      ),
      WorkOrderStatus.completed,
    );
  });

  test('primary action follows the main flow', () {
    expect(
      WorkOrderStateMachine.primaryActionFor(WorkOrderStatus.pending),
      WorkOrderAction.accept,
    );
    expect(
      WorkOrderStateMachine.primaryActionFor(WorkOrderStatus.accepted),
      WorkOrderAction.depart,
    );
    expect(
      WorkOrderStateMachine.primaryActionFor(WorkOrderStatus.enRoute),
      WorkOrderAction.arrive,
    );
    expect(
      WorkOrderStateMachine.primaryActionFor(WorkOrderStatus.onSite),
      WorkOrderAction.startRepair,
    );
    expect(
      WorkOrderStateMachine.primaryActionFor(WorkOrderStatus.repairing),
      WorkOrderAction.submitForConfirm,
    );
    expect(
      WorkOrderStateMachine.primaryActionFor(
        WorkOrderStatus.awaitingCustomerConfirm,
      ),
      WorkOrderAction.customerConfirm,
    );
    expect(
      WorkOrderStateMachine.primaryActionFor(WorkOrderStatus.completed),
      isNull,
    );
    expect(
      WorkOrderStateMachine.primaryActionFor(WorkOrderStatus.cancelled),
      isNull,
    );
  });
}
