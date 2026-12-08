import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';

class WorkOrderHistoryDto {
  const WorkOrderHistoryDto({
    required this.id,
    required this.fromStatus,
    required this.toStatus,
    required this.action,
    required this.operatorId,
    required this.createdAt,
    this.operatorName,
    this.remark,
  });

  factory WorkOrderHistoryDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final action = json['action'];
    final operatorId = json['operatorId'];
    final createdAt = json['createdAt'];

    if (id is! String ||
        action is! String ||
        operatorId is! String ||
        createdAt is! String) {
      throw const FormatException('Malformed history payload');
    }

    final parsedCreatedAt = DateTime.tryParse(createdAt);
    if (parsedCreatedAt == null) {
      throw FormatException('Invalid history createdAt: $createdAt');
    }

    return WorkOrderHistoryDto(
      id: id,
      fromStatus: _status(json['fromStatus']),
      toStatus: _status(json['toStatus']),
      action: action,
      operatorId: operatorId,
      operatorName: json['operatorName'] is String ? json['operatorName'] as String : null,
      remark: json['remark'] is String ? json['remark'] as String : null,
      createdAt: parsedCreatedAt.toLocal(),
    );
  }

  final String id;
  final WorkOrderStatus fromStatus;
  final WorkOrderStatus toStatus;
  final String action;
  final String operatorId;
  final String? operatorName;
  final String? remark;
  final DateTime createdAt;

  WorkOrderHistoryItem toEntity() => WorkOrderHistoryItem(
        id: id,
        fromStatus: fromStatus,
        toStatus: toStatus,
        action: action,
        operatorId: operatorId,
        operatorName: operatorName,
        remark: remark,
        createdAt: createdAt,
      );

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
        _ => throw FormatException('Unknown history status: $value'),
      };
}
