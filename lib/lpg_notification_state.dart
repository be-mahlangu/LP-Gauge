import 'lpg_notification_threshold.dart';

class LpgNotificationState {
  const LpgNotificationState({
    required this.cylinderStartedAt,
    required this.deliveredThresholds,
  });

  final DateTime cylinderStartedAt;
  final Set<LpgNotificationThreshold> deliveredThresholds;
}
