import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/shared/l10n/locale_storage.dart';

/// `null` 表示跟随系统。
class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit(this._storage) : super(null) {
    unawaited(_restore());
  }

  final LocaleStorage _storage;

  Future<void> _restore() async {
    final code = await _storage.read();
    if (code == null || isClosed) return;

    final parts = code.split('_');
    emit(parts.length == 2 ? Locale(parts[0], parts[1]) : Locale(parts[0]));
  }

  Future<void> setLocale(Locale locale) async {
    emit(locale);
    await _storage.write(_encode(locale));
  }

  String _encode(Locale locale) => locale.countryCode == null
      ? locale.languageCode
      : '${locale.languageCode}_${locale.countryCode}';
}
