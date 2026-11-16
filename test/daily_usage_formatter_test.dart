import 'package:flutter_test/flutter_test.dart';
import 'package:lpg_cylinder_estimator/daily_usage_formatter.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';

void main() {
  group('daily usage formatting', () {
    test('keeps usage below 60 minutes in minutes', () {
      expect(formatDailyUsageDuration(15), '15 minutes');
      expect(formatDailyUsageDuration(45), '45 minutes');
      expect(formatDailyUsageDuration(59), '59 minutes');
    });

    test('formats exactly 60 minutes as one hour', () {
      expect(formatDailyUsageDuration(60), '1 hour');
    });

    test('formats hours and remaining minutes', () {
      expect(formatDailyUsageDuration(61), '1 hour and 1 minute');
      expect(formatDailyUsageDuration(90), '1 hour and 30 minutes');
      expect(formatDailyUsageDuration(113), '1 hour and 53 minutes');
      expect(formatDailyUsageDuration(185), '3 hours and 5 minutes');
    });

    test('formats exact hour multiples without a zero-minute remainder', () {
      expect(formatDailyUsageDuration(120), '2 hours');
    });

    test('uses singular and plural time units correctly', () {
      expect(formatDailyUsageDuration(121), '2 hours and 1 minute');
      expect(formatDailyUsageDuration(62), '1 hour and 2 minutes');
    });

    test('rounds fractional displayed remainders and carries into hours', () {
      expect(formatDailyUsageDuration(61.5), '1 hour and 2 minutes');
      expect(formatDailyUsageDuration(119.7), '2 hours');
    });

    test('formats zero daily usage as zero minutes', () {
      expect(formatDailyUsageDuration(0), '0 minutes');
    });
  });

  test('formatting does not change the calculated daily usage value', () {
    final result = LpgCalculationIntegration.fromOnboarding(
      cylinderSizeLabel: '2 kg',
      periods: const {
        'Breakfast': [LpgActivityInput.meal(durationMinutes: 113)],
      },
      elapsedDays: 0,
    );

    expect(result.totalDailyUsageMinutes, 113);
    expect(
      formatDailyUsageDuration(result.totalDailyUsageMinutes),
      '1 hour and 53 minutes',
    );
    expect(LpgCalculationEngine.availableMinutesForCylinder(2), 375);
  });
}
