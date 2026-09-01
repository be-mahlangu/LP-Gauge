import 'lpg_notification_threshold.dart';

enum LpgNotificationDeliveryResult {
  delivered,
  permissionDenied,
  failed,
}

abstract class LpgLocalNotificationService {
  Future<void> initialize();

  Future<LpgNotificationDeliveryResult> showThresholdNotification(
    LpgNotificationThreshold threshold,
  );
}

class NoOpLpgLocalNotificationService implements LpgLocalNotificationService {
  const NoOpLpgLocalNotificationService();

  @override
  Future<void> initialize() async {}

  @override
  Future<LpgNotificationDeliveryResult> showThresholdNotification(
    LpgNotificationThreshold threshold,
  ) async {
    return LpgNotificationDeliveryResult.failed;
  }
}
