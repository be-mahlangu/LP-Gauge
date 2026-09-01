import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'lpg_notification_state.dart';
import 'lpg_notification_threshold.dart';

class LpgNotificationStateStorage {
  const LpgNotificationStateStorage(this._preferences);

  static const String key = 'lpg_notification_state';
  static const int _version = 1;

  final SharedPreferences _preferences;

  Future<void> save(LpgNotificationState state) {
    final data = <String, dynamic>{
      'version': _version,
      'cylinderStartedAt': state.cylinderStartedAt.toUtc().toIso8601String(),
      'deliveredThresholds': state.deliveredThresholds.map((threshold) => threshold.storageValue).toList(),
    };
    return _preferences.setString(key, jsonEncode(data));
  }

  LpgNotificationState? restore() {
    final serialized = _preferences.getString(key);
    if (serialized == null) {
      return null;
    }

    try {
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
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> clear() {
    return _preferences.remove(key);
  }
}
