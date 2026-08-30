import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';

class LpgCalculationResult {
  const LpgCalculationResult({
    required this.availableCylinderMinutes,
    required this.totalDailyUsageMinutes,
    required this.usageByPeriod,
  });

  final double availableCylinderMinutes;
  final double totalDailyUsageMinutes;
  final Map<String, double> usageByPeriod;
}

class LpgCalculationIntegration {
  static LpgCalculationResult fromOnboarding({
    required String cylinderSizeLabel,
    required Map<String, List<LpgActivityInput>> periods,
  }) {
    final numericCylinderSize = _parseCylinderSize(cylinderSizeLabel);
    final dailyUsageInput = LpgDailyUsageInput(
      cylinderSizeKg: numericCylinderSize,
      periods: periods,
    );

    final availableCylinderMinutes = LpgCalculationEngine.availableMinutesForCylinder(numericCylinderSize);
    final usageByPeriod = LpgCalculationEngine.totalMinutesByPeriod(dailyUsageInput);
    final totalDailyUsageMinutes = LpgCalculationEngine.totalDailyMinutes(dailyUsageInput);

    return LpgCalculationResult(
      availableCylinderMinutes: availableCylinderMinutes,
      totalDailyUsageMinutes: totalDailyUsageMinutes,
      usageByPeriod: usageByPeriod,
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
