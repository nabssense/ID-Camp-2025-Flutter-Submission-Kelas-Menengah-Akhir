import 'package:flutter/widgets.dart';
import 'package:sushi_noi_restaurant_app/utils/lunch_notification_state.dart';

class LunchLunchNotificationStateProvider extends ChangeNotifier {
  LunchNotificationState _notificationState = LunchNotificationState.enable;

  LunchNotificationState get notificationState => _notificationState;

  set notificationState(LunchNotificationState value) {
    _notificationState = value;
    notifyListeners();
  }
}
