import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';

class LpgCalculationResult {
  const LpgCalculationResult({
    required this.availableCylinderMinutes,
    required this.totalDailyUsageMinutes,
    required this.usageByPeriod,
    required this.remainingPercentage,
    required this.estimatedConsumedMinutes,
    required this.remainingMinutes,
    required this.elapsedDays,
  });

  final double availableCylinderMinutes;
  final double totalDailyUsageMinutes;
  final Map<String, double> usageByPeriod;
  final double remainingPercentage;
  final double estimatedConsumedMinutes;
  final double remainingMinutes;
  final double elapsedDays;
}

class LpgCalculationIntegration {
  static LpgCalculationResult fromOnboarding({
    required String cylinderSizeLabel,
    required Map<String, List<LpgActivityInput>> periods,
    required double elapsedDays,
  }) {
    final numericCylinderSize = _parseCylinderSize(cylinderSizeLabel);
    final dailyUsageInput = LpgDailyUsageInput(
      cylinderSizeKg: numericCylinderSize,
      periods: periods,
    );

    final availableCylinderMinutes = LpgCalculationEngine.availableMinutesForCylinder(numericCylinderSize);
    final usageByPeriod = LpgCalculationEngine.totalMinutesByPeriod(dailyUsageInput);
    final totalDailyUsageMinutes = LpgCalculationEngine.totalDailyMinutes(dailyUsageInput);
    final remainingPercentage = LpgCalculationEngine.remainingGasPercentage(
      totalCylinderMinutes: availableCylinderMinutes,
      totalDailyUsageMinutes: totalDailyUsageMinutes,
      elapsedDays: elapsedDays,
    );

    final estimatedConsumedMinutes = LpgCalculationEngine.consumedMinutesForElapsedDays(
      totalDailyUsageMinutes: totalDailyUsageMinutes,
      elapsedDays: elapsedDays,
    );
    final remainingMinutes = LpgCalculationEngine.remainingMinutes(
      totalCylinderMinutes: availableCylinderMinutes,
      consumedMinutes: estimatedConsumedMinutes,
    );

    return LpgCalculationResult(
      availableCylinderMinutes: availableCylinderMinutes,
      totalDailyUsageMinutes: totalDailyUsageMinutes,
      usageByPeriod: usageByPeriod,
      remainingPercentage: remainingPercentage,
      estimatedConsumedMinutes: estimatedConsumedMinutes,
      remainingMinutes: remainingMinutes,
      elapsedDays: elapsedDays,
    );
  }

  static double _parseCylinderSize(String cylinderSizeLabel) {
    final cleaned = cylinderSizeLabel.trim();
    final valueText = cleaned.replaceAll(RegExp(r'[^0-9.]'), '');

    if (valueText.isEmpty) {
      throw ArgumentError.value(cylinderSizeLabel, 'cylinderSizeLabel', 'Unsupported cylinder size label.');
    }

    final parsed = double.tryParse(valueText);
    if (parsed == null) {
      throw ArgumentError.value(cylinderSizeLabel, 'cylinderSizeLabel', 'Unsupported cylinder size label.');
    }

    return parsed;
  }
}
