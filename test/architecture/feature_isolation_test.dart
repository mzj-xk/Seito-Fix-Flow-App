import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('features do not import other features', () {
    final features = Directory('lib/features');
    if (!features.existsSync()) return;

    final separator = Platform.pathSeparator;
    final pattern = RegExp(r'package:seito_fix_flow/features/([^/]+)/');
    final offenders = <String>[];

    for (final feature in features.listSync().whereType<Directory>()) {
      final name = feature.path.split(separator).last;
      for (final entity in feature.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;

        final imports = pattern
            .allMatches(entity.readAsStringSync())
            .map((match) => match.group(1)!)
            .where((other) => other != name)
            .toSet();

        if (imports.isNotEmpty) {
          offenders.add('${entity.path} -> ${imports.join(', ')}');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason: '这些文件跨 feature import 了：$offenders',
    );
  });
}
