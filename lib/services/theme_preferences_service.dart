import 'package:shared_preferences/shared_preferences.dart';
import 'package:sushi_noi_restaurant_app/data/model/setting.dart';

class ThemePreferencesService {
  final SharedPreferences _preferences;

  ThemePreferencesService(this._preferences);

  static const String _keyTheme = "MY_THEME";

  Future<void> saveSettingValue(SettingTheme setting) async {
    try {
      await _preferences.setBool(_keyTheme, setting.darkThemeEnable);
    } catch (e) {
      throw Exception();
    }
  }

  SettingTheme getSettingValue() {
    return SettingTheme(
      darkThemeEnable: _preferences.getBool(_keyTheme) ?? true,
    );
  }
}
