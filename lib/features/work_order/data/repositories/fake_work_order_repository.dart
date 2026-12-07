// =============================================================================
// MOCK DATA — 演示用假实现，接入真实接口时替换为 HttpWorkOrderRepository。
// 数据仅用于 UI 联调，不代表真实客户/地址。
// =============================================================================

import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';

/// MOCK：返回固定的 8 条演示工单。
class FakeWorkOrderRepository implements WorkOrderRepository {
  const FakeWorkOrderRepository({
    this.delay = const Duration(milliseconds: 600),
  });

  final Duration delay;

  @override
  Future<List<WorkOrder>> loadWorkOrders() async {
    await Future<void>.delayed(delay);
    final now = DateTime.now();

    return [
      WorkOrder(
        id: '1',
        jobNo: 'WO-2026-001',
        customerName: 'Cafe de Coral (Central)',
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
        address: 'Shop A, 99 Hennessy Road, Wan Chai',
        status: WorkOrderStatus.waitingParts,
        priority: WorkOrderPriority.normal,
        scheduledAt: now.add(const Duration(hours: 4)),
        summary: 'Cash drawer will not open.',
      ),
      WorkOrder(
        id: '7',
        jobNo: 'WO-2026-007',
        customerName: 'ParknShop (Tseung Kwan O)',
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
        address: 'Shop 1, 8 Argyle Street, Mong Kok',
        status: WorkOrderStatus.completed,
        priority: WorkOrderPriority.normal,
        scheduledAt: now.subtract(const Duration(hours: 3)),
        summary: 'Printer paper sensor replaced.',
      ),
    ];
  }
}
