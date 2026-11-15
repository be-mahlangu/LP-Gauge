import 'package:shared_preferences/shared_preferences.dart';
import 'lpg_error_handling.dart';

class CylinderStartTimeStorage {
  const CylinderStartTimeStorage(this._preferences);

  static const String key = 'cylinder_started_at';

  final SharedPreferences _preferences;

  /// Saves the cylinder start time.
  /// Throws [StorageException] if the save fails.
  Future<void> save(DateTime cylinderStartedAt) async {
    try {
      final serialized = cylinderStartedAt.toUtc().toIso8601String();
      final saved = await _preferences.setString(key, serialized);
      if (!saved) {
        throw Exception(
          'SharedPreferences did not persist the cylinder start time.',
        );
      }
    } catch (e) {
      LpgErrorLogger.logTechnicalError(
        'CylinderStartTimeStorage.save',
        e.toString(),
      );
      throw StorageException(
        userMessage: 'Could not save cylinder information. Please try again.',
        technicalMessage: 'Failed to save cylinder start time: $e',
      );
    }
  }

  /// Restores the cylinder start time.
  /// Returns null if not found or if the stored value is corrupted.
  /// Does not throw; gracefully handles errors by returning null.
  DateTime? restore() {
    try {
      final serialized = _preferences.getString(key);
      if (serialized == null) {
        return null;
      }

      return DateTime.parse(serialized).toUtc();
    } on FormatException catch (e) {
      LpgErrorLogger.logTechnicalError(
        'CylinderStartTimeStorage.restore',
        'Invalid date format in storage: $e',
      );
      return null;
    } catch (e) {
      LpgErrorLogger.logException(
        'CylinderStartTimeStorage.restore',
        e as Exception,
      );
      return null;
    }
  }

  /// Clears the stored cylinder start time.
  /// Does not throw; gracefully handles errors.
  Future<void> clear() async {
    try {
      await _preferences.remove(key);
    } catch (e) {
      LpgErrorLogger.logException(
        'CylinderStartTimeStorage.clear',
        e as Exception,
      );
      // Don't throw; best-effort clear operation.
    }
  }
}
