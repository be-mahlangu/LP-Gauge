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
