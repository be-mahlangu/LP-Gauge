import 'package:flutter/foundation.dart';

import 'lpg_android_notification_service.dart';
import 'lpg_local_notification_service.dart';

LpgLocalNotificationService createLpgLocalNotificationService() {
  if (kIsWeb) {
    return const NoOpLpgLocalNotificationService();
  }
  return AndroidLpgLocalNotificationService();
}
