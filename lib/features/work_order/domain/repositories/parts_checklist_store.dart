import 'package:seito_fix_flow/features/work_order/domain/entities/parts_checklist_draft.dart';

/// 草稿默认有效期：工程师隔天继续处理同一工单时仍能恢复勾选。
const partsChecklistTtl = Duration(days: 7);

/// 零件确认草稿的持久化端口。
///
/// 接口放 domain，Bloc 只依赖抽象；SharedPreferences 实现在 data 层。
/// 草稿按用户 + 工单隔离，避免同一设备换账号后串数据。
abstract interface class PartsChecklistStore {
  Future<PartsChecklistDraft?> read(
    String userId,
    String orderId, {
    Duration maxAge = partsChecklistTtl,
  });
  Future<void> save(PartsChecklistDraft draft);
  Future<void> delete(String userId, String orderId);
  Future<int> purgeExpired(Duration maxAge, {DateTime? now});
  Future<void> clearAll();
}
