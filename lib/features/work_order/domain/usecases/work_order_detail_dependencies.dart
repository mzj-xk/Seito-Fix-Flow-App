import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/parts_checklist_store.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/upload_work_order_media.dart';

/// Dependencies the detail page needs, assembled once in `app/di.dart`.
class WorkOrderDetailDependencies {
  const WorkOrderDetailDependencies({
    required this.advanceWorkOrder,
    required this.uploadWorkOrderMedia,
    required this.loadWorkOrderHistory,
    this.partsChecklistStore,
  });

  final AdvanceWorkOrder advanceWorkOrder;
  final UploadWorkOrderMedia uploadWorkOrderMedia;
  final LoadWorkOrderHistory loadWorkOrderHistory;
  final PartsChecklistStore? partsChecklistStore;
}
