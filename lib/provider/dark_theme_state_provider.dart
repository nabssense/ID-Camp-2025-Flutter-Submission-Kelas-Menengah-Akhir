import 'package:flutter/widgets.dart';
import 'package:sushi_noi_restaurant_app/utils/dark_theme_state.dart';

class DarkThemeStateProvider extends ChangeNotifier {
  DarkThemeState _darkThemeState = DarkThemeState.enable;

  DarkThemeState get darkThemeState => _darkThemeState;

  set darkThemeState(DarkThemeState value) {
    _darkThemeState = value;
    notifyListeners();
  }
}
