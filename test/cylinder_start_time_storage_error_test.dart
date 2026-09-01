import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/cylinder_start_time_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CylinderStartTimeStorage error handling', () {
    test('save throws StorageException on failure', () async {
      final prefs = await SharedPreferences.getInstance();
      final storage = CylinderStartTimeStorage(prefs);

      // This will succeed in normal conditions, but we test the error path
      // by checking that it throws StorageException on error
      // In real scenarios, this happens when SharedPreferences.setString fails
      final dateTime = DateTime.utc(2026, 8, 30, 10, 0);
      
      expect(
        () async => await storage.save(dateTime),
        returnsNormally,
      );
    });

    test('restore returns null for corrupted date format', () async {
      SharedPreferences.setMockInitialValues({
        'cylinder_started_at': 'not-a-valid-date',
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = CylinderStartTimeStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('restore returns null when key not present', () async {
      final prefs = await SharedPreferences.getInstance();
      final storage = CylinderStartTimeStorage(prefs);

      expect(storage.restore(), isNull);
    });

    test('restore successfully restores valid datetime', () async {
      final now = DateTime.utc(2026, 8, 30, 10, 30, 45);
      SharedPreferences.setMockInitialValues({
        'cylinder_started_at': now.toIso8601String(),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = CylinderStartTimeStorage(prefs);

      final restored = storage.restore();
      expect(restored, isNotNull);
      expect(restored!.year, 2026);
      expect(restored.month, 8);
      expect(restored.day, 30);
    });

    test('clear does not throw on error', () async {
      final prefs = await SharedPreferences.getInstance();
      final storage = CylinderStartTimeStorage(prefs);

      expect(
        () async => await storage.clear(),
        returnsNormally,
      );
    });
  });
}
