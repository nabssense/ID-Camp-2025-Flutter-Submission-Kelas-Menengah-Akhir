import 'package:flutter/material.dart';
import 'package:sushi_noi_restaurant_app/data/model/setting.dart';
import 'package:sushi_noi_restaurant_app/services/lunch_notification_preferences_service.dart';

class LunchNotificationPreferencesProvider extends ChangeNotifier {
  final LunchNotificationPreferencesService _service;

  LunchNotificationPreferencesProvider(this._service);

  String _message = "";
  String get message => _message;

  Setting? _setting;
  Setting? get setting => _setting;

  Future<void> saveSettingValue(Setting value) async {
    try {
      await _service.saveSettingValue(value);

      if (value.notificationEnable) {
        _message = "Pengingat Harian Jam 11 telah Nyala";
      } else {
        _message = "Pengingat Harian Jam 11 telah Mati";
      }
    } catch (e) {
      _message = "Gagal menyimpan pengaturan";
    }
    notifyListeners();
  }

  void getSettingValue() async {
    try {
      _setting = _service.getSettingValue();
      _message = "Data successfully retrieved";
    } catch (e) {
      _message = "Failed to get your data";
    }
    notifyListeners();
  }
}
