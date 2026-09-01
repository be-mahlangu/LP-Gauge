// Error handling and validation utilities for the LPG Cylinder Estimator app.

/// Custom exceptions for application-specific errors.
abstract class LpgException implements Exception {
  LpgException(this.userMessage, this.technicalMessage);

  /// Message suitable for displaying to the user.
  final String userMessage;

  /// Technical details for logging.
  final String technicalMessage;

  @override
  String toString() => 'LpgException: $userMessage';
}

/// Raised when required user input is missing or invalid.
class MissingInputException extends LpgException {
  MissingInputException({
    required String userMessage,
    String? technicalMessage,
  }) : super(userMessage, technicalMessage ?? userMessage);
}

/// Raised when cooking time input is invalid (zero, negative, or malformed).
class InvalidCookingTimeException extends LpgException {
  InvalidCookingTimeException({
    required String userMessage,
    String? technicalMessage,
  }) : super(userMessage, technicalMessage ?? userMessage);
}

/// Raised when persisted configuration is invalid or corrupted.
class InvalidConfigurationException extends LpgException {
  InvalidConfigurationException({
    required String userMessage,
    String? technicalMessage,
  }) : super(userMessage, technicalMessage ?? userMessage);
}

/// Raised when no cylinder is configured.
class NoCylinderConfiguredException extends LpgException {
  NoCylinderConfiguredException({
    required String userMessage,
    String? technicalMessage,
  }) : super(userMessage, technicalMessage ?? userMessage);
}

/// Raised when storage operations fail (read or write).
class StorageException extends LpgException {
  StorageException({
    required String userMessage,
    String? technicalMessage,
  }) : super(userMessage, technicalMessage ?? userMessage);
}

/// Validation utilities for user input and configuration.
class LpgInputValidator {
  /// Validates that a cooking time (duration) is positive and non-zero.
  /// Throws [InvalidCookingTimeException] if invalid.
  static double validateDuration(String? input, String activityName) {
    if (input == null || input.trim().isEmpty) {
      throw InvalidCookingTimeException(
        userMessage: '$activityName duration is required.',
        technicalMessage: 'Empty or null duration for $activityName',
      );
    }

    final parsed = double.tryParse(input.trim());
    if (parsed == null) {
      throw InvalidCookingTimeException(
        userMessage: '$activityName duration must be a valid number.',
        technicalMessage: 'Invalid number format: "$input" for $activityName',
      );
    }

    if (parsed <= 0) {
      throw InvalidCookingTimeException(
        userMessage: '$activityName duration must be greater than 0 minutes.',
        technicalMessage: 'Non-positive duration: $parsed for $activityName',
      );
    }

    return parsed;
  }

  /// Validates that a quantity is a positive whole number.
  /// Throws [InvalidCookingTimeException] if invalid.
  static int validateQuantity(String? input, String activityName) {
    if (input == null || input.trim().isEmpty) {
      throw InvalidCookingTimeException(
        userMessage: '$activityName quantity is required.',
        technicalMessage: 'Empty or null quantity for $activityName',
      );
    }

    final parsed = int.tryParse(input.trim());
    if (parsed == null || parsed != double.tryParse(input.trim())) {
      throw InvalidCookingTimeException(
        userMessage: '$activityName quantity must be a whole number.',
        technicalMessage: 'Invalid whole number format: "$input" for $activityName',
      );
    }

    if (parsed <= 0) {
      throw InvalidCookingTimeException(
        userMessage: '$activityName quantity must be greater than 0.',
        technicalMessage: 'Non-positive quantity: $parsed for $activityName',
      );
    }

    return parsed;
  }

  /// Validates that at least one period is selected.
  /// Throws [MissingInputException] if none selected.
  static void validatePeriodsSelected(List<String> periods) {
    if (periods.isEmpty) {
      throw MissingInputException(
        userMessage: 'Please select at least one cooking period.',
        technicalMessage: 'No cooking periods selected',
      );
    }
  }

  /// Validates that all required activities are configured for a period.
  /// Throws [MissingInputException] if activities missing.
  static void validateActivitiesConfigured(
    String period,
    Map<String, List<String>> selectedActivities,
  ) {
    final activities = selectedActivities[period];
    if (activities == null || activities.isEmpty) {
      throw MissingInputException(
        userMessage: 'Please select at least one activity for $period.',
        technicalMessage: 'No activities selected for period: $period',
      );
    }
  }

  /// Validates that all activities have complete input values.
  /// Throws [MissingInputException] or [InvalidCookingTimeException] if invalid.
  static void validateActivityInputComplete(
    String period,
    String activity,
    Map<String, String?> inputs,
  ) {
    if (activity == 'Tea/Coffee') {
      final quantity = inputs['quantity'];
      final minutes = inputs['minutesPerOccurrence'];

      if (quantity == null || quantity.trim().isEmpty) {
        throw MissingInputException(
          userMessage: 'Please enter quantity for $activity in $period.',
          technicalMessage: 'Missing quantity for Tea/Coffee in $period',
        );
      }

      if (minutes == null || minutes.trim().isEmpty) {
        throw MissingInputException(
          userMessage: 'Please enter minutes per occurrence for $activity in $period.',
          technicalMessage: 'Missing minutes for Tea/Coffee in $period',
        );
      }

      // Validate the values
      validateQuantity(quantity, 'Tea/Coffee quantity');
      validateDuration(minutes, 'Tea/Coffee duration');
    } else if (activity == 'Meal' || activity == 'Water') {
      final duration = inputs['duration'];

      if (duration == null || duration.trim().isEmpty) {
        throw MissingInputException(
          userMessage: 'Please enter duration for $activity in $period.',
          technicalMessage: 'Missing duration for $activity in $period',
        );
      }

      validateDuration(duration, '$activity duration');
    }
  }
}

/// Utility for logging technical errors.
class LpgErrorLogger {
  static void logTechnicalError(String context, String message) {
    // In a production app, this would send to a remote logging service.
    // For now, we just print to console in debug mode.
    // ignore: avoid_print
    print('[LPG_ERROR] $context: $message');
  }

  static void logException(String context, Exception exception) {
    // ignore: avoid_print
    print('[LPG_EXCEPTION] $context: $exception');
  }
}
