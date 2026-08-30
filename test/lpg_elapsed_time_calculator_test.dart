import 'package:flutter_test/flutter_test.dart';
import 'package:lpg_cylinder_estimator/lpg_elapsed_time_calculator.dart';

void main() {
  group('LpgElapsedTimeCalculator', () {
    test('returns 0.0 days for equal timestamps', () {
      final start = DateTime(2026, 9, 1, 8, 0, 0);

      expect(
        LpgElapsedTimeCalculator.elapsedDays(
          cylinderStartedAt: start,
          currentTime: start,
        ),
        0.0,
      );
    });

    test('returns 0.5 days for 12 hours', () {
      final start = DateTime(2026, 9, 1, 8, 0, 0);
      final current = DateTime(2026, 9, 1, 20, 0, 0);

      expect(
        LpgElapsedTimeCalculator.elapsedDays(
          cylinderStartedAt: start,
          currentTime: current,
        ),
        0.5,
      );
    });

    test('returns 1.0 day for 24 hours', () {
      final start = DateTime(2026, 9, 1, 8, 0, 0);
      final current = DateTime(2026, 9, 2, 8, 0, 0);

      expect(
        LpgElapsedTimeCalculator.elapsedDays(
          cylinderStartedAt: start,
          currentTime: current,
        ),
        1.0,
      );
    });

    test('returns 1.5 days for 36 hours', () {
      final start = DateTime(2026, 9, 1, 8, 0, 0);
      final current = DateTime(2026, 9, 2, 20, 0, 0);

      expect(
        LpgElapsedTimeCalculator.elapsedDays(
          cylinderStartedAt: start,
          currentTime: current,
        ),
        1.5,
      );
    });

    test('returns 2.5 days for 60 hours', () {
      final start = DateTime(2026, 9, 1, 8, 0, 0);
      final current = DateTime(2026, 9, 3, 20, 0, 0);

      expect(
        LpgElapsedTimeCalculator.elapsedDays(
          cylinderStartedAt: start,
          currentTime: current,
        ),
        2.5,
      );
    });

    test('throws ArgumentError when currentTime is before cylinderStartedAt', () {
      final start = DateTime(2026, 9, 1, 8, 0, 0);
      final current = DateTime(2026, 8, 31, 8, 0, 0);

      expect(
        () => LpgElapsedTimeCalculator.elapsedDays(
          cylinderStartedAt: start,
          currentTime: current,
        ),
        throwsArgumentError,
      );
    });
  });
}
