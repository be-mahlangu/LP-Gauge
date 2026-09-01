import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:lpg_cylinder_estimator/active_cylinder_configuration.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_error_handling.dart';

class ActiveCylinderConfigurationStorage {
  const ActiveCylinderConfigurationStorage(this._preferences);

  static const String key = 'active_cylinder_configuration';
  static const int _version = 1;
  static const Set<String> _supportedPeriods = {
    'Breakfast',
    'Lunch',
    'Dinner',
    'Supper',
  };
  static const Set<String> _supportedActivities = {
    'Tea/Coffee',
    'Meal',
    'Water',
  };

  final SharedPreferences _preferences;

  /// Saves the active cylinder configuration.
  /// Throws [StorageException] if the save fails.
  Future<void> save(ActiveCylinderConfiguration configuration) async {
    try {
      final data = <String, dynamic>{
        'version': _version,
        'cylinderSizeKg': configuration.cylinderSizeKg,
        'periods': {
          for (final entry in configuration.periods.entries)
            entry.key: entry.value.map(_activityToJson).toList(),
        },
      };

      await _preferences.setString(key, jsonEncode(data));
    } catch (e) {
      LpgErrorLogger.logException('ActiveCylinderConfigurationStorage.save', e as Exception);
      throw StorageException(
        userMessage: 'Could not save your gas usage configuration. Please try again.',
        technicalMessage: 'Failed to save cylinder configuration: $e',
      );
    }
  }

  /// Restores the active cylinder configuration.
  /// Returns null if not found or if the stored value is corrupted.
  /// Does not throw; gracefully handles errors by returning null.
  ActiveCylinderConfiguration? restore() {
    try {
      final serialized = _preferences.getString(key);
      if (serialized == null) {
        return null;
      }

      final decoded = jsonDecode(serialized);
      return _configurationFromJson(decoded);
    } on FormatException catch (e) {
      LpgErrorLogger.logTechnicalError(
        'ActiveCylinderConfigurationStorage.restore',
        'Invalid JSON format in storage: $e',
      );
      return null;
    } on TypeError catch (e) {
      LpgErrorLogger.logTechnicalError(
        'ActiveCylinderConfigurationStorage.restore',
        'Type mismatch in stored configuration: $e',
      );
      return null;
    } on ArgumentError catch (e) {
      LpgErrorLogger.logTechnicalError(
        'ActiveCylinderConfigurationStorage.restore',
        'Invalid argument in stored configuration: $e',
      );
      return null;
    } catch (e) {
      LpgErrorLogger.logException('ActiveCylinderConfigurationStorage.restore', e as Exception);
      return null;
    }
  }

  /// Clears the stored configuration.
  /// Does not throw; gracefully handles errors.
  Future<void> clear() async {
    try {
      await _preferences.remove(key);
    } catch (e) {
      LpgErrorLogger.logException('ActiveCylinderConfigurationStorage.clear', e as Exception);
      // Don't throw; best-effort clear operation.
    }
  }

  Map<String, dynamic> _activityToJson(LpgActivityInput activity) {
    activity.validate();

    switch (activity.activityName) {
      case 'Tea/Coffee':
        return {
          'activityType': activity.activityName,
          'quantity': activity.quantity,
          'minutesPerOccurrence': activity.minutesPerOccurrence,
        };
      case 'Meal':
      case 'Water':
        return {
          'activityType': activity.activityName,
          'durationMinutes': activity.durationMinutes,
        };
      default:
        throw ArgumentError.value(activity.activityName, 'activityName');
    }
  }

  ActiveCylinderConfiguration? _configurationFromJson(Object? decoded) {
    if (decoded is! Map<String, dynamic> || decoded.length != 3) {
      return null;
    }
    if (decoded['version'] != _version) {
      return null;
    }

    final cylinderSize = decoded['cylinderSizeKg'];
    final periodsValue = decoded['periods'];
    if (cylinderSize is! num || periodsValue is! Map<String, dynamic>) {
      return null;
    }

    final cylinderSizeKg = cylinderSize.toDouble();
    if (!kSupportedCylinderCapacitiesKg.contains(cylinderSizeKg) || periodsValue.isEmpty) {
      return null;
    }

    final periods = <String, List<LpgActivityInput>>{};
    for (final entry in periodsValue.entries) {
      if (!_supportedPeriods.contains(entry.key) || entry.value is! List<dynamic>) {
        return null;
      }

      final activityJson = entry.value as List<dynamic>;
      if (activityJson.isEmpty) {
        return null;
      }

      final activities = <LpgActivityInput>[];
      for (final value in activityJson) {
        final activity = _activityFromJson(value);
        if (activity == null) {
          return null;
        }
        activities.add(activity);
      }
      periods[entry.key] = activities;
    }

    return ActiveCylinderConfiguration(
      cylinderSizeKg: cylinderSizeKg,
      periods: periods,
    );
  }

  LpgActivityInput? _activityFromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      return null;
    }

    final activityType = value['activityType'];
    if (activityType is! String || !_supportedActivities.contains(activityType)) {
      return null;
    }

    switch (activityType) {
      case 'Tea/Coffee':
        if (value.length != 3) {
          return null;
        }
        final quantity = value['quantity'];
        final minutes = value['minutesPerOccurrence'];
        if (quantity is! num || quantity <= 0 || quantity != quantity.toInt() || minutes is! num || minutes <= 0) {
          return null;
        }
        return LpgActivityInput.teaCoffee(
          quantity: quantity.toInt(),
          minutesPerOccurrence: minutes.toDouble(),
        );
      case 'Meal':
        return _durationActivity(value, isMeal: true);
      case 'Water':
        return _durationActivity(value, isMeal: false);
      default:
        return null;
    }
  }

  LpgActivityInput? _durationActivity(Map<String, dynamic> value, {required bool isMeal}) {
    if (value.length != 2) {
      return null;
    }
    final duration = value['durationMinutes'];
    if (duration is! num || duration <= 0) {
      return null;
    }

    if (isMeal) {
      return LpgActivityInput.meal(durationMinutes: duration.toDouble());
    }
    return LpgActivityInput.water(durationMinutes: duration.toDouble());
  }
}
