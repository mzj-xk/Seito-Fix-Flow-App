import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/data/realtime/work_order_socket.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';

Map<String, dynamic> _orderJson({String id = 'wo-1', String status = 'pending'}) => {
      'id': id,
      'jobNo': 'WO-2026-001',
      'customerName': 'Cafe de Coral',
      'contactName': 'Mr. Chan',
      'contactPhone': '+852 9123 4567',
      'address': 'Central Plaza',
      'status': status,
      'priority': 'urgent',
      'scheduledAt': '2026-12-08T10:30:00.000Z',
      'summary': 'Printer jams',
      'assigneeId': null,
      'createdAt': '2026-12-08T09:00:00.000Z',
      'updatedAt': '2026-12-08T09:00:00.000Z',
    };

Map<String, dynamic> _message(String event, Object? data) => {
      'event': event,
      'data': data,
      'traceId': 'trace-1',
      'timestamp': '2026-12-08T10:30:00.000Z',
    };

void main() {
  group('parseWorkOrderEvent', () {
    test('parses work_order.created', () {
      final event = parseWorkOrderEvent(
        'work_order.created',
        _message('work_order.created', _orderJson()),
      );

      expect(event, isNotNull);
      expect(event!.type, WorkOrderEventType.created);
      expect(event.order.id, 'wo-1');
      expect(event.order.status, WorkOrderStatus.pending);
    });

    test('parses work_order.updated', () {
      final event = parseWorkOrderEvent(
        'work_order.updated',
        _message('work_order.updated', _orderJson(status: 'accepted')),
      );

      expect(event!.type, WorkOrderEventType.updated);
      expect(event.order.status, WorkOrderStatus.accepted);
    });

    test('ignores unknown events', () {
      expect(parseWorkOrderEvent('work_order.deleted', _message('x', _orderJson())), isNull);
    });

    test('ignores malformed payloads instead of throwing', () {
      expect(parseWorkOrderEvent('work_order.created', null), isNull);
      expect(parseWorkOrderEvent('work_order.created', 'oops'), isNull);
      expect(parseWorkOrderEvent('work_order.created', _message('work_order.created', null)), isNull);
      expect(
        parseWorkOrderEvent(
          'work_order.created',
          _message('work_order.created', {..._orderJson(), 'status': 'teleported'}),
        ),
        isNull,
      );
      expect(
        parseWorkOrderEvent(
          'work_order.created',
          _message('work_order.created', {..._orderJson(), 'scheduledAt': 'not-a-date'}),
        ),
        isNull,
      );
    });
  });

  group('workOrderReconnectDelay', () {
    test('backs off 1s → 2s → 5s → 10s and caps', () {
      expect(workOrderReconnectDelay(0), 1000);
      expect(workOrderReconnectDelay(1), 2000);
      expect(workOrderReconnectDelay(2), 5000);
      expect(workOrderReconnectDelay(3), 10000);
      expect(workOrderReconnectDelay(9), 10000);
      expect(workOrderReconnectDelay(-1), 1000);
    });
  });
}
