import 'package:seito_fix_flow/features/work_order/data/dto/work_order_part_dto.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_part.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';

/// Backend work order payload (camelCase, ISO 8601 UTC timestamps).
class WorkOrderDto {
  const WorkOrderDto({
    required this.id,
    required this.jobNo,
    required this.customerName,
    required this.contactName,
    required this.contactPhone,
    required this.address,
    required this.status,
    required this.serviceType,
    required this.priority,
    required this.scheduledAt,
    required this.summary,
    this.createdAt,
    this.assigneeId,
    this.assigneeEmployeeCode,
    this.assigneeName,
    this.parts = const [],
    this.estimatedPartsTotalHkd = 0,
    this.estimatedPartsTotalCny = 0,
  });

  factory WorkOrderDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final jobNo = json['jobNo'];
    final customerName = json['customerName'];
    final scheduledAt = json['scheduledAt'];

    if (id is! String ||
        jobNo is! String ||
        customerName is! String ||
        scheduledAt is! String) {
      throw const FormatException('Malformed work order payload');
    }

    final parsedScheduledAt = DateTime.tryParse(scheduledAt);
    final rawCreatedAt = json['createdAt'];
    final parsedCreatedAt = rawCreatedAt is String
        ? DateTime.tryParse(rawCreatedAt)?.toLocal()
        : null;
    if (parsedScheduledAt == null) {
      throw FormatException('Invalid scheduledAt: $scheduledAt');
    }

    return WorkOrderDto(
      id: id,
      jobNo: jobNo,
      customerName: customerName,
      contactName: _string(json['contactName']),
      contactPhone: _string(json['contactPhone']),
      address: _string(json['address']),
      status: _status(json['status']),
      serviceType: _serviceType(json['serviceType']),
      priority: _priority(json['priority']),
      scheduledAt: parsedScheduledAt.toLocal(),
      summary: _string(json['summary']),
      createdAt: parsedCreatedAt,
      assigneeId: json['assigneeId'] is String
          ? json['assigneeId'] as String
          : null,
      assigneeEmployeeCode: json['assigneeEmployeeCode'] is String
          ? json['assigneeEmployeeCode'] as String
          : null,
      assigneeName: json['assigneeName'] is String
          ? json['assigneeName'] as String
          : null,
      parts:
          (json['parts'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map((item) => WorkOrderPartDto.fromJson(item).toEntity())
              .toList(growable: false) ??
          const [],
      estimatedPartsTotalHkd:
          (json['estimatedPartsTotalHkd'] as num?)?.toDouble() ?? 0,
      estimatedPartsTotalCny:
          (json['estimatedPartsTotalCny'] as num?)?.toDouble() ?? 0,
    );
  }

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
  final List<WorkOrderPart> parts;
  final double estimatedPartsTotalHkd;
  final double estimatedPartsTotalCny;

  WorkOrder toEntity() => WorkOrder(
    id: id,
    jobNo: jobNo,
    customerName: customerName,
    contactName: contactName,
    contactPhone: contactPhone,
    address: address,
    status: status,
    serviceType: serviceType,
    priority: priority,
    scheduledAt: scheduledAt,
    summary: summary,
    createdAt: createdAt,
    assigneeId: assigneeId,
    assigneeEmployeeCode: assigneeEmployeeCode,
    assigneeName: assigneeName,
    parts: parts,
    estimatedPartsTotalHkd: estimatedPartsTotalHkd,
    estimatedPartsTotalCny: estimatedPartsTotalCny,
  );

  static String _string(Object? value) => value is String ? value : '';

  static WorkOrderStatus _status(Object? value) => switch (value) {
    'pending' => WorkOrderStatus.pending,
    'accepted' => WorkOrderStatus.accepted,
    'enRoute' => WorkOrderStatus.enRoute,
    'onSite' => WorkOrderStatus.onSite,
    'repairing' => WorkOrderStatus.repairing,
    'waitingParts' => WorkOrderStatus.waitingParts,
    'awaitingCustomerConfirm' => WorkOrderStatus.awaitingCustomerConfirm,
    'completed' => WorkOrderStatus.completed,
    'cancelled' => WorkOrderStatus.cancelled,
    _ => throw FormatException('Unknown work order status: $value'),
  };

  static WorkOrderServiceType _serviceType(Object? value) => switch (value) {
    'remote' => WorkOrderServiceType.remote,
    'onSite' => WorkOrderServiceType.onSite,
    _ => WorkOrderServiceType.onSite,
  };

  static WorkOrderPriority _priority(Object? value) => switch (value) {
    'urgent' => WorkOrderPriority.urgent,
    'normal' => WorkOrderPriority.normal,
    _ => throw FormatException('Unknown work order priority: $value'),
  };
}
