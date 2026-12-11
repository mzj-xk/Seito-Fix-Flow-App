import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/work_order_sorter.dart';

WorkOrder _order({
  required String id,
  WorkOrderStatus status = WorkOrderStatus.accepted,
  WorkOrderPriority priority = WorkOrderPriority.normal,
  required DateTime scheduledAt,
  DateTime? createdAt,
}) => WorkOrder(
  id: id,
  jobNo: 'WO-$id',
  customerName: 'Customer $id',
  contactName: 'Contact',
  contactPhone: '+852 9000 0000',
  address: 'Address',
  status: status,
  priority: priority,
  scheduledAt: scheduledAt,
  summary: 'Summary',
  createdAt: createdAt,
);

List<String> _ids(List<WorkOrder> orders) =>
    orders.map((order) => order.id).toList();

void main() {
  test('sorts open orders by scheduled day, earliest first', () {
    final orders = [
      _order(
        id: 'future',
        scheduledAt: DateTime(2026, 12, 14, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'pending-later',
        status: WorkOrderStatus.pending,
        scheduledAt: DateTime(2026, 12, 13, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'today',
        status: WorkOrderStatus.enRoute,
        scheduledAt: DateTime(2026, 12, 12, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
    ];

    expect(_ids(sortWorkOrders(orders)), ['today', 'pending-later', 'future']);
  });

  test('puts urgent orders first within the same day', () {
    final orders = [
      _order(
        id: 'normal-early',
        scheduledAt: DateTime(2026, 12, 12, 10),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'urgent-late',
        priority: WorkOrderPriority.urgent,
        scheduledAt: DateTime(2026, 12, 12, 16),
        createdAt: DateTime(2026, 12, 1),
      ),
    ];

    expect(_ids(sortWorkOrders(orders)), ['urgent-late', 'normal-early']);
  });

  test('uses scheduled time when day and priority tie', () {
    final orders = [
      _order(
        id: 'late',
        scheduledAt: DateTime(2026, 12, 12, 16),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'early',
        scheduledAt: DateTime(2026, 12, 12, 10),
        createdAt: DateTime(2026, 12, 1),
      ),
    ];

    expect(_ids(sortWorkOrders(orders)), ['early', 'late']);
  });

  test('prefers committed work over pending at the same slot', () {
    final orders = [
      _order(
        id: 'pending',
        status: WorkOrderStatus.pending,
        scheduledAt: DateTime(2026, 12, 12, 10),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'accepted',
        scheduledAt: DateTime(2026, 12, 12, 10),
        createdAt: DateTime(2026, 12, 2),
      ),
    ];

    expect(_ids(sortWorkOrders(orders)), ['accepted', 'pending']);
  });

  test('puts completed after open orders and most recent first', () {
    final orders = [
      _order(
        id: 'completed-old',
        status: WorkOrderStatus.completed,
        scheduledAt: DateTime(2026, 12, 10, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'open',
        scheduledAt: DateTime(2026, 12, 15, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'completed-new',
        status: WorkOrderStatus.completed,
        scheduledAt: DateTime(2026, 12, 12, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
    ];

    expect(_ids(sortWorkOrders(orders)), [
      'open',
      'completed-new',
      'completed-old',
    ]);
  });

  test('puts cancelled orders last', () {
    final orders = [
      _order(
        id: 'cancelled',
        status: WorkOrderStatus.cancelled,
        scheduledAt: DateTime(2026, 12, 20, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'completed',
        status: WorkOrderStatus.completed,
        scheduledAt: DateTime(2026, 12, 1, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'open',
        scheduledAt: DateTime(2026, 12, 18, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
    ];

    expect(_ids(sortWorkOrders(orders)), ['open', 'completed', 'cancelled']);
  });

  test('pins new arrivals ahead of the calendar', () {
    final orders = [
      _order(
        id: 'today',
        scheduledAt: DateTime(2026, 12, 12, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'pushed',
        status: WorkOrderStatus.pending,
        scheduledAt: DateTime(2026, 12, 20, 9),
        createdAt: DateTime(2026, 12, 12, 11),
      ),
    ];

    expect(_ids(sortWorkOrders(orders)), ['today', 'pushed']);
    expect(
      _ids(sortWorkOrders(orders, pinnedIds: {'pushed'})),
      ['pushed', 'today'],
    );
  });

  test('orders pinned arrivals newest first', () {
    final orders = [
      _order(
        id: 'older',
        status: WorkOrderStatus.pending,
        scheduledAt: DateTime(2026, 12, 20, 9),
        createdAt: DateTime(2026, 12, 12, 10),
      ),
      _order(
        id: 'newer',
        status: WorkOrderStatus.pending,
        scheduledAt: DateTime(2026, 12, 21, 9),
        createdAt: DateTime(2026, 12, 12, 11),
      ),
    ];

    expect(
      _ids(sortWorkOrders(orders, pinnedIds: {'older', 'newer'})),
      ['newer', 'older'],
    );
  });

  test('ignores pinned ids for closed orders', () {
    final orders = [
      _order(
        id: 'done',
        status: WorkOrderStatus.completed,
        scheduledAt: DateTime(2026, 12, 12, 9),
        createdAt: DateTime(2026, 12, 12, 10),
      ),
      _order(
        id: 'open',
        scheduledAt: DateTime(2026, 12, 20, 9),
        createdAt: DateTime(2026, 12, 1),
      ),
    ];

    expect(
      _ids(sortWorkOrders(orders, pinnedIds: {'done'})),
      ['open', 'done'],
    );
  });

  test('is deterministic when every visible key ties', () {
    final a = _order(
      id: 'a',
      scheduledAt: DateTime(2026, 12, 12, 10),
      createdAt: DateTime(2026, 12, 1, 8),
    );
    final b = _order(
      id: 'b',
      scheduledAt: DateTime(2026, 12, 12, 10),
      createdAt: DateTime(2026, 12, 1, 8),
    );

    expect(_ids(sortWorkOrders([b, a])), ['a', 'b']);
    expect(_ids(sortWorkOrders([a, b])), ['a', 'b']);
  });

  test('does not mutate the input list', () {
    final orders = [
      _order(
        id: 'late',
        scheduledAt: DateTime(2026, 12, 12, 16),
        createdAt: DateTime(2026, 12, 1),
      ),
      _order(
        id: 'early',
        scheduledAt: DateTime(2026, 12, 12, 10),
        createdAt: DateTime(2026, 12, 1),
      ),
    ];

    sortWorkOrders(orders);

    expect(_ids(orders), ['late', 'early']);
  });
}
