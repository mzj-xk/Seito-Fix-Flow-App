import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/work_order_history_duration.dart';

WorkOrderHistoryItem _item({
  required String id,
  required DateTime createdAt,
  WorkOrderStatus from = WorkOrderStatus.pending,
  WorkOrderStatus to = WorkOrderStatus.accepted,
}) =>
    WorkOrderHistoryItem(
      id: id,
      fromStatus: from,
      toStatus: to,
      action: 'accept',
      operatorId: 'u-1',
      createdAt: createdAt,
    );

void main() {
  test('first transition uses work order creation time', () {
    final first = _item(id: 'h1', createdAt: DateTime.utc(2026, 12, 1, 10));
    expect(
      workOrderHistoryDuration(
        item: first,
        history: [first],
        createdAt: DateTime.utc(2026, 12, 1, 9),
      ),
      const Duration(hours: 1),
    );
  });

  test('later transitions use the previous audit time', () {
    final first = _item(id: 'h1', createdAt: DateTime.utc(2026, 12, 1, 10));
    final second = _item(
      id: 'h2',
      createdAt: DateTime.utc(2026, 12, 1, 10, 30),
      from: WorkOrderStatus.accepted,
      to: WorkOrderStatus.enRoute,
    );
    expect(
      workOrderHistoryDuration(
        item: second,
        history: [first, second],
        createdAt: DateTime.utc(2026, 12, 1, 9),
      ),
      const Duration(minutes: 30),
    );
  });

  test('negative timestamps clamp to zero', () {
    final first = _item(id: 'h1', createdAt: DateTime.utc(2026, 12, 1, 10));
    expect(
      workOrderHistoryDuration(
        item: first,
        history: [first],
        createdAt: DateTime.utc(2026, 12, 1, 11),
      ),
      Duration.zero,
    );
  });

  test('returns null when the first transition has no creation time', () {
    final first = _item(id: 'h1', createdAt: DateTime.utc(2026, 12, 1, 10));
    expect(
      workOrderHistoryDuration(item: first, history: [first], createdAt: null),
      isNull,
    );
  });
}
