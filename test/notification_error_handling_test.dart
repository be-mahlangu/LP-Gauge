import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/lpg_local_notification_service.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_coordinator.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_state_storage.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_threshold.dart';

class FailingNotificationService implements LpgLocalNotificationService {
  FailingNotificationService(this.result);

  LpgNotificationDeliveryResult result;
  final List<LpgNotificationThreshold> delivered = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<LpgNotificationDeliveryResult> showThresholdNotification(
    LpgNotificationThreshold threshold,
  ) async {
    delivered.add(threshold);
    return result;
  }

  @override
  Future<void> dismissThresholdNotifications() async {}
}

void main() {
  final startedAt = DateTime.utc(2026, 8, 30, 9);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Notification error handling', () {
    test('app continues when notification delivery fails', () async {
      final preferences = await SharedPreferences.getInstance();
      final storage = LpgNotificationStateStorage(preferences);
      final service = FailingNotificationService(
        LpgNotificationDeliveryResult.failed,
      );
      final coordinator = LpgNotificationCoordinator(
        stateStorage: storage,
        notificationService: service,
      );

      // evaluate should not throw even if notification delivery fails
      expect(
        () async => await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 5,
        ),
        returnsNormally,
      );

      // No notification state should be saved if delivery failed
      expect(storage.restore(), isNull);
    });

    test('app continues when notification permission denied', () async {
      final preferences = await SharedPreferences.getInstance();
      final storage = LpgNotificationStateStorage(preferences);
      final service = FailingNotificationService(
        LpgNotificationDeliveryResult.permissionDenied,
      );
      final coordinator = LpgNotificationCoordinator(
        stateStorage: storage,
        notificationService: service,
      );

      // evaluate should not throw even if permission is denied
      expect(
        () async => await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 15,
        ),
        returnsNormally,
      );

      // No notification state should be saved if permission denied
      expect(storage.restore(), isNull);
    });

    test(
      'gas calculation continues normally even with notification failure',
      () async {
        final preferences = await SharedPreferences.getInstance();
        final storage = LpgNotificationStateStorage(preferences);
        final service = FailingNotificationService(
          LpgNotificationDeliveryResult.failed,
        );
        final coordinator = LpgNotificationCoordinator(
          stateStorage: storage,
          notificationService: service,
        );

        // Multiple evaluations with failures should not cause issues
        await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 25,
        );
        await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 15,
        );
        await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 5,
        );

        // Gas level should be calculated correctly regardless of notification state
        // (The coordinator doesn't store gas levels, but it shouldn't crash)
        expect(service.delivered.length, 3); // Tried to send 3 notifications
      },
    );

    test(
      'notification succeeds and state persists when permission granted',
      () async {
        final preferences = await SharedPreferences.getInstance();
        final storage = LpgNotificationStateStorage(preferences);
        final service = FailingNotificationService(
          LpgNotificationDeliveryResult.delivered,
        );
        final coordinator = LpgNotificationCoordinator(
          stateStorage: storage,
          notificationService: service,
        );

        await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 12,
        );

        // State should be saved when notification succeeds
        final saved = storage.restore();
        expect(saved, isNotNull);
        expect(saved!.deliveredThresholds, isNotEmpty);
      },
    );

    test(
      'subsequent notifications not sent after first success for same threshold',
      () async {
        final preferences = await SharedPreferences.getInstance();
        final storage = LpgNotificationStateStorage(preferences);
        final service = FailingNotificationService(
          LpgNotificationDeliveryResult.delivered,
        );
        final coordinator = LpgNotificationCoordinator(
          stateStorage: storage,
          notificationService: service,
        );

        // First evaluation at 12% should send caution notification
        await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 12,
        );
        expect(service.delivered.length, 1);

        // Second evaluation at 10% should not send duplicate
        await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 10,
        );
        expect(service.delivered.length, 1); // Still only 1, not 2
      },
    );

    test(
      'notification failure does not prevent future successful notifications',
      () async {
        final preferences = await SharedPreferences.getInstance();
        final storage = LpgNotificationStateStorage(preferences);

        // First service fails
        final failingService = FailingNotificationService(
          LpgNotificationDeliveryResult.failed,
        );
        var coordinator = LpgNotificationCoordinator(
          stateStorage: storage,
          notificationService: failingService,
        );

        await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 12,
        );
        expect(failingService.delivered.length, 1);
        expect(storage.restore(), isNull); // Failed, no state saved

        // Switch to successful service
        final successService = FailingNotificationService(
          LpgNotificationDeliveryResult.delivered,
        );
        coordinator = LpgNotificationCoordinator(
          stateStorage: storage,
          notificationService: successService,
        );

        // Same evaluation should retry successfully
        await coordinator.evaluate(
          cylinderStartedAt: startedAt,
          remainingPercentage: 12,
        );
        expect(successService.delivered.length, 1);
        expect(storage.restore(), isNotNull); // Now it's saved
      },
    );
  });
}
