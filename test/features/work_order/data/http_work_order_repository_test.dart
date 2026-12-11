import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/data/repositories/http_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

import '../../../support/fake_api.dart';

Map<String, dynamic> _orderJson({
  String id = 'wo-1',
  String status = 'pending',
  String priority = 'urgent',
}) => {
  'id': id,
  'jobNo': 'WO-2026-001',
  'customerName': 'Cafe de Coral',
  'contactName': 'Mr. Chan',
  'contactPhone': '+852 9123 4567',
  'address': 'Central Plaza',
  'status': status,
  'priority': priority,
  'scheduledAt': '2026-12-08T10:30:00.000Z',
  'summary': 'Printer jams',
  'assigneeId': null,
  'createdAt': '2026-12-08T09:00:00.000Z',
  'updatedAt': '2026-12-08T09:00:00.000Z',
};

Map<String, dynamic> _page(List<Map<String, dynamic>> items) => {
  'items': items,
  'page': 1,
  'pageSize': 100,
  'total': items.length,
};

void main() {
  test('loads work orders with the contract query', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(envelope(data: _page([_orderJson()])), 200),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    final orders = await repository.loadWorkOrders();

    expect(orders, hasLength(1));
    expect(orders.single.jobNo, 'WO-2026-001');
    expect(orders.single.status, WorkOrderStatus.pending);
    expect(orders.single.priority, WorkOrderPriority.urgent);
    expect(orders.single.scheduledAt.isUtc, isFalse, reason: '展示用本地时间');
    expect(adapter.lastRequest.path, '/work-orders');
    expect(adapter.lastRequest.queryParameters, {
      'page': 1,
      'pageSize': 100,
      'assigneeScope': 'mine_or_unassigned',
    });
  });

  test('fetches a single work order', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(envelope(data: _orderJson(id: 'wo-9')), 200),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    final order = await repository.findById('wo-9');

    expect(order.id, 'wo-9');
    expect(adapter.lastRequest.path, '/work-orders/wo-9');
  });

  test('maps 404001 to notFound', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(
        envelope(code: 404001, message: 'Work order not found'),
        404,
      ),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    await expectLater(
      repository.findById('missing'),
      throwsA(
        isA<WorkOrderException>().having(
          (e) => e.failure.code,
          'code',
          FailureCode.notFound,
        ),
      ),
    );
  });

  test('maps a local network failure to FailureCode.network', () async {
    final adapter = FakeAdapter(
      (options) async => throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    await expectLater(
      repository.loadWorkOrders(),
      throwsA(
        isA<WorkOrderException>().having(
          (e) => e.failure.code,
          'code',
          FailureCode.network,
        ),
      ),
    );
  });

  test('maps 422003 to FailureCode.photoRequired', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(
        envelope(
          code: 422003,
          message: 'Photo required',
          data: {'action': 'arrive', 'scene': 'arrive'},
        ),
        422,
      ),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    await expectLater(
      repository.updateStatus(orderId: 'wo-1', action: WorkOrderAction.arrive),
      throwsA(
        isA<WorkOrderException>().having(
          (e) => e.failure.code,
          'code',
          FailureCode.photoRequired,
        ),
      ),
    );
  });

  test('maps 5xx to FailureCode.server', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(envelope(code: 500001, message: 'boom'), 500),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    await expectLater(
      repository.loadWorkOrders(),
      throwsA(
        isA<WorkOrderException>().having(
          (e) => e.failure.code,
          'code',
          FailureCode.server,
        ),
      ),
    );
  });

  test('uploads a photo as multipart with scene and capture time', () async {
    final adapter = FakeAdapter((options) async {
      expect(options.method, 'POST');
      expect(options.path, '/work-orders/wo-1/media');
      final data = options.data;
      expect(data, isA<FormData>());
      final form = data as FormData;
      expect(form.files.single.key, 'file');
      expect(Map.fromEntries(form.fields)['scene'], 'arrive');
      expect(
        Map.fromEntries(form.fields)['capturedAt'],
        '2026-12-08T07:44:32.000Z',
      );

      return jsonResponse(
        envelope(
          code: 201000,
          message: 'Created',
          data: {
            'id': 'm-1',
            'workOrderId': 'wo-1',
            'scene': 'arrive',
            'url': '/api/static/media/m-1.png',
            'sha256': 'a' * 64,
            'mimeType': 'image/png',
            'sizeBytes': 3,
            'capturedAt': '2026-12-08T07:44:32.000Z',
            'uploadedBy': 'u-1',
            'createdAt': '2026-12-08T07:44:33.000Z',
          },
        ),
        201,
      );
    });
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    final asset = await repository.uploadMedia(
      orderId: 'wo-1',
      scene: MediaScene.arrive,
      bytes: Uint8List.fromList([1, 2, 3]),
      capturedAt: DateTime.utc(2026, 12, 8, 7, 44, 32),
    );

    expect(asset.scene, MediaScene.arrive);
    expect(asset.url, '/api/static/media/m-1.png');
  });

  test('rejects an unknown status instead of silently guessing', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(
        envelope(data: _page([_orderJson(status: 'teleported')])),
        200,
      ),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    await expectLater(
      repository.loadWorkOrders(),
      throwsA(
        isA<WorkOrderException>().having(
          (e) => e.failure.code,
          'code',
          FailureCode.unknown,
        ),
      ),
    );
  });

  test('applies an action through PATCH /work-orders/:id/status', () async {
    final adapter = FakeAdapter(
      (_) async =>
          jsonResponse(envelope(data: _orderJson(status: 'accepted')), 200),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    final updated = await repository.updateStatus(
      orderId: 'wo-1',
      action: WorkOrderAction.accept,
    );

    expect(updated.status, WorkOrderStatus.accepted);
    expect(adapter.lastRequest.method, 'PATCH');
    expect(adapter.lastRequest.path, '/work-orders/wo-1/status');
    expect(adapter.lastRequest.data, {'action': 'accept'});
  });

  test('maps 409002 to conflict so the UI can refresh', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(
        envelope(
          code: 409002,
          message: 'Action not allowed from current status',
        ),
        409,
      ),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    await expectLater(
      repository.updateStatus(orderId: 'wo-1', action: WorkOrderAction.depart),
      throwsA(
        isA<WorkOrderException>().having(
          (e) => e.failure.code,
          'code',
          FailureCode.conflict,
        ),
      ),
    );
  });

  test('loads the status history, oldest first', () async {
    final adapter = FakeAdapter(
      (_) async => jsonResponse(
        envelope(
          data: [
            {
              'id': 'h-1',
              'fromStatus': 'pending',
              'toStatus': 'accepted',
              'action': 'accept',
              'operatorId': 'u-1',
              'operatorName': 'Mike Mai',
              'remark': null,
              'createdAt': '2026-12-08T10:52:15.826Z',
            },
            {
              'id': 'h-2',
              'fromStatus': 'accepted',
              'toStatus': 'enRoute',
              'action': 'depart',
              'operatorId': 'u-1',
              'operatorName': 'Mike Mai',
              'remark': '客户要求上午到',
              'createdAt': '2026-12-08T11:00:00.000Z',
            },
          ],
        ),
        200,
      ),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    final items = await repository.loadHistory('wo-1');

    expect(items, hasLength(2));
    expect(items.first.action, 'accept');
    expect(items.first.fromStatus, WorkOrderStatus.pending);
    expect(items.first.toStatus, WorkOrderStatus.accepted);
    expect(items.first.operatorName, 'Mike Mai');
    expect(items.last.remark, '客户要求上午到');
    expect(items.first.createdAt.isUtc, isFalse);
    expect(adapter.lastRequest.path, '/work-orders/wo-1/history');
  });

  test('maps a history failure to the domain exception', () async {
    final adapter = FakeAdapter(
      (_) async =>
          jsonResponse(envelope(code: 404001, message: 'not found'), 404),
    );
    final repository = HttpWorkOrderRepository(api: fakeApiClient(adapter));

    await expectLater(
      repository.loadHistory('missing'),
      throwsA(
        isA<WorkOrderException>().having(
          (e) => e.failure.code,
          'code',
          FailureCode.notFound,
        ),
      ),
    );
  });
}
