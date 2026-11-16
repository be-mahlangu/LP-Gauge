import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/active_cylinder_configuration.dart';
import 'package:lpg_cylinder_estimator/active_cylinder_configuration_storage.dart';
import 'package:lpg_cylinder_estimator/cylinder_start_time_storage.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';
import 'package:lpg_cylinder_estimator/lpg_elapsed_time_calculator.dart';
import 'package:lpg_cylinder_estimator/lpg_error_handling.dart';
import 'package:lpg_cylinder_estimator/lpg_local_notification_service.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_coordinator.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_state_storage.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_threshold.dart';
import 'package:lpg_cylinder_estimator/main.dart';

class _RecordingNotificationService implements LpgLocalNotificationService {
  final List<LpgNotificationThreshold> delivered = [];
  int dismissals = 0;
  Completer<void>? dismissalCompleter;

  @override
  Future<void> initialize() async {}

  @override
  Future<LpgNotificationDeliveryResult> showThresholdNotification(
    LpgNotificationThreshold threshold,
  ) async {
    delivered.add(threshold);
    return LpgNotificationDeliveryResult.delivered;
  }

  @override
  Future<void> dismissThresholdNotifications() async {
    dismissals++;
    delivered.clear();
    await dismissalCompleter?.future;
  }
}

class _CountingCylinderStartTimeStorage extends CylinderStartTimeStorage {
  _CountingCylinderStartTimeStorage(super.preferences);

  int saveCalls = 0;
  bool shouldFailWrites = false;

  @override
  Future<void> save(DateTime cylinderStartedAt) async {
    saveCalls++;
    if (shouldFailWrites) {
      throw StorageException(
        userMessage: 'Could not save cylinder information. Please try again.',
        technicalMessage: 'Test storage failure.',
      );
    }
    await super.save(cylinderStartedAt);
  }
}

class _RefillHarness {
  _RefillHarness(this.preferences, this.now);

  static const configuration = ActiveCylinderConfiguration(
    cylinderSizeKg: 2,
    periods: {
      'Breakfast': [
        LpgActivityInput.teaCoffee(quantity: 2, minutesPerOccurrence: 5),
      ],
    },
  );

  final SharedPreferences preferences;
  DateTime now;
  late final startTimeStorage = _CountingCylinderStartTimeStorage(preferences);
  late final configurationStorage = ActiveCylinderConfigurationStorage(
    preferences,
  );
  late final notificationService = _RecordingNotificationService();
  late final notificationCoordinator = LpgNotificationCoordinator(
    stateStorage: LpgNotificationStateStorage(preferences),
    notificationService: notificationService,
  );
  int nowCalls = 0;

  Future<void> pumpApp(
    WidgetTester tester, {
    required DateTime cylinderStartedAt,
    bool restoreStoredState = false,
  }) async {
    if (!restoreStoredState) {
      await startTimeStorage.save(cylinderStartedAt);
      await configurationStorage.save(configuration);
    }
    final storedStartTime = startTimeStorage.restore() ?? cylinderStartedAt;
    final storedConfiguration = configurationStorage.restore() ?? configuration;
    final calculation = LpgCalculationIntegration.fromOnboarding(
      cylinderSizeLabel: '${storedConfiguration.cylinderSizeKg} kg',
      periods: storedConfiguration.periods,
      elapsedDays: LpgElapsedTimeCalculator.elapsedDays(
        cylinderStartedAt: storedStartTime,
        currentTime: now,
      ),
    );

    await tester.pumpWidget(
      MyApp(
        preferences: preferences,
        startTimeStorage: startTimeStorage,
        configurationStorage: configurationStorage,
        notificationCoordinator: notificationCoordinator,
        initialCylinderStartedAt: storedStartTime,
        initialConfiguration: storedConfiguration,
        initialCalculation: calculation,
        now: () {
          nowCalls++;
          return now;
        },
      ),
    );
    await tester.pumpAndSettle();
  }

  LpgCalculationResult calculationAt(DateTime cylinderStartedAt) {
    return LpgCalculationIntegration.fromOnboarding(
      cylinderSizeLabel: '${configuration.cylinderSizeKg} kg',
      periods: configuration.periods,
      elapsedDays: LpgElapsedTimeCalculator.elapsedDays(
        cylinderStartedAt: cylinderStartedAt,
        currentTime: now,
      ),
    );
  }
}

void main() {
  final now = DateTime.utc(2026, 8, 30, 9);

  setUp(() {
    SharedPreferences.setMockInitialValues({'accepted_terms_version': '1.0'});
  });

  Future<_RefillHarness> createHarness(WidgetTester tester) async {
    return _RefillHarness(await SharedPreferences.getInstance(), now);
  }

  LpgCalculationResult currentCalculation(WidgetTester tester) {
    final dashboard = tester.widget<DashboardScreen>(
      find.byType(DashboardScreen),
    );
    return dashboard.calculationResultListenable!.value!;
  }

  testWidgets(
    'a depleted cylinder refills to 100% and preserves its configuration',
    (tester) async {
      final harness = await createHarness(tester);
      final depletedStart = now.subtract(const Duration(days: 100));
      await harness.pumpApp(tester, cylinderStartedAt: depletedStart);

      expect(find.text('0%'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('dashboard-refill-button')));
      await tester.pumpAndSettle();

      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Approximately 38 days left'), findsOneWidget);
      expect(harness.startTimeStorage.restore(), now);
      expect(harness.notificationService.dismissals, 1);
      expect(harness.notificationService.delivered, isEmpty);

      final calculation = currentCalculation(tester);
      expect(calculation.estimatedConsumedMinutes, 0);
      expect(
        calculation.remainingMinutes,
        calculation.availableCylinderMinutes,
      );
      expect(calculation.elapsedDays, 0);

      final savedConfiguration = harness.configurationStorage.restore()!;
      expect(
        savedConfiguration.cylinderSizeKg,
        _RefillHarness.configuration.cylinderSizeKg,
      );
      expect(
        savedConfiguration.periods.keys,
        _RefillHarness.configuration.periods.keys,
      );
      final savedActivity = savedConfiguration.periods['Breakfast']!.single;
      expect(savedActivity.activityName, 'Tea/Coffee');
      expect(savedActivity.quantity, 2);
      expect(savedActivity.minutesPerOccurrence, 5);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Estimated cooking time remaining'), findsOneWidget);
      expect(find.text('Approximately 38 days left'), findsOneWidget);
      expect(find.text('2 kg'), findsOneWidget);
    },
  );

  testWidgets(
    'a partially depleted cylinder refills and consumes gas from the new timestamp',
    (tester) async {
      final harness = await createHarness(tester);
      final previousStart = now.subtract(const Duration(days: 10));
      await harness.pumpApp(tester, cylinderStartedAt: previousStart);

      expect(find.text('73%'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('dashboard-refill-button')));
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      expect(currentCalculation(tester).estimatedConsumedMinutes, 0);
      expect(harness.startTimeStorage.restore(), now);

      harness.now = now.add(const Duration(days: 10));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('73%'), findsOneWidget);
      expect(currentCalculation(tester).estimatedConsumedMinutes, 100);
      expect(harness.startTimeStorage.restore(), now);

      final restoredStart = harness.startTimeStorage.restore()!;
      final restoredConfiguration = harness.configurationStorage.restore()!;
      await tester.pumpWidget(const SizedBox.shrink());
      await harness.pumpApp(
        tester,
        cylinderStartedAt: restoredStart,
        restoreStoredState: true,
      );

      expect(find.text('73%'), findsOneWidget);
      expect(currentCalculation(tester).estimatedConsumedMinutes, 100);
      expect(restoredConfiguration.cylinderSizeKg, 2);
      expect(restoredConfiguration.periods['Breakfast']!.single.quantity, 2);
    },
  );

  testWidgets('rapid refill taps perform only one refill operation', (
    tester,
  ) async {
    final harness = await createHarness(tester);
    await harness.pumpApp(
      tester,
      cylinderStartedAt: now.subtract(const Duration(days: 100)),
    );

    harness.startTimeStorage.saveCalls = 0;
    final dismissalCompleter = Completer<void>();
    harness.notificationService.dismissalCompleter = dismissalCompleter;
    final refillButton = find.byKey(const ValueKey('dashboard-refill-button'));
    await tester.tap(refillButton);
    await tester.pump();
    await tester.tap(refillButton);
    expect(harness.startTimeStorage.saveCalls, 1);
    dismissalCompleter.complete();
    await tester.pumpAndSettle();

    expect(harness.startTimeStorage.saveCalls, 1);
    expect(harness.startTimeStorage.restore(), now);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('a failed timestamp save leaves the displayed cycle unchanged', (
    tester,
  ) async {
    final harness = await createHarness(tester);
    final previousStart = now.subtract(const Duration(days: 10));
    await harness.pumpApp(tester, cylinderStartedAt: previousStart);
    harness.startTimeStorage.shouldFailWrites = true;

    await tester.tap(find.byKey(const ValueKey('dashboard-refill-button')));
    await tester.pumpAndSettle();

    expect(find.text('73%'), findsOneWidget);
    expect(harness.startTimeStorage.restore(), previousStart);
    expect(
      find.text('Could not save cylinder information. Please try again.'),
      findsOneWidget,
    );
    expect(currentCalculation(tester).estimatedConsumedMinutes, 100);
  });

  testWidgets(
    'editing setup retains its old cycle, while Refill independently starts a new one',
    (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final harness = await createHarness(tester);
      final depletedStart = now.subtract(const Duration(days: 100));
      await harness.pumpApp(tester, cylinderStartedAt: depletedStart);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit setup'));
      await tester.pumpAndSettle();

      for (var step = 0; step < 3; step++) {
        await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
      await tester.pumpAndSettle();
      expect(find.text('0%'), findsOneWidget);
      expect(harness.startTimeStorage.restore(), depletedStart);

      await tester.tap(find.byKey(const ValueKey('dashboard-refill-button')));
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      expect(harness.startTimeStorage.restore(), now);
    },
  );
}
