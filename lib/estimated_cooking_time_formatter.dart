import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';

String formatEstimatedCookingTimeRemaining(LpgCalculationResult result) {
  if (result.remainingPercentage <= 0 || result.remainingMinutes <= 0) {
    return '0 minutes left';
  }

  final remainingDays = result.totalDailyUsageMinutes > 0
      ? result.remainingMinutes / result.totalDailyUsageMinutes
      : 0.0;
  final roundedMinutes = (remainingDays * Duration.minutesPerDay).round();
  final estimatedMinutes = roundedMinutes < 1 ? 1 : roundedMinutes;

  if (estimatedMinutes >= Duration.minutesPerDay) {
    final days = (estimatedMinutes / Duration.minutesPerDay).round();
    final unit = days == 1 ? 'day' : 'days';
    return 'Approximately $days $unit left';
  }

  if (estimatedMinutes >= Duration.minutesPerHour) {
    final hours = estimatedMinutes ~/ Duration.minutesPerHour;
    final hourUnit = hours == 1 ? 'hour' : 'hours';
    return 'Approximately $hours $hourUnit left';
  }

  final minuteUnit = estimatedMinutes == 1 ? 'minute' : 'minutes';
  return 'Approximately $estimatedMinutes $minuteUnit left';
}
