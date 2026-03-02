import 'package:flutter/material.dart';
import 'package:sushi_noi_restaurant_app/data/model/setting.dart';
import 'package:sushi_noi_restaurant_app/services/theme_preferences_service.dart';

class ThemePreferencesProvider extends ChangeNotifier {
  final ThemePreferencesService _service;

  ThemePreferencesProvider(this._service);

  String _message = "";
  String get message => _message;

  SettingTheme? _setting;
  SettingTheme? get setting => _setting;

  Future<void> saveSettingValue(SettingTheme value) async {
    try {
      await _service.saveSettingValue(value);

      if (value.darkThemeEnable) {
        _message = "Tema Gelap diterapkan";
      } else {
        _message = "Tema Gelap dinonaktifkan";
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
