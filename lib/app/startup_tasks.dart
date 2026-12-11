import 'dart:async';

import 'package:seito_fix_flow/features/work_order/domain/repositories/parts_checklist_store.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';

/// App 启动时需要跑一次、且与 UI 无关的任务。
///
/// 放在单独模块，避免 `main.dart` 越堆越多；任务失败只记日志，
/// 不阻塞首帧，也不影响用户进入 App。
class AppStartupTasks {
  const AppStartupTasks({
    required this.partsChecklistStore,
    required this.logger,
  });

  final PartsChecklistStore? partsChecklistStore;
  final ApiLogger logger;

  Future<void> run() async {
    // 本地草稿清理不阻塞首帧；后续启动任务（缓存预热等）也在这里串起来。
    await _purgePartsChecklist();
  }

  Future<void> _purgePartsChecklist() async {
    final store = partsChecklistStore;
    if (store == null) {
      return;
    }
    try {
      await store.purgeExpired(partsChecklistTtl);
    } catch (error) {
      logger.log(
        ApiLogLevel.warn,
        'parts_checklist.purge_failed',
        fields: {'error': error.runtimeType.toString()},
      );
    }
  }
}
