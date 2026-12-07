import 'package:seito_fix_flow/shared/l10n/locale_storage.dart';

class FakeLocaleStorage implements LocaleStorage {
  FakeLocaleStorage([this.code]);

  String? code;

  @override
  Future<String?> read() async => code;

  @override
  Future<void> write(String value) async => code = value;
}
