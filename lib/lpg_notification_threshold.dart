enum LpgNotificationThreshold {
  earlyWarning,
  caution,
  critical,
}

extension LpgNotificationThresholdDetails on LpgNotificationThreshold {
  double get percentage {
    switch (this) {
      case LpgNotificationThreshold.earlyWarning:
        return 25.0;
      case LpgNotificationThreshold.caution:
        return 15.0;
      case LpgNotificationThreshold.critical:
        return 5.0;
    }
  }

  String get title {
    switch (this) {
      case LpgNotificationThreshold.earlyWarning:
        return 'Gas level is low';
      case LpgNotificationThreshold.caution:
        return 'Gas level is very low';
      case LpgNotificationThreshold.critical:
        return 'Gas level is critically low';
    }
  }

  String get body {
    switch (this) {
      case LpgNotificationThreshold.earlyWarning:
        return 'Your estimated gas level is 25%. Plan your cylinder replacement.';
      case LpgNotificationThreshold.caution:
        return 'Your estimated gas level is 15%. Arrange a replacement cylinder soon.';
      case LpgNotificationThreshold.critical:
        return 'Your estimated gas level is 5%. Replace the cylinder as soon as possible.';
    }
  }

  int get storageValue {
    return percentage.toInt();
  }

  static LpgNotificationThreshold? fromStorageValue(Object? value) {
    switch (value) {
      case 25:
        return LpgNotificationThreshold.earlyWarning;
      case 15:
        return LpgNotificationThreshold.caution;
      case 5:
        return LpgNotificationThreshold.critical;
      default:
        return null;
    }
  }
}
