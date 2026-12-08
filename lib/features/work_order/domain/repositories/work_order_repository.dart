import 'dart:typed_data';

import 'package:seito_fix_flow/features/work_order/domain/entities/media_asset.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';

abstract interface class WorkOrderRepository {
  Future<List<WorkOrder>> loadWorkOrders();

  Future<WorkOrder> findById(String orderId);

  /// Audited status transitions, oldest first.
  Future<List<WorkOrderHistoryItem>> loadHistory(String orderId);

  /// Push channel (`/ws`): new / updated work orders from the backend.
  Stream<WorkOrderEvent> watchChanges();

  /// Applies a state-machine action; the server validates and audits it.
  Future<WorkOrder> updateStatus({
    required String orderId,
    required WorkOrderAction action,
  });

  /// Uploads one evidence photo; identical bytes are deduped server-side.
  Future<MediaAsset> uploadMedia({
    required String orderId,
    required MediaScene scene,
    required Uint8List bytes,
    required DateTime capturedAt,
    String mimeType = 'image/png',
  });
}
