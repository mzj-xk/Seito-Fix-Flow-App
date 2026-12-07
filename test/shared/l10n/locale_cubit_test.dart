import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';

import '../../support/fake_locale_storage.dart';

void main() {
  test('restores the saved locale', () async {
    final cubit = LocaleCubit(FakeLocaleStorage('zh_TW'));
    final locale = await cubit.stream.firstWhere((value) => value != null);

    expect(locale, const Locale('zh', 'TW'));
    await cubit.close();
  });

  test('persists the selected locale', () async {
    final storage = FakeLocaleStorage();
    final cubit = LocaleCubit(storage);

    await cubit.setLocale(const Locale('zh', 'CN'));

    expect(cubit.state, const Locale('zh', 'CN'));
    expect(storage.code, 'zh_CN');
    await cubit.close();
  });
}
