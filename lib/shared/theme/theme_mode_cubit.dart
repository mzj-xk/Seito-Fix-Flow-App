import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_storage.dart';

/// Light/dark preference. No system-follow mode: the user chooses explicitly.
class ThemeModeCubit extends Cubit<ThemeMode> {
  ThemeModeCubit(this._storage) : super(ThemeMode.light) {
    unawaited(_restore());
  }

  final ThemeModeStorage _storage;

  Future<void> _restore() async {
    final mode = await _storage.read();
    if (mode == null || isClosed) return;
    emit(mode);
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(next);
    await _storage.write(next);
  }
}
