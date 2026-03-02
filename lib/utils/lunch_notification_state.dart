enum LunchNotificationState {
  enable,
  disable;

  bool get isEnable => this == LunchNotificationState.enable;
}

extension BoolExtension on bool {
  LunchNotificationState get isEnable => this == true
      ? LunchNotificationState.enable
      : LunchNotificationState.disable;
}
