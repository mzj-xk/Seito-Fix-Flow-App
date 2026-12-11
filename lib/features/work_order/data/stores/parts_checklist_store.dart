import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/parts_checklist_draft.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/parts_checklist_store.dart';

/// 零件确认草稿的 SharedPreferences 实现。
///
/// 所有写操作必须经过 [_serial]，防止 purge 与 save 并发删错。
class SharedPreferencesPartsChecklistStore implements PartsChecklistStore {
  SharedPreferencesPartsChecklistStore({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _prefix = 'parts_checklist.v1.';
  final DateTime Function() _now;
  Future<void> _queue = Future<void>.value();

  /// 串行化读/写/清理，保证 purge 不会与刚保存的新草稿竞争。
  Future<T> _serial<T>(Future<T> Function() action) {
    final next = _queue.then((_) => action());
    _queue = next.then<void>((_) {}, onError: (_) {});
    return next;
  }

  String _key(String userId, String orderId) => '$_prefix$userId.$orderId';

  @override
  Future<PartsChecklistDraft?> read(
    String userId,
    String orderId, {
    Duration maxAge = partsChecklistTtl,
  }) => _serial(() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(userId, orderId));
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) {
        await prefs.remove(_key(userId, orderId));
        return null;
      }
      final draft = PartsChecklistDraft.fromJson(json);
      if (draft == null ||
          draft.userId != userId ||
          draft.orderId != orderId ||
          draft.updatedAt.isBefore(_now().subtract(maxAge))) {
        await prefs.remove(_key(userId, orderId));
        return null;
      }
      return draft;
    } on FormatException {
      await prefs.remove(_key(userId, orderId));
      return null;
    }
  });

  @override
  Future<void> save(PartsChecklistDraft draft) => _serial(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(draft.userId, draft.orderId),
      jsonEncode(draft.toJson()),
    );
  });

  @override
  Future<void> delete(String userId, String orderId) => _serial(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(userId, orderId));
  });

  @override
  /// 启动时清理超过 [maxAge] 的草稿；损坏 JSON 也直接删除。
  Future<int> purgeExpired(Duration maxAge, {DateTime? now}) =>
      _serial(() async {
        final prefs = await SharedPreferences.getInstance();
        final cutoff = (now ?? _now()).subtract(maxAge);
        var removed = 0;
        for (final key in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
          final raw = prefs.getString(key);
          if (raw == null) continue;
          try {
            final json = jsonDecode(raw);
            final draft = json is Map<String, dynamic>
                ? PartsChecklistDraft.fromJson(json)
                : null;
            if (draft == null || draft.updatedAt.isBefore(cutoff)) {
              await prefs.remove(key);
              removed += 1;
            }
          } on FormatException {
            await prefs.remove(key);
            removed += 1;
          }
        }
        return removed;
      });

  @override
  Future<void> clearAll() => _serial(() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
      await prefs.remove(key);
    }
  });
}
