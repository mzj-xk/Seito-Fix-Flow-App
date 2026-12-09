import 'package:flutter/material.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_storage.dart';

class FakeThemeModeStorage implements ThemeModeStorage {
  FakeThemeModeStorage([this.mode]);

  ThemeMode? mode;

  @override
  Future<ThemeMode?> read() async => mode;

  @override
  Future<void> write(ThemeMode next) async {
    mode = next;
  }
}
