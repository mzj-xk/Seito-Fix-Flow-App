import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/app/startup_tasks.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';

import '../support/fake_parts_checklist_store.dart';

class _RecordingLogger implements ApiLogger {
  final List<ApiLogLevel> levels = [];
  final List<String> events = [];

  @override
  void log(
    ApiLogLevel level,
    String event, {
    Map<String, Object?> fields = const {},
  }) {
    levels.add(level);
    events.add(event);
  }
}

void main() {
  test('purges expired drafts on startup', () async {
    final store = FakePartsChecklistStore();
    final logger = _RecordingLogger();

    await AppStartupTasks(partsChecklistStore: store, logger: logger).run();

    expect(store.calls, contains('purge'));
    expect(logger.events, isEmpty);
  });

  test('logs a warning when the purge fails', () async {
    final store = FakePartsChecklistStore()..failPurge = true;
    final logger = _RecordingLogger();

    await AppStartupTasks(partsChecklistStore: store, logger: logger).run();

    expect(logger.levels, [ApiLogLevel.warn]);
    expect(logger.events, ['parts_checklist.purge_failed']);
  });

  test('does nothing when the store is not configured', () async {
    final logger = _RecordingLogger();

    await AppStartupTasks(partsChecklistStore: null, logger: logger).run();

    expect(logger.events, isEmpty);
  });
}
