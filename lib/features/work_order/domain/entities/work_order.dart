import 'package:equatable/equatable.dart';

enum WorkOrderStatus {
  pending,
  accepted,
  enRoute,
  onSite,
  repairing,
  waitingParts,
  awaitingCustomerConfirm,
  completed,
  cancelled,
}

enum WorkOrderPriority { normal, urgent }

/// 维修方式：remote 远程 / onSite 现场（维护 = 维修，同一行为）。
enum WorkOrderServiceType { remote, onSite }

class WorkOrder extends Equatable {
  const WorkOrder({
    required this.id,
    required this.jobNo,
    required this.customerName,
    required this.contactName,
    required this.contactPhone,
    required this.address,
    required this.status,
    this.serviceType = WorkOrderServiceType.onSite,
    required this.priority,
    required this.scheduledAt,
    required this.summary,
    this.createdAt,
    this.assigneeId,
    this.assigneeEmployeeCode,
    this.assigneeName,
  });

  final String id;
  final String jobNo;
  final String customerName;
  final String contactName;
  final String contactPhone;
  final String address;
  final WorkOrderStatus status;
  final WorkOrderServiceType serviceType;
  final WorkOrderPriority priority;
  final DateTime scheduledAt;
  final String summary;
  final DateTime? createdAt;
  final String? assigneeId;
  final String? assigneeEmployeeCode;
  final String? assigneeName;

  WorkOrder copyWith({WorkOrderStatus? status}) => WorkOrder(
    id: id,
    jobNo: jobNo,
    customerName: customerName,
    contactName: contactName,
    contactPhone: contactPhone,
    address: address,
    status: status ?? this.status,
    serviceType: serviceType,
    priority: priority,
    scheduledAt: scheduledAt,
    summary: summary,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id,
    jobNo,
    customerName,
    contactName,
    contactPhone,
    address,
    status,
    serviceType,
    priority,
    scheduledAt,
    summary,
    createdAt,
  ];
}
