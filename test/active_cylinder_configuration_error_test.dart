import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/active_cylinder_configuration.dart';
import 'package:lpg_cylinder_estimator/active_cylinder_configuration_storage.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ActiveCylinderConfigurationStorage - Invalid configuration handling', () {
    test('returns null for missing configuration', () async {
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for malformed JSON', () async {
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': 'not valid json {',
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for unsupported cylinder size', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 7.0, // Not in supported list
        'periods': {
          'Breakfast': [
            {
              'activityType': 'Meal',
              'durationMinutes': 15.0,
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for unsupported period', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {
          'Brunch': [ // Not in supported periods
            {
              'activityType': 'Meal',
              'durationMinutes': 15.0,
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for unsupported activity type', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {
          'Breakfast': [
            {
              'activityType': 'Unknown', // Unsupported activity
              'durationMinutes': 15.0,
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for zero duration activity', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {
          'Breakfast': [
            {
              'activityType': 'Meal',
              'durationMinutes': 0.0, // Invalid: zero duration
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for negative duration activity', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {
          'Breakfast': [
            {
              'activityType': 'Water',
              'durationMinutes': -10.0, // Invalid: negative duration
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for Tea/Coffee with zero quantity', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {
          'Breakfast': [
            {
              'activityType': 'Tea/Coffee',
              'quantity': 0, // Invalid: zero quantity
              'minutesPerOccurrence': 5.0,
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for Tea/Coffee with zero minutes', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {
          'Breakfast': [
            {
              'activityType': 'Tea/Coffee',
              'quantity': 2,
              'minutesPerOccurrence': 0.0, // Invalid: zero minutes
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for Tea/Coffee with decimal quantity', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {
          'Breakfast': [
            {
              'activityType': 'Tea/Coffee',
              'quantity': 2.5, // Invalid: decimal quantity
              'minutesPerOccurrence': 5.0,
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for empty periods map', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {}, // Empty: at least one period required
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for period with no activities', () async {
      final data = {
        'version': 1,
        'cylinderSizeKg': 9.0,
        'periods': {
          'Breakfast': [], // Empty: at least one activity required per period
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('returns null for unsupported version', () async {
      final data = {
        'version': 2, // Unsupported version
        'cylinderSizeKg': 9.0,
        'periods': {
          'Breakfast': [
            {
              'activityType': 'Meal',
              'durationMinutes': 15.0,
            }
          ]
        },
      };
      SharedPreferences.setMockInitialValues({
        'active_cylinder_configuration': jsonEncode(data),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('successfully restores valid configuration', () async {
      final config = ActiveCylinderConfiguration(
        cylinderSizeKg: 9.0,
        periods: {
          'Breakfast': [
            LpgActivityInput.teaCoffee(quantity: 2, minutesPerOccurrence: 5.0),
            LpgActivityInput.meal(durationMinutes: 15.0),
          ],
        },
      );

      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      await storage.save(config);
      final restored = storage.restore();

      expect(restored, isNotNull);
      expect(restored!.cylinderSizeKg, 9.0);
      expect(restored.periods['Breakfast'], isNotNull);
      expect(restored.periods['Breakfast']!.length, 2);
    });

    test('clear successfully removes configuration', () async {
      final config = ActiveCylinderConfiguration(
        cylinderSizeKg: 5.0,
        periods: {
          'Lunch': [
            LpgActivityInput.water(durationMinutes: 10.0),
          ],
        },
      );

      final prefs = await SharedPreferences.getInstance();
      final storage = ActiveCylinderConfigurationStorage(prefs);

      await storage.save(config);
      expect(storage.restore(), isNotNull);

      await storage.clear();
      expect(storage.restore(), isNull);
    });
  });
}
