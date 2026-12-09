import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ThemeModeStorage {
  Future<ThemeMode?> read();

  Future<void> write(ThemeMode mode);
}

class SharedPreferencesThemeModeStorage implements ThemeModeStorage {
  static const _key = 'app.theme_mode';

  @override
  Future<ThemeMode?> read() async {
    final preferences = await SharedPreferences.getInstance();
    return switch (preferences.getString(_key)) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => null,
    };
  }

  @override
  Future<void> write(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}
