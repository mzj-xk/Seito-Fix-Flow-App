import 'package:equatable/equatable.dart';

enum WorkOrderStatus {
  pending,
  accepted,
  enRoute,
  repairing,
  waitingParts,
  awaitingCustomerConfirm,
  completed,
  cancelled,
}

enum WorkOrderPriority { normal, urgent }

class WorkOrder extends Equatable {
  const WorkOrder({
    required this.id,
    required this.jobNo,
    required this.customerName,
    required this.address,
    required this.status,
    required this.priority,
    required this.scheduledAt,
    required this.summary,
  });

  final String id;
  final String jobNo;
  final String customerName;
  final String address;
  final WorkOrderStatus status;
  final WorkOrderPriority priority;
  final DateTime scheduledAt;
  final String summary;

  @override
  List<Object?> get props => [
        id,
        jobNo,
        customerName,
        address,
        status,
        priority,
        scheduledAt,
        summary,
      ];
}
