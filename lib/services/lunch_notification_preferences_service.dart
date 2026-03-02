import 'package:shared_preferences/shared_preferences.dart';
import 'package:sushi_noi_restaurant_app/data/model/setting.dart';

class LunchNotificationPreferencesService {
  final SharedPreferences _preferences;

  LunchNotificationPreferencesService(this._preferences);

  static const String _keyNotification = "MY_NOTIFICATION";

  Future<void> saveSettingValue(Setting setting) async {
    try {
      await _preferences.setBool(_keyNotification, setting.notificationEnable);
    } catch (e) {
      throw Exception();
    }
  }

  Setting getSettingValue() {
    return Setting(
      notificationEnable: _preferences.getBool(_keyNotification) ?? false,
    );
  }
}
