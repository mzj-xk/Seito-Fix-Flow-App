import 'package:shared_preferences/shared_preferences.dart';

abstract interface class LocaleStorage {
  Future<String?> read();

  Future<void> write(String code);
}

class SharedPreferencesLocaleStorage implements LocaleStorage {
  static const _key = 'app.locale';

  @override
  Future<String?> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_key);
  }

  @override
  Future<void> write(String code) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, code);
  }
}
