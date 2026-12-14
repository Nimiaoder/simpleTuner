import 'package:shared_preferences/shared_preferences.dart';

/// 使用者設定的儲存與讀取
class SettingsStore {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> read(String key) async => (await _prefs).getString(key);

  Future<void> write(String key, Object value) async =>
      (await _prefs).setString(key, '$value');
}
