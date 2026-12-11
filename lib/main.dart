import 'dart:async';

import 'package:flutter/material.dart';
import 'package:seito_fix_flow/app/app.dart';
import 'package:seito_fix_flow/app/di.dart';
import 'package:seito_fix_flow/app/startup_tasks.dart';

/// App 启动入口：装配依赖 → 起首帧 → 再异步跑启动任务。
///
/// 启动任务不阻塞首帧，具体任务见 [AppStartupTasks]。
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies.production();
  runApp(App(dependencies: dependencies));
  unawaited(
    AppStartupTasks(
      partsChecklistStore: dependencies.partsChecklistStore,
      logger: dependencies.logger,
    ).run(),
  );
}
