import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mock repositories are clearly marked', () {
    final features = Directory('lib/features');
    if (!features.existsSync()) return;

    final mocks = features
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (file) =>
              file.path.endsWith('.dart') &&
              RegExp(r'fake_.*_repository\.dart$').hasMatch(file.path),
        )
        .toList();

    final offenders = mocks
        .where((file) => !file.readAsStringSync().contains('MOCK DATA'))
        .map((file) => file.path)
        .toList();

    // Real API integration moved the fakes to test/support; an empty result is
    // expected. The guard still applies whenever a fake lives in lib/features.
    if (mocks.isEmpty) return;
    expect(
      offenders,
      isEmpty,
      reason: '这些 mock 仓库缺少 MOCK DATA 标记：$offenders',
    );
  });
}
