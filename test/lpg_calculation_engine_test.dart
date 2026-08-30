import 'package:flutter_test/flutter_test.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';

void main() {
  group('cylinder capacity conversion', () {
    test('returns the expected available minutes for each supported cylinder capacity', () {
      final expected = <double, double>{
        2.0: 375.0,
        3.0: 562.5,
        5.0: 937.5,
        9.0: 1687.5,
        14.0: 2625.0,
        19.0: 3562.5,
      };

      for (final entry in expected.entries) {
        expect(
          LpgCalculationEngine.availableMinutesForCylinder(entry.key),
          closeTo(entry.value, 0.0001),
        );
      }
    });

    test('rejects unsupported cylinder capacities', () {
      expect(
        () => LpgCalculationEngine.availableMinutesForCylinder(7.0),
        throwsArgumentError,
      );
    });
  });

  group('activity minute calculations', () {
    test('Tea/Coffee multiplies quantity by minutes per occurrence', () {
      expect(
        LpgCalculationEngine.teaCoffeeMinutes(2, 5.0),
        10.0,
      );
    });

    test('Meal uses the entered duration in minutes', () {
      expect(
        LpgCalculationEngine.mealMinutes(15.0),
        15.0,
      );
    });

    test('Water uses the entered duration in minutes', () {
      expect(
        LpgCalculationEngine.waterMinutes(10.0),
        10.0,
      );
    });
  });

  group('daily usage totals', () {
    test('sums all configured activities across multiple cooking periods', () {
      const input = LpgDailyUsageInput(
        cylinderSizeKg: 9.0,
        periods: {
          'Breakfast': [
            LpgActivityInput.teaCoffee(quantity: 2, minutesPerOccurrence: 5.0),
            LpgActivityInput.meal(durationMinutes: 15.0),
          ],
          'Supper': [
            LpgActivityInput.meal(durationMinutes: 25.0),
            LpgActivityInput.water(durationMinutes: 10.0),
          ],
        },
      );

      expect(LpgCalculationEngine.totalDailyMinutes(input), 60.0);
    });

    test('handles several selected periods with independent totals', () {
      const input = LpgDailyUsageInput(
        cylinderSizeKg: 5.0,
        periods: {
          'Breakfast': [
            LpgActivityInput.teaCoffee(quantity: 1, minutesPerOccurrence: 8.0),
          ],
          'Dinner': [
            LpgActivityInput.water(durationMinutes: 12.0),
            LpgActivityInput.meal(durationMinutes: 20.0),
          ],
        },
      );

      expect(LpgCalculationEngine.totalDailyMinutes(input), 40.0);
    });
  });

  group('remaining gas percentage calculations', () {
    test('returns 100 percent at day zero', () {
      expect(
        LpgCalculationEngine.remainingGasPercentage(
          totalCylinderMinutes: 1000.0,
          totalDailyUsageMinutes: 100.0,
          elapsedDays: 0.0,
        ),
        100.0,
      );
    });

    test('reduces remaining percentage correctly for partial consumption', () {
      expect(
        LpgCalculationEngine.remainingGasPercentage(
          totalCylinderMinutes: 1000.0,
          totalDailyUsageMinutes: 100.0,
          elapsedDays: 2.0,
        ),
        80.0,
      );
    });

    test('supports the 50 percent reference case', () {
      expect(
        LpgCalculationEngine.remainingGasPercentage(
          totalCylinderMinutes: 1000.0,
          totalDailyUsageMinutes: 100.0,
          elapsedDays: 5.0,
        ),
        50.0,
      );
    });

    test('returns 0 percent when the cylinder is fully consumed', () {
      expect(
        LpgCalculationEngine.remainingGasPercentage(
          totalCylinderMinutes: 1000.0,
          totalDailyUsageMinutes: 100.0,
          elapsedDays: 10.0,
        ),
        0.0,
      );
    });

    test('clamps beyond-capacity depletion to 0 percent', () {
      expect(
        LpgCalculationEngine.remainingGasPercentage(
          totalCylinderMinutes: 1000.0,
          totalDailyUsageMinutes: 100.0,
          elapsedDays: 20.0,
        ),
        0.0,
      );
    });

    test('rejects negative elapsed days', () {
      expect(
        () => LpgCalculationEngine.remainingGasPercentage(
          totalCylinderMinutes: 1000.0,
          totalDailyUsageMinutes: 100.0,
          elapsedDays: -1.0,
        ),
        throwsArgumentError,
      );
    });

    test('rejects invalid cylinder minute totals', () {
      expect(
        () => LpgCalculationEngine.remainingGasPercentage(
          totalCylinderMinutes: 0.0,
          totalDailyUsageMinutes: 100.0,
          elapsedDays: 1.0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('invalid direct engine inputs', () {
    test('rejects zero quantity for Tea/Coffee', () {
      expect(
        () => LpgCalculationEngine.teaCoffeeMinutes(0, 5.0),
        throwsArgumentError,
      );
    });

    test('rejects negative quantity for Tea/Coffee', () {
      expect(
        () => LpgCalculationEngine.teaCoffeeMinutes(-1, 5.0),
        throwsArgumentError,
      );
    });

    test('rejects zero minutes per occurrence for Tea/Coffee', () {
      expect(
        () => LpgCalculationEngine.teaCoffeeMinutes(2, 0.0),
        throwsArgumentError,
      );
    });

    test('rejects negative meal duration', () {
      expect(
        () => LpgCalculationEngine.mealMinutes(-5.0),
        throwsArgumentError,
      );
    });

    test('rejects zero water duration', () {
      expect(
        () => LpgCalculationEngine.waterMinutes(0.0),
        throwsArgumentError,
      );
    });

    test('rejects invalid activity objects directly', () {
      const activity = LpgActivityInput.meal(durationMinutes: 0.0);
      expect(() => activity.minutesUsed(), throwsArgumentError);
    });
  });
}
