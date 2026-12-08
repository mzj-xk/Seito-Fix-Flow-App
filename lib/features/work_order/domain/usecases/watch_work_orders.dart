import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';

/// Thin wrapper so the Bloc depends on a usecase, not the repository directly.
class WatchWorkOrders {
  const WatchWorkOrders(this._repository);

  final WorkOrderRepository _repository;

  Stream<WorkOrderEvent> call() => _repository.watchChanges();
}
