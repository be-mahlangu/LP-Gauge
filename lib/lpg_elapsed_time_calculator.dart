class LpgElapsedTimeCalculator {
  static double elapsedDays({
    required DateTime cylinderStartedAt,
    required DateTime currentTime,
  }) {
    if (currentTime.isBefore(cylinderStartedAt)) {
      throw ArgumentError.value(
        currentTime,
        'currentTime',
        'currentTime cannot be before cylinderStartedAt.',
      );
    }

    final difference = currentTime.difference(cylinderStartedAt);
    return difference.inMicroseconds / Duration.microsecondsPerDay;
  }
}
