import 'lpg_local_notification_service.dart';
import 'lpg_notification_state.dart';
import 'lpg_notification_state_storage.dart';
import 'lpg_notification_threshold.dart';

class LpgNotificationCoordinator {
  const LpgNotificationCoordinator({
    required this.stateStorage,
    required this.notificationService,
  });

  final LpgNotificationStateStorage stateStorage;
  final LpgLocalNotificationService notificationService;

  static double clampPercentage(double percentage) {
    if (percentage < 0) {
      return 0;
    }
    if (percentage > 100) {
      return 100;
    }
    return percentage;
  }

  static Set<LpgNotificationThreshold> reachedThresholds(double percentage) {
    final clampedPercentage = clampPercentage(percentage);
    return {
      if (clampedPercentage <= LpgNotificationThreshold.earlyWarning.percentage)
        LpgNotificationThreshold.earlyWarning,
      if (clampedPercentage <= LpgNotificationThreshold.caution.percentage)
        LpgNotificationThreshold.caution,
      if (clampedPercentage <= LpgNotificationThreshold.critical.percentage)
        LpgNotificationThreshold.critical,
    };
  }

  static LpgNotificationThreshold mostSevere(
    Set<LpgNotificationThreshold> thresholds,
  ) {
    if (thresholds.contains(LpgNotificationThreshold.critical)) {
      return LpgNotificationThreshold.critical;
    }
    if (thresholds.contains(LpgNotificationThreshold.caution)) {
      return LpgNotificationThreshold.caution;
    }
    return LpgNotificationThreshold.earlyWarning;
  }

  Future<void> evaluate({
    required DateTime cylinderStartedAt,
    required double remainingPercentage,
  }) async {
    final lifecycleStartedAt = cylinderStartedAt.toUtc();
    final reached = reachedThresholds(remainingPercentage);
    if (reached.isEmpty) {
      return;
    }

    final stored = stateStorage.restore();
    final delivered =
        stored != null && stored.cylinderStartedAt.toUtc() == lifecycleStartedAt
        ? stored.deliveredThresholds
        : <LpgNotificationThreshold>{};
    final newlyReached = reached.difference(delivered);
    if (newlyReached.isEmpty) {
      return;
    }

    final result = await notificationService.showThresholdNotification(
      mostSevere(newlyReached),
    );
    if (result != LpgNotificationDeliveryResult.delivered) {
      return;
    }

    await stateStorage.save(
      LpgNotificationState(
        cylinderStartedAt: lifecycleStartedAt,
        deliveredThresholds: {...delivered, ...reached},
      ),
    );
  }

  Future<void> clearPreviousCycleNotifications() {
    return notificationService.dismissThresholdNotifications();
  }
}
