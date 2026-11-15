import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/lpg_local_notification_service.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_coordinator.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_state.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_state_storage.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_threshold.dart';

class RecordingNotificationService implements LpgLocalNotificationService {
  RecordingNotificationService(this.result);

  LpgNotificationDeliveryResult result;
  final List<LpgNotificationThreshold> delivered = [];
  int dismissals = 0;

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
  Future<void> dismissThresholdNotifications() async {
    dismissals++;
    delivered.clear();
  }
}

void main() {
  final startedAt = DateTime.utc(2026, 8, 30, 9);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('thresholds are inclusive and clamp percentages', () {
    expect(LpgNotificationCoordinator.reachedThresholds(80), isEmpty);
    expect(
      LpgNotificationCoordinator.reachedThresholds(25),
      contains(LpgNotificationThreshold.earlyWarning),
    );
    expect(LpgNotificationCoordinator.reachedThresholds(20), {
      LpgNotificationThreshold.earlyWarning,
    });
    expect(LpgNotificationCoordinator.reachedThresholds(15), {
      LpgNotificationThreshold.earlyWarning,
      LpgNotificationThreshold.caution,
    });
    expect(LpgNotificationCoordinator.reachedThresholds(12), {
      LpgNotificationThreshold.earlyWarning,
      LpgNotificationThreshold.caution,
    });
    expect(LpgNotificationCoordinator.reachedThresholds(5), {
      LpgNotificationThreshold.earlyWarning,
      LpgNotificationThreshold.caution,
      LpgNotificationThreshold.critical,
    });
    expect(LpgNotificationCoordinator.reachedThresholds(4), {
      LpgNotificationThreshold.earlyWarning,
      LpgNotificationThreshold.caution,
      LpgNotificationThreshold.critical,
    });
    expect(
      LpgNotificationCoordinator.reachedThresholds(0),
      contains(LpgNotificationThreshold.critical),
    );
    expect(
      LpgNotificationCoordinator.reachedThresholds(-10),
      contains(LpgNotificationThreshold.critical),
    );
    expect(LpgNotificationCoordinator.reachedThresholds(101), isEmpty);
  });

  test('notification metadata contains the approved messages and values', () {
    expect(LpgNotificationThreshold.earlyWarning.percentage, 25.0);
    expect(LpgNotificationThreshold.earlyWarning.title, 'Gas level is low');
    expect(
      LpgNotificationThreshold.earlyWarning.body,
      'Your estimated gas level is 25%. Plan your cylinder replacement.',
    );
    expect(LpgNotificationThreshold.caution.percentage, 15.0);
    expect(LpgNotificationThreshold.critical.percentage, 5.0);
  });

  test(
    'first evaluation emits only the most severe notification and records all reached thresholds',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final storage = LpgNotificationStateStorage(preferences);
      final service = RecordingNotificationService(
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

      expect(service.delivered, [LpgNotificationThreshold.caution]);
      expect(storage.restore()!.deliveredThresholds, {
        LpgNotificationThreshold.earlyWarning,
        LpgNotificationThreshold.caution,
      });
    },
  );

  test(
    'a critical jump emits only critical and records all thresholds',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final storage = LpgNotificationStateStorage(preferences);
      final service = RecordingNotificationService(
        LpgNotificationDeliveryResult.delivered,
      );
      final coordinator = LpgNotificationCoordinator(
        stateStorage: storage,
        notificationService: service,
      );

      await coordinator.evaluate(
        cylinderStartedAt: startedAt,
        remainingPercentage: 4,
      );

      expect(service.delivered, [LpgNotificationThreshold.critical]);
      expect(storage.restore()!.deliveredThresholds.length, 3);
    },
  );

  test('matching lifecycle state suppresses duplicate delivery', () async {
    final preferences = await SharedPreferences.getInstance();
    final storage = LpgNotificationStateStorage(preferences);
    await storage.save(
      LpgNotificationState(
        cylinderStartedAt: startedAt,
        deliveredThresholds: {LpgNotificationThreshold.earlyWarning},
      ),
    );
    final service = RecordingNotificationService(
      LpgNotificationDeliveryResult.delivered,
    );
    final coordinator = LpgNotificationCoordinator(
      stateStorage: storage,
      notificationService: service,
    );

    await coordinator.evaluate(
      cylinderStartedAt: startedAt.toLocal(),
      remainingPercentage: 20,
    );

    expect(service.delivered, isEmpty);
  });

  test(
    'mismatched lifecycle starts fresh without modifying the timestamp storage',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final storage = LpgNotificationStateStorage(preferences);
      await storage.save(
        LpgNotificationState(
          cylinderStartedAt: DateTime.utc(2026, 8, 1, 9),
          deliveredThresholds: {LpgNotificationThreshold.earlyWarning},
        ),
      );
      final service = RecordingNotificationService(
        LpgNotificationDeliveryResult.delivered,
      );
      final coordinator = LpgNotificationCoordinator(
        stateStorage: storage,
        notificationService: service,
      );

      await coordinator.evaluate(
        cylinderStartedAt: startedAt,
        remainingPercentage: 20,
      );

      expect(service.delivered, [LpgNotificationThreshold.earlyWarning]);
      expect(storage.restore()!.cylinderStartedAt, startedAt);
    },
  );

  test(
    'refill clears old warning cards and starts fresh threshold tracking',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final storage = LpgNotificationStateStorage(preferences);
      final previousStartedAt = DateTime.utc(2026, 8, 1, 9);
      await storage.save(
        LpgNotificationState(
          cylinderStartedAt: previousStartedAt,
          deliveredThresholds: {
            LpgNotificationThreshold.earlyWarning,
            LpgNotificationThreshold.caution,
            LpgNotificationThreshold.critical,
          },
        ),
      );
      final service = RecordingNotificationService(
        LpgNotificationDeliveryResult.delivered,
      );
      final coordinator = LpgNotificationCoordinator(
        stateStorage: storage,
        notificationService: service,
      );

      await coordinator.clearPreviousCycleNotifications();
      await coordinator.evaluate(
        cylinderStartedAt: startedAt,
        remainingPercentage: 100,
      );
      expect(service.dismissals, 1);
      expect(service.delivered, isEmpty);

      await coordinator.evaluate(
        cylinderStartedAt: startedAt,
        remainingPercentage: 20,
      );
      expect(service.delivered, [LpgNotificationThreshold.earlyWarning]);
      expect(storage.restore()!.cylinderStartedAt, startedAt);
    },
  );

  test(
    'permission denial and delivery failure do not mark thresholds delivered',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final storage = LpgNotificationStateStorage(preferences);
      final service = RecordingNotificationService(
        LpgNotificationDeliveryResult.permissionDenied,
      );
      final coordinator = LpgNotificationCoordinator(
        stateStorage: storage,
        notificationService: service,
      );

      await coordinator.evaluate(
        cylinderStartedAt: startedAt,
        remainingPercentage: 20,
      );
      expect(storage.restore(), isNull);

      service.result = LpgNotificationDeliveryResult.failed;
      await coordinator.evaluate(
        cylinderStartedAt: startedAt,
        remainingPercentage: 20,
      );
      expect(storage.restore(), isNull);
    },
  );

  test(
    'notification state storage serializes version 1 and rejects invalid state',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final storage = LpgNotificationStateStorage(preferences);
      await storage.save(
        LpgNotificationState(
          cylinderStartedAt: startedAt,
          deliveredThresholds: {
            LpgNotificationThreshold.earlyWarning,
            LpgNotificationThreshold.caution,
            LpgNotificationThreshold.critical,
          },
        ),
      );

      final decoded = jsonDecode(
        preferences.getString(LpgNotificationStateStorage.key)!,
      );
      expect(decoded, {
        'version': 1,
        'cylinderStartedAt': '2026-08-30T09:00:00.000Z',
        'deliveredThresholds': [25, 15, 5],
      });

      SharedPreferences.setMockInitialValues({
        LpgNotificationStateStorage.key: jsonEncode({
          'version': 2,
          'cylinderStartedAt': '2026-08-30T09:00:00.000Z',
          'deliveredThresholds': [25],
        }),
      });
      expect(
        LpgNotificationStateStorage(
          await SharedPreferences.getInstance(),
        ).restore(),
        isNull,
      );
    },
  );

  test('clear removes notification state', () async {
    final preferences = await SharedPreferences.getInstance();
    final storage = LpgNotificationStateStorage(preferences);
    await storage.save(
      LpgNotificationState(
        cylinderStartedAt: startedAt,
        deliveredThresholds: {},
      ),
    );

    await storage.clear();

    expect(storage.restore(), isNull);
  });
}
