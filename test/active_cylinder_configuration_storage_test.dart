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

  ActiveCylinderConfiguration configuration() {
    return const ActiveCylinderConfiguration(
      cylinderSizeKg: 9.0,
      periods: {
        'Breakfast': [
          LpgActivityInput.teaCoffee(quantity: 2, minutesPerOccurrence: 5.0),
          LpgActivityInput.meal(durationMinutes: 15.0),
          LpgActivityInput.water(durationMinutes: 10.0),
        ],
        'Supper': [
          LpgActivityInput.meal(durationMinutes: 25.0),
        ],
      },
    );
  }

  Future<ActiveCylinderConfigurationStorage> createStorage() async {
    return ActiveCylinderConfigurationStorage(await SharedPreferences.getInstance());
  }

  test('serializes version 1 configuration and restores all inputs', () async {
    final preferences = await SharedPreferences.getInstance();
    final storage = ActiveCylinderConfigurationStorage(preferences);

    await storage.save(configuration());

    final decoded = jsonDecode(preferences.getString(ActiveCylinderConfigurationStorage.key)!);
    expect(decoded['version'], 1);
    expect(decoded['cylinderSizeKg'], 9.0);
    expect(storage.restore()!.periods['Breakfast']!.length, 3);
    expect(storage.restore()!.periods['Breakfast']![0].quantity, 2);
    expect(storage.restore()!.periods['Breakfast']![0].minutesPerOccurrence, 5.0);
    expect(storage.restore()!.periods['Breakfast']![1].durationMinutes, 15.0);
    expect(storage.restore()!.periods['Breakfast']![2].durationMinutes, 10.0);
    expect(storage.restore()!.periods['Supper']![0].durationMinutes, 25.0);
  });

  test('returns null for missing, malformed, unsupported, or partial data', () async {
    final invalidValues = [
      'invalid json',
      jsonEncode({'version': 2, 'cylinderSizeKg': 9.0, 'periods': {}}),
      jsonEncode({'version': 1, 'cylinderSizeKg': 4.0, 'periods': {'Breakfast': []}}),
      jsonEncode({'version': 1, 'cylinderSizeKg': 9.0, 'periods': {'Brunch': []}}),
      jsonEncode({'version': 1, 'cylinderSizeKg': 9.0, 'periods': {'Breakfast': [{}]}}),
      jsonEncode({'version': 1, 'cylinderSizeKg': 9.0, 'periods': {'Breakfast': [{'activityType': 'Unknown'}]}}),
      jsonEncode({'version': 1, 'cylinderSizeKg': 9.0, 'periods': {'Breakfast': [{'activityType': 'Tea/Coffee', 'quantity': 0, 'minutesPerOccurrence': 5} ]}}),
      jsonEncode({'version': 1, 'cylinderSizeKg': 9.0, 'periods': {'Breakfast': [{'activityType': 'Meal', 'durationMinutes': -1} ]}}),
    ];

    for (final value in invalidValues) {
      SharedPreferences.setMockInitialValues({ActiveCylinderConfigurationStorage.key: value});
      final preferences = await SharedPreferences.getInstance();
      expect(ActiveCylinderConfigurationStorage(preferences).restore(), isNull);
    }
  });

  test('saving a second configuration replaces the first and clear removes it', () async {
    final storage = await createStorage();
    await storage.save(configuration());
    await storage.save(const ActiveCylinderConfiguration(cylinderSizeKg: 2.0, periods: {
      'Lunch': [LpgActivityInput.water(durationMinutes: 4.0)],
    }));

    expect(storage.restore()!.cylinderSizeKg, 2.0);
    await storage.clear();
    expect(storage.restore(), isNull);
  });

  test('does not serialize derived calculation values', () async {
    final preferences = await SharedPreferences.getInstance();
    final storage = ActiveCylinderConfigurationStorage(preferences);

    await storage.save(configuration());

    final decoded = jsonDecode(preferences.getString(ActiveCylinderConfigurationStorage.key)!);
    expect(decoded.containsKey('availableCylinderMinutes'), isFalse);
    expect(decoded.containsKey('totalDailyUsageMinutes'), isFalse);
    expect(decoded.containsKey('elapsedDays'), isFalse);
    expect(decoded.containsKey('remainingPercentage'), isFalse);
    expect(decoded.containsKey('remainingMinutes'), isFalse);
    expect(decoded.containsKey('estimatedConsumedMinutes'), isFalse);
  });
}
