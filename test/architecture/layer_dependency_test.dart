import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('domain layer does not depend on Flutter, data, views or widgets', () {
    final features = Directory('lib/features');
    if (!features.existsSync()) return;

    final separator = Platform.pathSeparator;
    final offenders = features
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.contains('${separator}domain$separator'))
        .where((file) => file.path.endsWith('.dart'))
        .where((file) {
          final source = file.readAsStringSync();
          return source.contains('package:flutter/') ||
              source.contains('${separator}data$separator') ||
              source.contains('${separator}views$separator') ||
              source.contains('${separator}widgets$separator');
        })
        .map((file) => file.path)
        .toList();

    expect(
      offenders,
      isEmpty,
      reason: '这些 domain 文件越界了：$offenders',
    );
  });
}
