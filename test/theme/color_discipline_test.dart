import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only app_palette.dart may contain hardcoded colors', () {
    final palette = File('lib/shared/theme/app_palette.dart').absolute.path;
    final offenders = <String>[];

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.absolute.path == palette) continue;

      final source = entity.readAsStringSync();
      final hasHexColor = RegExp(r'Color\(0x').hasMatch(source);
      final hasMaterialColor = RegExp(r'\bColors\.').hasMatch(source);
      if (hasHexColor || hasMaterialColor) offenders.add(entity.path);
    }

    expect(
      offenders,
      isEmpty,
      reason: '这些文件绕过调色板写了色值：$offenders',
    );
  });
}
