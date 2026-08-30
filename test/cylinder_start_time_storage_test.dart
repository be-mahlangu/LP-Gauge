import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/cylinder_start_time_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves a timestamp as UTC ISO-8601 and restores the same instant', () async {
    final preferences = await SharedPreferences.getInstance();
    const storageKey = CylinderStartTimeStorage.key;
    final storage = CylinderStartTimeStorage(preferences);
    final localTimestamp = DateTime(2026, 8, 30, 14, 45).toLocal();

    await storage.save(localTimestamp);

    expect(preferences.getString(storageKey), localTimestamp.toUtc().toIso8601String());
    expect(storage.restore(), localTimestamp.toUtc());
  });

  test('returns null when the timestamp is missing', () async {
    final preferences = await SharedPreferences.getInstance();

    expect(CylinderStartTimeStorage(preferences).restore(), isNull);
  });

  test('returns null for an invalid stored timestamp', () async {
    SharedPreferences.setMockInitialValues({
      CylinderStartTimeStorage.key: 'not-a-date',
    });
    final preferences = await SharedPreferences.getInstance();

    expect(CylinderStartTimeStorage(preferences).restore(), isNull);
  });

  test('a second save replaces the first timestamp', () async {
    final preferences = await SharedPreferences.getInstance();
    final storage = CylinderStartTimeStorage(preferences);
    final first = DateTime.utc(2026, 8, 30, 8);
    final second = DateTime.utc(2026, 8, 31, 8);

    await storage.save(first);
    await storage.save(second);

    expect(storage.restore(), second);
  });

  test('saving and restoring do not depend on the real clock', () async {
    final preferences = await SharedPreferences.getInstance();
    final storage = CylinderStartTimeStorage(preferences);
    final fixedTimestamp = DateTime.utc(2020, 1, 2, 3, 4, 5, 678);

    await storage.save(fixedTimestamp);

    expect(storage.restore(), fixedTimestamp);
  });
}