import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';

import '../../../support/fake_work_order_repository.dart';

WorkOrder _order({
  required String id,
  required String jobNo,
  WorkOrderStatus status = WorkOrderStatus.pending,
}) =>
    WorkOrder(
      id: id,
      jobNo: jobNo,
      customerName: 'Cafe de Coral',
      contactName: 'Mr. Chan',
      contactPhone: '+852 9123 4567',
      address: 'Central Plaza',
      status: status,
      priority: WorkOrderPriority.normal,
      scheduledAt: DateTime.utc(2026, 12, 8, 10, 30),
      summary: 'Printer jams',
    );

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeWorkOrderRepository repository;
  late WorkOrderListBloc bloc;

  setUp(() {
    repository = FakeWorkOrderRepository(delay: Duration.zero);
    bloc = WorkOrderListBloc(
      loadWorkOrders: LoadWorkOrders(repository),
      watchWorkOrders: WatchWorkOrders(repository),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('prepends a work_order.created push', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    final loaded = bloc.state as WorkOrderListLoaded;
    final initialCount = loaded.orders.length;

    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.created,
        order: _order(id: 'pushed', jobNo: 'WO-2026-999'),
      ),
    );
    await _flush();

    final state = bloc.state as WorkOrderListLoaded;
    expect(state.orders, hasLength(initialCount + 1));
    expect(state.orders.first.id, 'pushed');
  });

  test('replaces the row on work_order.updated', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    final before = (bloc.state as WorkOrderListLoaded).orders.first;
    final countBefore = (bloc.state as WorkOrderListLoaded).orders.length;
    expect(before.status, WorkOrderStatus.pending);

    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.updated,
        order: before.copyWith(status: WorkOrderStatus.accepted),
      ),
    );
    await _flush();

    final state = bloc.state as WorkOrderListLoaded;
    final updated = state.orders.firstWhere((order) => order.id == before.id);
    expect(updated.status, WorkOrderStatus.accepted);
    expect(state.orders, hasLength(countBefore));
  });

  test('ignores pushes that arrive before the list is loaded', () async {
    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.created,
        order: _order(id: 'early', jobNo: 'WO-2026-998'),
      ),
    );
    await _flush();

    expect(bloc.state, isA<WorkOrderListInitial>());
  });

  test('does not duplicate an order pushed twice', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    final event = WorkOrderEvent(
      type: WorkOrderEventType.created,
      order: _order(id: 'dup', jobNo: 'WO-2026-997'),
    );
    repository.emitEvent(event);
    repository.emitEvent(event);
    await _flush();

    final state = bloc.state as WorkOrderListLoaded;
    expect(state.orders.where((order) => order.id == 'dup'), hasLength(1));
  });

  test('exposes created pushes so the UI can notify the user', () async {
    final created = <WorkOrder>[];
    final sub = bloc.createdOrders.listen(created.add);

    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.created,
        order: _order(id: 'notify', jobNo: 'WO-2026-996'),
      ),
    );
    await _flush();

    expect(created.map((order) => order.jobNo), ['WO-2026-996']);

    await sub.cancel();
  });
}
