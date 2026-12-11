// MOCK DATA — 内存版草稿存储，仅测试使用；不读写 SharedPreferences。

import 'package:seito_fix_flow/features/work_order/domain/entities/parts_checklist_draft.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/parts_checklist_store.dart';

/// MOCK：记录每次读写，方便断言草稿何时保存、何时删除。
class FakePartsChecklistStore implements PartsChecklistStore {
  FakePartsChecklistStore([Map<String, PartsChecklistDraft>? seed])
    : _drafts = {...?seed};

  final Map<String, PartsChecklistDraft> _drafts;

  /// 按发生顺序记录操作，如 `read` / `save:[p-1]` / `delete`。
  final List<String> calls = [];

  /// 模拟本地存储故障：写操作抛异常，读操作保持可用。
  bool failWrites = false;

  /// 模拟启动清理失败。
  bool failPurge = false;

  String _key(String userId, String orderId) => '$userId.$orderId';

  PartsChecklistDraft? draftFor(String userId, String orderId) =>
      _drafts[_key(userId, orderId)];

  @override
  Future<PartsChecklistDraft?> read(
    String userId,
    String orderId, {
    Duration maxAge = partsChecklistTtl,
  }) async {
    calls.add('read');
    return _drafts[_key(userId, orderId)];
  }

  @override
  Future<void> save(PartsChecklistDraft draft) async {
    calls.add('save:${draft.confirmedPartIds.toList()..sort()}');
    if (failWrites) throw Exception('save failed');
    _drafts[_key(draft.userId, draft.orderId)] = draft;
  }

  @override
  Future<void> delete(String userId, String orderId) async {
    calls.add('delete');
    if (failWrites) throw Exception('delete failed');
    _drafts.remove(_key(userId, orderId));
  }

  @override
  Future<int> purgeExpired(Duration maxAge, {DateTime? now}) async {
    calls.add('purge');
    if (failPurge) throw Exception('purge failed');
    return 0;
  }

  @override
  Future<void> clearAll() async {
    calls.add('clearAll');
    _drafts.clear();
  }
}
