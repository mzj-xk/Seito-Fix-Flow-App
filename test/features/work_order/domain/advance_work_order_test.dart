import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/data/repositories/fake_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

void main() {
  late FakeWorkOrderRepository repository;
  late AdvanceWorkOrder advance;

  setUp(() {
    repository = FakeWorkOrderRepository(delay: Duration.zero);
    advance = AdvanceWorkOrder(repository);
  });

  test('advances a pending order to accepted and persists it', () async {
    final updated = await advance(
      orderId: '1',
      action: WorkOrderAction.accept,
    );

    expect(updated.status, WorkOrderStatus.accepted);
    expect(
      (await repository.findById('1')).status,
      WorkOrderStatus.accepted,
    );
  });

  test('rejects an action that is not allowed from the current status', () async {
    await expectLater(
      advance(orderId: '1', action: WorkOrderAction.depart),
      throwsA(
        isA<WorkOrderException>().having(
          (error) => error.failure.code,
          'failure.code',
          FailureCode.illegalTransition,
        ),
      ),
    );

    expect(
      (await repository.findById('1')).status,
      WorkOrderStatus.pending,
    );
  });
}
