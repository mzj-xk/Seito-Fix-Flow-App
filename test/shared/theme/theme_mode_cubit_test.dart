import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_cubit.dart';

import '../../support/fake_theme_mode_storage.dart';

void main() {
  test('defaults to light and restores a saved dark preference', () async {
    final light = ThemeModeCubit(FakeThemeModeStorage());
    await Future<void>.delayed(Duration.zero);
    expect(light.state, ThemeMode.light);
    await light.close();

    final dark = ThemeModeCubit(FakeThemeModeStorage(ThemeMode.dark));
    await Future<void>.delayed(Duration.zero);
    expect(dark.state, ThemeMode.dark);
    await dark.close();
  });

  test('toggles between light and dark and persists the choice', () async {
    final storage = FakeThemeModeStorage();
    final cubit = ThemeModeCubit(storage);
    await Future<void>.delayed(Duration.zero);

    await cubit.toggle();
    expect(cubit.state, ThemeMode.dark);
    expect(storage.mode, ThemeMode.dark);

    await cubit.toggle();
    expect(cubit.state, ThemeMode.light);
    expect(storage.mode, ThemeMode.light);

    await cubit.close();
  });
}
