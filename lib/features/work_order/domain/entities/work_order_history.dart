import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';

/// 一条已审计的状态变更（服务端 `work_order_status_changes`）。
class WorkOrderHistoryItem extends Equatable {
  const WorkOrderHistoryItem({
    required this.id,
    required this.fromStatus,
    required this.toStatus,
    required this.action,
    required this.operatorId,
    required this.createdAt,
    this.operatorName,
    this.remark,
  });

  final String id;
  final WorkOrderStatus fromStatus;
  final WorkOrderStatus toStatus;

  /// 动作名（`accept` / `depart` …）。保留原始字符串，UI 再本地化，
  /// 这样后端新增动作不会让解析失败。
  final String action;
  final String operatorId;
  final String? operatorName;
  final String? remark;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        fromStatus,
        toStatus,
        action,
        operatorId,
        operatorName,
        remark,
        createdAt,
      ];
}
