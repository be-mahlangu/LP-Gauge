import 'package:flutter_test/flutter_test.dart';
import 'package:lpg_cylinder_estimator/lpg_error_handling.dart';

void main() {
  group('LpgInputValidator.validateDuration', () {
    test('accepts positive decimal numbers', () {
      expect(LpgInputValidator.validateDuration('5.5', 'Test'), 5.5);
      expect(LpgInputValidator.validateDuration('10', 'Test'), 10.0);
      expect(LpgInputValidator.validateDuration(' 15.0 ', 'Test'), 15.0);
    });

    test('rejects zero', () {
      expect(
        () => LpgInputValidator.validateDuration('0', 'Meal'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Meal duration must be greater than 0 minutes.',
        )),
      );
    });

    test('rejects negative numbers', () {
      expect(
        () => LpgInputValidator.validateDuration('-5', 'Water'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Water duration must be greater than 0 minutes.',
        )),
      );
    });

    test('rejects non-numeric input', () {
      expect(
        () => LpgInputValidator.validateDuration('abc', 'Test'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Test duration must be a valid number.',
        )),
      );
    });

    test('rejects empty or null input', () {
      expect(
        () => LpgInputValidator.validateDuration('', 'Meal'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Meal duration is required.',
        )),
      );

      expect(
        () => LpgInputValidator.validateDuration(null, 'Water'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Water duration is required.',
        )),
      );
    });

    test('rejects whitespace-only input', () {
      expect(
        () => LpgInputValidator.validateDuration('   ', 'Test'),
        throwsA(isA<InvalidCookingTimeException>()),
      );
    });
  });

  group('LpgInputValidator.validateQuantity', () {
    test('accepts positive whole numbers', () {
      expect(LpgInputValidator.validateQuantity('1', 'Tea/Coffee'), 1);
      expect(LpgInputValidator.validateQuantity('5', 'Tea/Coffee'), 5);
      expect(LpgInputValidator.validateQuantity(' 10 ', 'Tea/Coffee'), 10);
    });

    test('rejects zero', () {
      expect(
        () => LpgInputValidator.validateQuantity('0', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Tea/Coffee quantity must be greater than 0.',
        )),
      );
    });

    test('rejects negative numbers', () {
      expect(
        () => LpgInputValidator.validateQuantity('-1', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Tea/Coffee quantity must be greater than 0.',
        )),
      );
    });

    test('rejects decimal numbers', () {
      expect(
        () => LpgInputValidator.validateQuantity('2.5', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Tea/Coffee quantity must be a whole number.',
        )),
      );
    });

    test('rejects non-numeric input', () {
      expect(
        () => LpgInputValidator.validateQuantity('abc', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Tea/Coffee quantity must be a whole number.',
        )),
      );
    });

    test('rejects empty or null input', () {
      expect(
        () => LpgInputValidator.validateQuantity('', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Tea/Coffee quantity is required.',
        )),
      );

      expect(
        () => LpgInputValidator.validateQuantity(null, 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Tea/Coffee quantity is required.',
        )),
      );
    });
  });

  group('LpgInputValidator.validatePeriodsSelected', () {
    test('accepts non-empty period lists', () {
      expect(
        () => LpgInputValidator.validatePeriodsSelected(['Breakfast']),
        returnsNormally,
      );
      expect(
        () => LpgInputValidator.validatePeriodsSelected(['Breakfast', 'Dinner']),
        returnsNormally,
      );
    });

    test('rejects empty period list', () {
      expect(
        () => LpgInputValidator.validatePeriodsSelected([]),
        throwsA(isA<MissingInputException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Please select at least one cooking period.',
        )),
      );
    });
  });

  group('LpgInputValidator.validateActivitiesConfigured', () {
    test('accepts when activities exist for period', () {
      final selectedActivities = <String, List<String>>{
        'Breakfast': ['Tea/Coffee', 'Meal'],
      };
      expect(
        () => LpgInputValidator.validateActivitiesConfigured('Breakfast', selectedActivities),
        returnsNormally,
      );
    });

    test('rejects when no activities for period', () {
      final selectedActivities = <String, List<String>>{
        'Breakfast': [],
      };
      expect(
        () => LpgInputValidator.validateActivitiesConfigured('Breakfast', selectedActivities),
        throwsA(isA<MissingInputException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Please select at least one activity for Breakfast.',
        )),
      );
    });

    test('rejects when period not in selectedActivities', () {
      final selectedActivities = <String, List<String>>{};
      expect(
        () => LpgInputValidator.validateActivitiesConfigured('Breakfast', selectedActivities),
        throwsA(isA<MissingInputException>().having(
          (e) => e.userMessage,
          'userMessage',
          'Please select at least one activity for Breakfast.',
        )),
      );
    });
  });

  group('LpgInputValidator.validateActivityInputComplete', () {
    test('accepts complete Tea/Coffee input', () {
      final inputs = {
        'quantity': '2',
        'minutesPerOccurrence': '5.0',
      };
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Tea/Coffee', inputs),
        returnsNormally,
      );
    });

    test('accepts complete Meal input', () {
      final inputs = {'duration': '15.0'};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Meal', inputs),
        returnsNormally,
      );
    });

    test('accepts complete Water input', () {
      final inputs = {'duration': '10.0'};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Water', inputs),
        returnsNormally,
      );
    });

    test('rejects Tea/Coffee with missing quantity', () {
      final inputs = {'minutesPerOccurrence': '5.0'};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Tea/Coffee', inputs),
        throwsA(isA<MissingInputException>()),
      );
    });

    test('rejects Tea/Coffee with missing minutes', () {
      final inputs = {'quantity': '2'};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Tea/Coffee', inputs),
        throwsA(isA<MissingInputException>()),
      );
    });

    test('rejects Meal with missing duration', () {
      final inputs = <String, String?>{};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Meal', inputs),
        throwsA(isA<MissingInputException>()),
      );
    });

    test('rejects Tea/Coffee with invalid quantity', () {
      final inputs = {
        'quantity': '0',
        'minutesPerOccurrence': '5.0',
      };
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Tea/Coffee', inputs),
        throwsA(isA<InvalidCookingTimeException>()),
      );
    });

    test('rejects Meal with invalid duration', () {
      final inputs = {'duration': '-5'};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Meal', inputs),
        throwsA(isA<InvalidCookingTimeException>()),
      );
    });
  });

  group('Error exception types', () {
    test('MissingInputException has user and technical messages', () {
      final exc = MissingInputException(
        userMessage: 'User facing message',
        technicalMessage: 'Technical details',
      );
      expect(exc.userMessage, 'User facing message');
      expect(exc.technicalMessage, 'Technical details');
    });

    test('InvalidCookingTimeException has user and technical messages', () {
      final exc = InvalidCookingTimeException(
        userMessage: 'Duration must be positive',
        technicalMessage: 'Received negative value',
      );
      expect(exc.userMessage, 'Duration must be positive');
      expect(exc.technicalMessage, 'Received negative value');
    });

    test('StorageException has user and technical messages', () {
      final exc = StorageException(
        userMessage: 'Could not save data',
        technicalMessage: 'SharedPreferences.setString failed',
      );
      expect(exc.userMessage, 'Could not save data');
      expect(exc.technicalMessage, 'SharedPreferences.setString failed');
    });
  });
}
