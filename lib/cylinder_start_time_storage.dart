import 'package:shared_preferences/shared_preferences.dart';

class CylinderStartTimeStorage {
  const CylinderStartTimeStorage(this._preferences);

  static const String key = 'cylinder_started_at';

  final SharedPreferences _preferences;

  Future<void> save(DateTime cylinderStartedAt) {
    final serialized = cylinderStartedAt.toUtc().toIso8601String();
    return _preferences.setString(key, serialized);
  }

  DateTime? restore() {
    final serialized = _preferences.getString(key);
    if (serialized == null) {
      return null;
    }

    try {
      return DateTime.parse(serialized).toUtc();
    } on FormatException {
      return null;
    }
  }
}
