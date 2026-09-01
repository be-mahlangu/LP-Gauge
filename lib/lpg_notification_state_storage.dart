import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'lpg_notification_state.dart';
import 'lpg_notification_threshold.dart';
import 'lpg_error_handling.dart';

class LpgNotificationStateStorage {
  const LpgNotificationStateStorage(this._preferences);

  static const String key = 'lpg_notification_state';
  static const int _version = 1;

  final SharedPreferences _preferences;

  /// Saves the notification state.
  /// Does not throw; gracefully handles errors with logging.
  Future<void> save(LpgNotificationState state) async {
    try {
      final data = <String, dynamic>{
        'version': _version,
        'cylinderStartedAt': state.cylinderStartedAt.toUtc().toIso8601String(),
        'deliveredThresholds': state.deliveredThresholds.map((threshold) => threshold.storageValue).toList(),
      };
      await _preferences.setString(key, jsonEncode(data));
    } catch (e) {
      LpgErrorLogger.logException('LpgNotificationStateStorage.save', e as Exception);
      // Don't throw; notification state is not critical to app functionality.
    }
  }

  /// Restores the notification state.
  /// Returns null if not found or if the stored value is corrupted.
  /// Does not throw; gracefully handles errors by returning null.
  LpgNotificationState? restore() {
    try {
      final serialized = _preferences.getString(key);
      if (serialized == null) {
        return null;
      }

      final decoded = jsonDecode(serialized);
      if (decoded is! Map<String, dynamic> || decoded.length != 3 || decoded['version'] != _version) {
        return null;
      }

      final timestamp = decoded['cylinderStartedAt'];
      final values = decoded['deliveredThresholds'];
      if (timestamp is! String || values is! List<dynamic> || values.toSet().length != values.length) {
        return null;
      }

      final cylinderStartedAt = DateTime.parse(timestamp).toUtc();
      final deliveredThresholds = <LpgNotificationThreshold>{};
      for (final value in values) {
        final threshold = LpgNotificationThresholdDetails.fromStorageValue(value);
        if (threshold == null) {
          return null;
        }
        deliveredThresholds.add(threshold);
      }

      return LpgNotificationState(
        cylinderStartedAt: cylinderStartedAt,
        deliveredThresholds: deliveredThresholds,
      );
    } on FormatException catch (e) {
      LpgErrorLogger.logTechnicalError(
        'LpgNotificationStateStorage.restore',
        'Invalid date format in notification state: $e',
      );
      return null;
    } on TypeError catch (e) {
      LpgErrorLogger.logTechnicalError(
        'LpgNotificationStateStorage.restore',
        'Type mismatch in notification state: $e',
      );
      return null;
    } catch (e) {
      LpgErrorLogger.logException('LpgNotificationStateStorage.restore', e as Exception);
      return null;
    }
  }

  /// Clears the stored notification state.
  /// Does not throw; gracefully handles errors.
  Future<void> clear() async {
    try {
      await _preferences.remove(key);
    } catch (e) {
      LpgErrorLogger.logException('LpgNotificationStateStorage.clear', e as Exception);
      // Don't throw; best-effort clear operation.
    }
  }
}
