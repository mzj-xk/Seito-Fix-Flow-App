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
  String? assigneeId,
  DateTime? scheduledAt,
}) => WorkOrder(
  id: id,
  jobNo: jobNo,
  customerName: 'Cafe de Coral',
  contactName: 'Mr. Chan',
  contactPhone: '+852 9123 4567',
  address: 'Central Plaza',
  status: status,
  priority: WorkOrderPriority.normal,
  scheduledAt: scheduledAt ?? DateTime.utc(2026, 12, 8, 10, 30),
  summary: 'Printer jams',
  assigneeId: assigneeId,
  assigneeEmployeeCode: assigneeId == null ? null : '0088001',
  assigneeName: assigneeId == null ? null : 'Mike Mai',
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
      currentUserId: 'u-1',
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('prepends a work_order.created push', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    final loaded = bloc.state as WorkOrderListSuccess;
    final initialCount = loaded.orders.length;

    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.created,
        order: _order(id: 'pushed', jobNo: 'WO-2026-999'),
      ),
    );
    await _flush();

    final state = bloc.state as WorkOrderListSuccess;
    expect(state.orders, hasLength(initialCount + 1));
    expect(state.orders.any((order) => order.id == 'pushed'), isTrue);
    expect(state.orders.first.id, 'pushed');
  });

  test('keeps a new order on top even when scheduled later', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.created,
        order: _order(
          id: 'pushed',
          jobNo: 'WO-2026-999',
          scheduledAt: DateTime.utc(2026, 12, 20, 9),
        ),
      ),
    );
    await _flush();

    final state = bloc.state as WorkOrderListSuccess;
    expect(state.orders.first.id, 'pushed');
  });

  test('returns a new order to the calendar after it is accepted', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.created,
        order: _order(
          id: 'pushed',
          jobNo: 'WO-2026-999',
          scheduledAt: DateTime.utc(2026, 12, 20, 9),
        ),
      ),
    );
    await _flush();
    expect((bloc.state as WorkOrderListSuccess).orders.first.id, 'pushed');

    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.updated,
        order: _order(
          id: 'pushed',
          jobNo: 'WO-2026-999',
          status: WorkOrderStatus.accepted,
          scheduledAt: DateTime.utc(2026, 12, 20, 9),
        ),
      ),
    );
    await _flush();

    final state = bloc.state as WorkOrderListSuccess;
    expect(state.orders.first.id, isNot('pushed'));
    expect(state.orders.where((order) => order.id == 'pushed'), hasLength(1));
  });

  test('replaces the row on work_order.updated', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    final before = (bloc.state as WorkOrderListSuccess).orders.firstWhere(
      (order) => order.status == WorkOrderStatus.pending,
    );
    final countBefore = (bloc.state as WorkOrderListSuccess).orders.length;
    expect(before.status, WorkOrderStatus.pending);

    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.updated,
        order: before.copyWith(status: WorkOrderStatus.accepted),
      ),
    );
    await _flush();

    final state = bloc.state as WorkOrderListSuccess;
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

    final state = bloc.state as WorkOrderListSuccess;
    expect(state.orders.where((order) => order.id == 'dup'), hasLength(1));
  });

  test('puts a created push notice into state', () async {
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

    final notice = (bloc.state as WorkOrderListSuccess).notice;
    expect(notice?.type, WorkOrderListNoticeType.created);
    expect(notice?.order.jobNo, 'WO-2026-996');
  });
  test('puts an assigned notice when an updated order becomes mine', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    final before = (bloc.state as WorkOrderListSuccess).orders.firstWhere(
      (order) => order.status == WorkOrderStatus.pending,
    );
    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.updated,
        order: _order(
          id: before.id,
          jobNo: before.jobNo,
          status: WorkOrderStatus.accepted,
          assigneeId: 'u-1',
        ),
      ),
    );
    await _flush();

    final notice = (bloc.state as WorkOrderListSuccess).notice;
    expect(notice?.type, WorkOrderListNoticeType.assigned);
    expect(notice?.order.id, before.id);
  });

  test(
    'inserts and notifies when an unknown order is reassigned to me',
    () async {
      bloc.add(const WorkOrderListStarted());
      await _flush();
      await _flush();

      repository.emitEvent(
        WorkOrderEvent(
          type: WorkOrderEventType.updated,
          order: _order(
            id: 'reassigned',
            jobNo: 'WO-2026-995',
            status: WorkOrderStatus.accepted,
            assigneeId: 'u-1',
          ),
        ),
      );
      await _flush();

      final state = bloc.state as WorkOrderListSuccess;
      expect(state.orders.any((order) => order.id == 'reassigned'), isTrue);
      expect(state.notice?.type, WorkOrderListNoticeType.assigned);
      expect(state.notice?.order.id, 'reassigned');
    },
  );

  test('removes an order reassigned to another engineer', () async {
    bloc.add(const WorkOrderListStarted());
    await _flush();
    await _flush();

    final before = (bloc.state as WorkOrderListSuccess).orders.first;
    repository.emitEvent(
      WorkOrderEvent(
        type: WorkOrderEventType.updated,
        order: _order(id: before.id, jobNo: before.jobNo, assigneeId: 'u-2'),
      ),
    );
    await _flush();

    final state = bloc.state as WorkOrderListSuccess;
    expect(state.orders.any((order) => order.id == before.id), isFalse);
  });
}
