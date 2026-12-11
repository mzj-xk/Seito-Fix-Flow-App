import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';

sealed class WorkOrderDetailEvent extends Equatable {
  const WorkOrderDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class WorkOrderActionPressed extends WorkOrderDetailEvent {
  const WorkOrderActionPressed(this.action);

  final WorkOrderAction action;

  @override
  List<Object?> get props => [action];
}

/// The watermark camera page produced a photo the engineer accepted.
final class WorkOrderPhotoCaptured extends WorkOrderDetailEvent {
  const WorkOrderPhotoCaptured({required this.bytes, required this.capturedAt});

  final Uint8List bytes;
  final DateTime capturedAt;

  @override
  List<Object?> get props => [bytes, capturedAt];
}

/// The engineer backed out of the camera page.
final class WorkOrderPhotoCancelled extends WorkOrderDetailEvent {
  const WorkOrderPhotoCancelled();
}

final class WorkOrderPartsConfirmed extends WorkOrderDetailEvent {
  const WorkOrderPartsConfirmed();
}

final class WorkOrderPartsConfirmationDismissed extends WorkOrderDetailEvent {
  const WorkOrderPartsConfirmationDismissed();
}

/// 打开详情时读取本地草稿，按当前工单零件合并后放进 State。
final class WorkOrderPartsDraftRequested extends WorkOrderDetailEvent {
  const WorkOrderPartsDraftRequested();
}

/// 勾选/取消某个零件；Bloc 负责更新 State 并持久化草稿。
final class WorkOrderPartToggled extends WorkOrderDetailEvent {
  const WorkOrderPartToggled(this.partId);

  final String partId;

  @override
  List<Object?> get props => [partId];
}

/// 打开详情时加载状态时间线。
final class WorkOrderDetailHistoryRequested extends WorkOrderDetailEvent {
  const WorkOrderDetailHistoryRequested();
}
