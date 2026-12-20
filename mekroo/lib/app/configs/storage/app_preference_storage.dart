import 'package:shared_preferences/shared_preferences.dart';
import 'app_keys_storage.dart';

class AppPreferenceStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String? getLanguage() {
    return _prefs?.getString(AppKeysStorage.language);
  }

  static Future<void> saveLanguage(String locale) async {
    await _prefs?.setString(AppKeysStorage.language, locale);
  }

  static String getThemeMode() {
    return _prefs?.getString(AppKeysStorage.theme) ?? 'system';
  }

  static Future<void> saveThemeMode(String mode) async {
    await _prefs?.setString(AppKeysStorage.theme, mode);
  }

  /// Governorate key chosen on the welcome screen (an `AppStrings.city*` key).
  static String? getSelectedCity() {
    return _prefs?.getString(AppKeysStorage.selectedCity);
  }

  static Future<void> saveSelectedCity(String cityKey) async {
    await _prefs?.setString(AppKeysStorage.selectedCity, cityKey);
  }

  Future<dynamic> read(String key) async {
    return _read(key);
  }

  Future<dynamic> readString(String key) async {
    return _readString(key);
  }

  Future<void> write(String key, dynamic value) async {
    return _write(key, value);
  }

  Future<void> writeList(String key, List<String> value) async {
    return _writeList(key, value);
  }

  Future<void> remove(String key) async {
    SharedPreferences prefs = _prefs ?? await SharedPreferences.getInstance();
    if (prefs.containsKey(key)) {
      await prefs.remove(key);
    }
  }

  Future<void> clear() async {
    SharedPreferences prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<dynamic> _read(String key) async {
    SharedPreferences prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.get(key);
  }

  Future<String?> _readString(String key) async {
    SharedPreferences prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> _write(String key, dynamic value) async {
    SharedPreferences prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(key, value.toString());
  }

  Future<void> _writeList(String key, List<String> value) async {
    SharedPreferences prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setStringList(key, value);
  }
}
