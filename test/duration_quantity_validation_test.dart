import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/lpg_error_handling.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Error validation flow integration tests', () {
    test('zero duration throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateDuration('0', 'Meal'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('greater than 0'),
        )),
      );
    });

    test('negative duration throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateDuration('-5.5', 'Water'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('greater than 0'),
        )),
      );
    });

    test('malformed duration throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateDuration('abc123', 'Meal'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('valid number'),
        )),
      );
    });

    test('empty duration throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateDuration('', 'Water'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('required'),
        )),
      );
    });

    test('zero quantity throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateQuantity('0', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('greater than 0'),
        )),
      );
    });

    test('negative quantity throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateQuantity('-3', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('greater than 0'),
        )),
      );
    });

    test('decimal quantity throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateQuantity('2.5', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('whole number'),
        )),
      );
    });

    test('malformed quantity throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateQuantity('abc', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('whole number'),
        )),
      );
    });

    test('empty quantity throws InvalidCookingTimeException when validated', () {
      expect(
        () => LpgInputValidator.validateQuantity('', 'Tea/Coffee'),
        throwsA(isA<InvalidCookingTimeException>().having(
          (e) => e.userMessage,
          'userMessage',
          contains('required'),
        )),
      );
    });

    test('valid duration is accepted', () {
      expect(
        LpgInputValidator.validateDuration('15.5', 'Meal'),
        15.5,
      );
      expect(
        LpgInputValidator.validateDuration('10', 'Water'),
        10.0,
      );
    });

    test('valid quantity is accepted', () {
      expect(
        LpgInputValidator.validateQuantity('3', 'Tea/Coffee'),
        3,
      );
      expect(
        LpgInputValidator.validateQuantity('1', 'Tea/Coffee'),
        1,
      );
    });

    test('complete activity validation with valid inputs succeeds', () {
      final mealInputs = {'duration': '20.0'};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Meal', mealInputs),
        returnsNormally,
      );

      final teaCoffeeInputs = {
        'quantity': '2',
        'minutesPerOccurrence': '5.0',
      };
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Tea/Coffee', teaCoffeeInputs),
        returnsNormally,
      );
    });

    test('activity validation with invalid duration fails with error message', () {
      final mealInputs = {'duration': '0'};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Meal', mealInputs),
        throwsA(isA<InvalidCookingTimeException>()),
      );
    });

    test('activity validation with invalid quantity fails with error message', () {
      final teaCoffeeInputs = {
        'quantity': '0',
        'minutesPerOccurrence': '5.0',
      };
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Tea/Coffee', teaCoffeeInputs),
        throwsA(isA<InvalidCookingTimeException>()),
      );
    });

    test('activity validation with missing quantity fails with error message', () {
      final teaCoffeeInputs = {
        'minutesPerOccurrence': '5.0',
      };
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Tea/Coffee', teaCoffeeInputs),
        throwsA(isA<MissingInputException>()),
      );
    });

    test('activity validation with missing duration fails with error message', () {
      final mealInputs = <String, String?>{};
      expect(
        () => LpgInputValidator.validateActivityInputComplete('Breakfast', 'Meal', mealInputs),
        throwsA(isA<MissingInputException>()),
      );
    });
  });

  group('Validation error scenarios - all invalid inputs throw', () {
    // Comprehensive test ensuring all invalid input types are caught

    final invalidDurations = [
      ('0', 'zero'),
      ('-1', 'negative'),
      ('-99.5', 'negative decimal'),
      ('abc', 'non-numeric'),
      ('12.34.56', 'malformed'),
      ('', 'empty'),
      ('   ', 'whitespace'),
      (null, 'null'),
    ];

    for (final (duration, description) in invalidDurations) {
      test('duration = $description throws error', () {
        expect(
          () => LpgInputValidator.validateDuration(duration, 'Test'),
          throwsA(isA<InvalidCookingTimeException>()),
          reason: 'Duration "$description" should throw InvalidCookingTimeException',
        );
      });
    }

    final invalidQuantities = [
      ('0', 'zero'),
      ('-1', 'negative'),
      ('2.5', 'decimal'),
      ('1.0', 'decimal representation'),
      ('abc', 'non-numeric'),
      ('12 34', 'malformed with space'),
      ('', 'empty'),
      (null, 'null'),
    ];

    for (final (quantity, description) in invalidQuantities) {
      test('quantity = $description throws error', () {
        expect(
          () => LpgInputValidator.validateQuantity(quantity, 'Test'),
          throwsA(isA<InvalidCookingTimeException>()),
          reason: 'Quantity "$description" should throw InvalidCookingTimeException',
        );
      });
    }
  });

  group('Valid input scenarios - all valid inputs accepted', () {
    // Comprehensive test ensuring valid inputs are accepted

    final validDurations = [
      ('0.1', 0.1),
      ('1', 1.0),
      ('1.5', 1.5),
      ('10', 10.0),
      ('99.99', 99.99),
      (' 5.0 ', 5.0),
    ];

    for (final (durationStr, expectedValue) in validDurations) {
      test('duration = "$durationStr" is accepted', () {
        expect(
          LpgInputValidator.validateDuration(durationStr, 'Test'),
          expectedValue,
          reason: 'Duration "$durationStr" should be accepted',
        );
      });
    }

    final validQuantities = [
      ('1', 1),
      ('2', 2),
      ('10', 10),
      ('100', 100),
      (' 5 ', 5),
    ];

    for (final (quantityStr, expectedValue) in validQuantities) {
      test('quantity = "$quantityStr" is accepted', () {
        expect(
          LpgInputValidator.validateQuantity(quantityStr, 'Test'),
          expectedValue,
          reason: 'Quantity "$quantityStr" should be accepted',
        );
      });
    }
  });
}
