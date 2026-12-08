// =============================================================================
// MOCK DATA — 测试专用假实现（生产代码已接入 HttpWorkOrderRepository）。
// 数据仅用于 UI 联调，不代表真实客户/地址；状态变更保存在内存中。
// =============================================================================

import 'dart:async';
import 'dart:typed_data';

import 'package:seito_fix_flow/features/work_order/domain/entities/media_asset.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_state_machine.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

/// MOCK：返回固定的 8 条演示工单，状态变更写回内存。
class FakeWorkOrderRepository implements WorkOrderRepository {
  FakeWorkOrderRepository({
    this.delay = const Duration(milliseconds: 600),
  }) : _orders = _seed();

  final Duration delay;
  final List<WorkOrder> _orders;
  final List<MediaAsset> uploadedMedia = [];
  final StreamController<WorkOrderEvent> _events =
      StreamController<WorkOrderEvent>.broadcast();

  /// Test hook: push a realtime event into the bloc.
  void emitEvent(WorkOrderEvent event) => _events.add(event);

  @override
  Stream<WorkOrderEvent> watchChanges() => _events.stream;

  /// 测试默认返回空时间线；需要断言时在子类里覆盖。
  @override
  Future<List<WorkOrderHistoryItem>> loadHistory(String orderId) async => const [];

  @override
  Future<List<WorkOrder>> loadWorkOrders() async {
    await _wait();
    return List.unmodifiable(_orders);
  }

  @override
  Future<WorkOrder> findById(String orderId) async {
    await _wait();
    return _find(orderId);
  }

  @override
  Future<WorkOrder> updateStatus({
    required String orderId,
    required WorkOrderAction action,
  }) async {
    await _wait();
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }

    final current = _orders[index];
    if (!WorkOrderStateMachine.can(current.status, action)) {
      throw const WorkOrderException(Failure(FailureCode.illegalTransition));
    }

    final updated = current.copyWith(
      status: WorkOrderStateMachine.next(current.status, action),
    );
    _orders[index] = updated;
    return updated;
  }

  @override
  Future<MediaAsset> uploadMedia({
    required String orderId,
    required MediaScene scene,
    required Uint8List bytes,
    required DateTime capturedAt,
    String mimeType = 'image/png',
  }) async {
    await _wait();
    final asset = MediaAsset(
      id: 'media-${uploadedMedia.length + 1}',
      workOrderId: orderId,
      scene: scene,
      url: '/api/static/media/test-${scene.name}.png',
      capturedAt: capturedAt,
    );
    uploadedMedia.add(asset);
    return asset;
  }

  Future<void> _wait() => delay == Duration.zero
      ? Future<void>.value()
      : Future<void>.delayed(delay);

  WorkOrder _find(String orderId) {
    for (final order in _orders) {
      if (order.id == orderId) return order;
    }
    throw const WorkOrderException(Failure(FailureCode.unknown));
  }

  static List<WorkOrder> _seed() {
    final now = DateTime.now();

    return [
      WorkOrder(
        id: '1',
        jobNo: 'WO-2026-001',
        customerName: 'Cafe de Coral (Central)',
        contactName: 'Mr. Chan',
        contactPhone: '+852 9123 4567',
        address: 'Shop 101, 1/F, Central Plaza, 18 Harbour Road, Wan Chai',
        status: WorkOrderStatus.pending,
        priority: WorkOrderPriority.urgent,
        scheduledAt: now.add(const Duration(hours: 1)),
        summary: 'Receipt printer keeps jamming.',
      ),
      WorkOrder(
        id: '2',
        jobNo: 'WO-2026-002',
        customerName: "Maxim's Palace (Tsim Sha Tsui)",
        contactName: 'Ms. Lee',
        contactPhone: '+852 9234 5678',
        address: '3/F, Silvercord, 30 Canton Road, Tsim Sha Tsui',
        status: WorkOrderStatus.pending,
        priority: WorkOrderPriority.normal,
        scheduledAt: now.add(const Duration(hours: 3)),
        summary: 'POS terminal cannot connect to the network.',
      ),
      WorkOrder(
        id: '3',
        jobNo: 'WO-2026-003',
        customerName: 'Starbucks (Causeway Bay)',
        contactName: 'Mr. Wong',
        contactPhone: '+852 9345 6789',
        address: 'Shop G01, Fashion Walk, 11 Great George Street',
        status: WorkOrderStatus.accepted,
        priority: WorkOrderPriority.normal,
        scheduledAt: now.add(const Duration(hours: 2)),
        summary: 'Card reader fails on contactless payment.',
      ),
      WorkOrder(
        id: '4',
        jobNo: 'WO-2026-004',
        customerName: 'Watsons (Sha Tin)',
        contactName: 'Ms. Cheung',
        contactPhone: '+852 9456 7890',
        address: 'Shop 320, New Town Plaza Phase 1, Sha Tin',
        status: WorkOrderStatus.enRoute,
        priority: WorkOrderPriority.normal,
        scheduledAt: now.add(const Duration(minutes: 30)),
        summary: 'Kitchen printer prints garbled text.',
      ),
      WorkOrder(
        id: '5',
        jobNo: 'WO-2026-005',
        customerName: 'Wellcome (Tsuen Wan)',
        contactName: 'Mr. Lam',
        contactPhone: '+852 9567 8901',
        address: 'Shop B12, Citywalk, 18 Yeung Uk Road, Tsuen Wan',
        status: WorkOrderStatus.repairing,
        priority: WorkOrderPriority.urgent,
        scheduledAt: now.subtract(const Duration(minutes: 20)),
        summary: 'Octopus module not responding.',
      ),
      WorkOrder(
        id: '6',
        jobNo: 'WO-2026-006',
        customerName: '7-Eleven (Wan Chai)',
        contactName: 'Ms. Ho',
        contactPhone: '+852 9678 9012',
        address: 'Shop A, 99 Hennessy Road, Wan Chai',
        status: WorkOrderStatus.onSite,
        priority: WorkOrderPriority.normal,
        scheduledAt: now.subtract(const Duration(minutes: 5)),
        summary: 'Cash drawer will not open.',
      ),
      WorkOrder(
        id: '7',
        jobNo: 'WO-2026-007',
        customerName: 'ParknShop (Tseung Kwan O)',
        contactName: 'Mr. Ng',
        contactPhone: '+852 9789 0123',
        address: 'Shop 201, East Point City, 8 Chung Wa Road',
        status: WorkOrderStatus.awaitingCustomerConfirm,
        priority: WorkOrderPriority.normal,
        scheduledAt: now.subtract(const Duration(hours: 1)),
        summary: 'Screen flickering after replacement.',
      ),
      WorkOrder(
        id: '8',
        jobNo: 'WO-2026-008',
        customerName: "McDonald's (Mong Kok)",
        contactName: 'Ms. Tam',
        contactPhone: '+852 9890 1234',
        address: 'Shop 1, 8 Argyle Street, Mong Kok',
        status: WorkOrderStatus.completed,
        priority: WorkOrderPriority.normal,
        scheduledAt: now.subtract(const Duration(hours: 3)),
        summary: 'Printer paper sensor replaced.',
      ),
    ];
  }
}
