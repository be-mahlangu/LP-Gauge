import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lpg_cylinder_estimator/estimated_cooking_time_formatter.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';
import 'package:lpg_cylinder_estimator/main.dart';

void main() {
  LpgCalculationResult resultFor({
    required double remainingMinutes,
    required double totalDailyUsageMinutes,
    double? remainingPercentage,
  }) {
    return LpgCalculationResult(
      availableCylinderMinutes: 1000,
      totalDailyUsageMinutes: totalDailyUsageMinutes,
      usageByPeriod: const {},
      remainingPercentage:
          remainingPercentage ?? (remainingMinutes > 0 ? 100 : 0),
      estimatedConsumedMinutes: 1000 - remainingMinutes,
      remainingMinutes: remainingMinutes,
      elapsedDays: 0,
    );
  }

  LpgCalculationResult resultForCalendarMinutes(int minutes) {
    const dailyUsageMinutes = 60.0;
    return resultFor(
      remainingMinutes: dailyUsageMinutes * minutes / Duration.minutesPerDay,
      totalDailyUsageMinutes: dailyUsageMinutes,
    );
  }

  group('estimated cooking time formatting', () {
    test('uses the existing daily-use model for estimates over one day', () {
      final result = resultFor(
        remainingMinutes: 120,
        totalDailyUsageMinutes: 60,
      );

      expect(
        formatEstimatedCookingTimeRemaining(result),
        'Approximately 2 days left',
      );
    });

    test('keeps estimates of 24 hours or more in approximate days', () {
      expect(
        formatEstimatedCookingTimeRemaining(resultForCalendarMinutes(120 * 60)),
        'Approximately 5 days left',
      );
      expect(
        formatEstimatedCookingTimeRemaining(resultForCalendarMinutes(72 * 60)),
        'Approximately 3 days left',
      );
      expect(
        formatEstimatedCookingTimeRemaining(resultForCalendarMinutes(24 * 60)),
        'Approximately 1 day left',
      );
    });

    test('formats estimates below 24 hours using whole hours only', () {
      expect(
        formatEstimatedCookingTimeRemaining(
          resultForCalendarMinutes(21 * 60 + 54),
        ),
        'Approximately 21 hours left',
      );
      expect(
        formatEstimatedCookingTimeRemaining(resultForCalendarMinutes(12 * 60)),
        'Approximately 12 hours left',
      );
      expect(
        formatEstimatedCookingTimeRemaining(
          resultForCalendarMinutes(5 * 60 + 45),
        ),
        'Approximately 5 hours left',
      );
      expect(
        formatEstimatedCookingTimeRemaining(
          resultForCalendarMinutes(1 * 60 + 30),
        ),
        'Approximately 1 hour left',
      );
    });

    test('formats exactly 60 minutes as one hour', () {
      expect(
        formatEstimatedCookingTimeRemaining(resultForCalendarMinutes(60)),
        'Approximately 1 hour left',
      );
    });

    test('formats estimates below 60 minutes in minutes', () {
      expect(
        formatEstimatedCookingTimeRemaining(resultForCalendarMinutes(59)),
        'Approximately 59 minutes left',
      );
      expect(
        formatEstimatedCookingTimeRemaining(resultForCalendarMinutes(35)),
        'Approximately 35 minutes left',
      );
      expect(
        formatEstimatedCookingTimeRemaining(resultForCalendarMinutes(1)),
        'Approximately 1 minute left',
      );
    });

    test('shows zero minutes for a fully depleted cylinder', () {
      final depletedResult = resultFor(
        remainingMinutes: 0,
        totalDailyUsageMinutes: 60,
        remainingPercentage: 0,
      );

      expect(
        formatEstimatedCookingTimeRemaining(depletedResult),
        '0 minutes left',
      );
    });
  });

  testWidgets('Usage Details displays converted time at phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: DashboardScreen(
          initialCalculationResult: resultForCalendarMinutes(23 * 60 + 30),
          initialCylinderSizeKg: 2,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dashboard-next-page')));
    await tester.pumpAndSettle();

    expect(find.text('Estimated cooking time remaining'), findsOneWidget);
    expect(
      find.text('Approximately 23 hours and 30 minutes left'),
      findsNothing,
    );
    expect(find.text('Approximately 23 hours left'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('preserves the existing cylinder consumption calculation', () {
    const dailyUsage = LpgDailyUsageInput(
      cylinderSizeKg: 2,
      periods: {
        'Breakfast': [LpgActivityInput.meal(durationMinutes: 60)],
      },
    );
    final availableMinutes = LpgCalculationEngine.availableMinutesForCylinder(
      2,
    );
    final result = LpgCalculationIntegration.fromOnboarding(
      cylinderSizeLabel: '2 kg',
      periods: dailyUsage.periods,
      elapsedDays: 4.25,
    );

    expect(availableMinutes, 375);
    expect(result.totalDailyUsageMinutes, 60);
    expect(result.remainingMinutes, 120);
    expect(
      formatEstimatedCookingTimeRemaining(result),
      'Approximately 2 days left',
    );
  });
}
