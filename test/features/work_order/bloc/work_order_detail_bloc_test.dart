import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_state.dart';
import '../../../support/fake_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

void main() {
  late FakeWorkOrderRepository repository;
  late AdvanceWorkOrder advance;
  late WorkOrder pending;

  setUp(() async {
    repository = FakeWorkOrderRepository(delay: Duration.zero);
    advance = AdvanceWorkOrder(repository);
    pending = await repository.findById('1');
  });

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'should advance the order when the primary action succeeds',
    build: () => WorkOrderDetailBloc(
      order: pending,
      advanceWorkOrder: advance,
    ),
    act: (bloc) => bloc.add(
      const WorkOrderActionPressed(WorkOrderAction.accept),
    ),
    expect: () => [
      isA<WorkOrderDetailState>()
          .having((state) => state.isSubmitting, 'isSubmitting', true),
      isA<WorkOrderDetailState>().having(
        (state) => state.order.status,
        'status',
        WorkOrderStatus.accepted,
      ),
    ],
  );

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'should emit failure and keep the order when the action is illegal',
    build: () => WorkOrderDetailBloc(
      order: pending,
      advanceWorkOrder: advance,
    ),
    act: (bloc) => bloc.add(
      const WorkOrderActionPressed(WorkOrderAction.depart),
    ),
    expect: () => [
      isA<WorkOrderDetailState>()
          .having((state) => state.isSubmitting, 'isSubmitting', true),
      isA<WorkOrderDetailState>()
          .having((state) => state.order.status, 'status', WorkOrderStatus.pending)
          .having(
            (state) => state.failure?.code,
            'failure.code',
            FailureCode.illegalTransition,
          ),
    ],
  );

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'should drop duplicate actions while submitting',
    build: () => WorkOrderDetailBloc(
      order: pending,
      advanceWorkOrder: AdvanceWorkOrder(
        FakeWorkOrderRepository(
          delay: const Duration(milliseconds: 20),
        ),
      ),
    ),
    act: (bloc) => bloc
      ..add(const WorkOrderActionPressed(WorkOrderAction.accept))
      ..add(const WorkOrderActionPressed(WorkOrderAction.accept)),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      isA<WorkOrderDetailState>()
          .having((state) => state.isSubmitting, 'isSubmitting', true),
      isA<WorkOrderDetailState>().having(
        (state) => state.order.status,
        'status',
        WorkOrderStatus.accepted,
      ),
    ],
  );

  test('loads the status history into the state', () async {
    final historyRepository = _HistoryRepository([
      WorkOrderHistoryItem(
        id: 'h-1',
        fromStatus: WorkOrderStatus.pending,
        toStatus: WorkOrderStatus.accepted,
        action: 'accept',
        operatorId: 'u-1',
        operatorName: 'Mike Mai',
        createdAt: DateTime(2026, 12, 8, 10, 52),
      ),
    ]);

    final bloc = WorkOrderDetailBloc(
      order: (await repository.findById('1')),
      advanceWorkOrder: AdvanceWorkOrder(repository),
      loadHistory: LoadWorkOrderHistory(historyRepository),
    );

    bloc.add(const WorkOrderDetailHistoryRequested());
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.isHistoryLoading, isFalse);
    expect(bloc.state.history, hasLength(1));
    expect(bloc.state.history.first.action, 'accept');
    expect(bloc.state.history.first.operatorName, 'Mike Mai');

    await bloc.close();
  });
}

class _HistoryRepository extends FakeWorkOrderRepository {
  _HistoryRepository(this.items) : super(delay: Duration.zero);

  final List<WorkOrderHistoryItem> items;

  @override
  Future<List<WorkOrderHistoryItem>> loadHistory(String orderId) async => items;
}
