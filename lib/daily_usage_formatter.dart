String formatDailyUsageDuration(double totalDailyUsageMinutes) {
  if (totalDailyUsageMinutes < Duration.minutesPerHour) {
    return '${_formatMinutes(totalDailyUsageMinutes)} minutes';
  }

  var hours = totalDailyUsageMinutes ~/ Duration.minutesPerHour;
  var minutes = (totalDailyUsageMinutes % Duration.minutesPerHour).round();
  if (minutes == Duration.minutesPerHour) {
    hours++;
    minutes = 0;
  }

  final hourUnit = hours == 1 ? 'hour' : 'hours';
  if (minutes == 0) {
    return '$hours $hourUnit';
  }

  final minuteUnit = minutes == 1 ? 'minute' : 'minutes';
  return '$hours $hourUnit and $minutes $minuteUnit';
}

String _formatMinutes(double minutes) {
  return minutes % 1 == 0 ? minutes.toInt().toString() : minutes.toString();
}
