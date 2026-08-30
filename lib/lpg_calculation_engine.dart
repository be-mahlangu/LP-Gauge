const double kLpgConsumptionCoefficientGramsPerHour = 320.0;
final Set<double> kSupportedCylinderCapacitiesKg = {
  2.0,
  3.0,
  5.0,
  9.0,
  14.0,
  19.0,
};

class LpgActivityInput {
  const LpgActivityInput.teaCoffee({
    required this.quantity,
    required this.minutesPerOccurrence,
  })  : activityName = 'Tea/Coffee',
        durationMinutes = null;

  const LpgActivityInput.meal({
    required this.durationMinutes,
  })  : activityName = 'Meal',
        quantity = null,
        minutesPerOccurrence = null;

  const LpgActivityInput.water({
    required this.durationMinutes,
  })  : activityName = 'Water',
        quantity = null,
        minutesPerOccurrence = null;

  final String activityName;
  final int? quantity;
  final double? minutesPerOccurrence;
  final double? durationMinutes;

  void validate() {
    switch (activityName) {
      case 'Tea/Coffee':
        if (quantity == null || quantity! <= 0 || quantity! != quantity!.toDouble()) {
          throw ArgumentError.value(
            quantity,
            'quantity',
            'Tea/Coffee quantity must be a positive whole number greater than 0.',
          );
        }
        if (minutesPerOccurrence == null || minutesPerOccurrence! <= 0) {
          throw ArgumentError.value(
            minutesPerOccurrence,
            'minutesPerOccurrence',
            'Tea/Coffee minutes per occurrence must be greater than 0.',
          );
        }
        return;
      case 'Meal':
      case 'Water':
        if (durationMinutes == null || durationMinutes! <= 0) {
          throw ArgumentError.value(
            durationMinutes,
            'durationMinutes',
            '$activityName duration must be greater than 0.',
          );
        }
        return;
      default:
        throw ArgumentError.value(activityName, 'activityName', 'Unsupported activity type.');
    }
  }

  double minutesUsed() {
    validate();

    switch (activityName) {
      case 'Tea/Coffee':
        return LpgCalculationEngine.teaCoffeeMinutes(quantity!, minutesPerOccurrence!);
      case 'Meal':
        return LpgCalculationEngine.mealMinutes(durationMinutes!);
      case 'Water':
        return LpgCalculationEngine.waterMinutes(durationMinutes!);
      default:
        throw ArgumentError.value(activityName, 'activityName', 'Unsupported activity type.');
    }
  }
}

class LpgDailyUsageInput {
  const LpgDailyUsageInput({
    required this.cylinderSizeKg,
    required this.periods,
  });

  final double cylinderSizeKg;
  final Map<String, List<LpgActivityInput>> periods;
}

class LpgCalculationEngine {
  static double cylinderGramsForKg(double cylinderSizeKg) {
    _validateCylinderSizeKg(cylinderSizeKg);
    return cylinderSizeKg * 1000.0;
  }

  static double availableMinutesForCylinder(double cylinderSizeKg) {
    final grams = cylinderGramsForKg(cylinderSizeKg);
    return (grams / kLpgConsumptionCoefficientGramsPerHour) * 60.0;
  }

  static double teaCoffeeMinutes(int quantity, double minutesPerOccurrence) {
    if (quantity <= 0 || quantity != quantity.toDouble()) {
      throw ArgumentError.value(quantity, 'quantity', 'Tea/Coffee quantity must be a positive whole number greater than 0.');
    }
    if (minutesPerOccurrence <= 0) {
      throw ArgumentError.value(
        minutesPerOccurrence,
        'minutesPerOccurrence',
        'Tea/Coffee minutes per occurrence must be greater than 0.',
      );
    }
    return quantity * minutesPerOccurrence;
  }

  static double mealMinutes(double durationMinutes) {
    if (durationMinutes <= 0) {
      throw ArgumentError.value(durationMinutes, 'durationMinutes', 'Meal duration must be greater than 0.');
    }
    return durationMinutes;
  }

  static double waterMinutes(double durationMinutes) {
    if (durationMinutes <= 0) {
      throw ArgumentError.value(durationMinutes, 'durationMinutes', 'Water duration must be greater than 0.');
    }
    return durationMinutes;
  }

  static double totalDailyMinutes(LpgDailyUsageInput input) {
    final periodTotals = totalMinutesByPeriod(input);
    return periodTotals.values.fold<double>(0.0, (sum, value) => sum + value);
  }

  static Map<String, double> totalMinutesByPeriod(LpgDailyUsageInput input) {
    final totals = <String, double>{};

    for (final entry in input.periods.entries) {
      final totalForPeriod = entry.value.fold<double>(0.0, (sum, activity) => sum + activity.minutesUsed());
      totals[entry.key] = totalForPeriod;
    }

    return totals;
  }

  static double consumedMinutesForElapsedDays({
    required double totalDailyUsageMinutes,
    required double elapsedDays,
  }) {
    if (elapsedDays < 0) {
      throw ArgumentError.value(elapsedDays, 'elapsedDays', 'elapsedDays must be 0 or greater.');
    }

    return totalDailyUsageMinutes * elapsedDays;
  }

  static double remainingMinutes({
    required double totalCylinderMinutes,
    required double consumedMinutes,
  }) {
    if (totalCylinderMinutes <= 0) {
      throw ArgumentError.value(totalCylinderMinutes, 'totalCylinderMinutes', 'totalCylinderMinutes must be greater than 0.');
    }

    return (totalCylinderMinutes - consumedMinutes).clamp(0.0, totalCylinderMinutes);
  }

  static double remainingGasPercentage({
    required double totalCylinderMinutes,
    required double totalDailyUsageMinutes,
    required double elapsedDays,
  }) {
    if (totalCylinderMinutes <= 0) {
      throw ArgumentError.value(totalCylinderMinutes, 'totalCylinderMinutes', 'totalCylinderMinutes must be greater than 0.');
    }

    if (elapsedDays < 0) {
      throw ArgumentError.value(elapsedDays, 'elapsedDays', 'elapsedDays must be 0 or greater.');
    }

    final consumedMinutes = consumedMinutesForElapsedDays(
      totalDailyUsageMinutes: totalDailyUsageMinutes,
      elapsedDays: elapsedDays,
    );
    final remaining = remainingMinutes(
      totalCylinderMinutes: totalCylinderMinutes,
      consumedMinutes: consumedMinutes,
    );

    return ((remaining / totalCylinderMinutes) * 100.0).clamp(0.0, 100.0);
  }

  static void _validateCylinderSizeKg(double cylinderSizeKg) {
    if (!kSupportedCylinderCapacitiesKg.contains(cylinderSizeKg)) {
      throw ArgumentError.value(
        cylinderSizeKg,
        'cylinderSizeKg',
        'Unsupported cylinder capacity. Supported values are 2, 3, 5, 9, 14, and 19 kg.',
      );
    }
  }
}
