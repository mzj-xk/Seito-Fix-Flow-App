import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_part.dart';

/// 零件清单指纹：只取 partId + quantity，排序后拼接。
///
/// 工程师关心的是“带哪几件、各几件”，价格变化不应让草稿失效；
/// Web 端增删零件或改数量时指纹会变化，用来判断草稿是否对应同一版清单。
String partsChecklistFingerprint(Iterable<WorkOrderPart> parts) {
  final entries = [
    for (final part in parts) '${part.partId}:${part.quantity}',
  ]..sort();
  return entries.join('|');
}
