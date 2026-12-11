import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';

/// 工单列表排序：先按“该不该现在处理”分桶，再按预约日历排队。
///
/// [pinnedIds] 是本次会话里新到的工单（Web 创建/新指派推送）。它们必须
/// 立刻出现在顶部，否则推送来了却埋在日历中间；接单后会从 [pinnedIds]
/// 移除，自然回到日历队列。
///
/// 其余未结束工单按预约日期升序，逾期/今天的自然靠前；同一天内 urgent
/// 优先，再按具体时间。已完成为一桶，最近的在前；已取消永远最后。
/// 最后用创建时间 + id 兜底，保证刷新/推送后顺序稳定。
List<WorkOrder> sortWorkOrders(
  Iterable<WorkOrder> orders, {
  Set<String> pinnedIds = const {},
}) {
  final sorted = [...orders];
  sorted.sort((a, b) => _compareWorkOrders(a, b, pinnedIds));
  return sorted;
}

int _compareWorkOrders(WorkOrder a, WorkOrder b, Set<String> pinnedIds) {
  final aPinned = pinnedIds.contains(a.id) && !_isClosed(a.status);
  final bPinned = pinnedIds.contains(b.id) && !_isClosed(b.status);
  if (aPinned != bPinned) return aPinned ? -1 : 1;

  if (aPinned) {
    // 新到工单内部：最新创建的在前；没有 createdAt 时退回预约时间。
    final created = _createdKey(b).compareTo(_createdKey(a));
    if (created != 0) return created;
    return a.id.compareTo(b.id);
  }

  final bucket = _bucketRank(a.status).compareTo(_bucketRank(b.status));
  if (bucket != 0) return bucket;

  final aDay = _dayKey(a.scheduledAt);
  final bDay = _dayKey(b.scheduledAt);

  if (_isClosed(a.status)) {
    // 已结束：最近安排的排前面，方便回看刚做完的单。
    final day = bDay.compareTo(aDay);
    if (day != 0) return day;
    final time = b.scheduledAt.compareTo(a.scheduledAt);
    if (time != 0) return time;
    final created = _createdKey(b).compareTo(_createdKey(a));
    if (created != 0) return created;
    return a.id.compareTo(b.id);
  }

  // 未结束：先看预约日期（跨天时早的优先），再看当天紧急程度和时间。
  final day = aDay.compareTo(bDay);
  if (day != 0) return day;

  final priority = _priorityRank(
    a.priority,
  ).compareTo(_priorityRank(b.priority));
  if (priority != 0) return priority;

  final time = a.scheduledAt.compareTo(b.scheduledAt);
  if (time != 0) return time;

  // 同一时段：已接的单先于待接单，避免把已承诺的工作排在新单后面。
  final openStatus = _openStatusRank(
    a.status,
  ).compareTo(_openStatusRank(b.status));
  if (openStatus != 0) return openStatus;

  final created = _createdKey(a).compareTo(_createdKey(b));
  if (created != 0) return created;

  return a.id.compareTo(b.id);
}

bool _isClosed(WorkOrderStatus status) =>
    status == WorkOrderStatus.completed || status == WorkOrderStatus.cancelled;

int _bucketRank(WorkOrderStatus status) => switch (status) {
  WorkOrderStatus.completed => 1,
  WorkOrderStatus.cancelled => 2,
  _ => 0,
};

/// 同一天同一时段时，进行中的单先于待接单。
int _openStatusRank(WorkOrderStatus status) =>
    status == WorkOrderStatus.pending ? 1 : 0;

int _priorityRank(WorkOrderPriority priority) =>
    priority == WorkOrderPriority.urgent ? 0 : 1;

DateTime _dayKey(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// 老工单可能没有 createdAt；退回预约时间，保证比较结果确定。
DateTime _createdKey(WorkOrder order) => order.createdAt ?? order.scheduledAt;
