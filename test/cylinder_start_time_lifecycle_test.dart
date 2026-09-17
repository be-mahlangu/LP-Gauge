import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/active_cylinder_configuration_storage.dart';
import 'package:lpg_cylinder_estimator/cylinder_start_time_storage.dart';
import 'package:lpg_cylinder_estimator/main.dart';

final fixedRestoredTimestamp = DateTime(2026, 8, 1, 9);
final fixedNewTimestamp = DateTime(2026, 8, 30, 9);

Future<void> openDurationInputs(WidgetTester tester) async {
 await tester.tap(find.text('2 kg'));
  await tester.pumpAndSettle();
  
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Breakfast'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tea/Coffee'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('startup restores the existing timestamp and rebuild preserves it', (tester) async {
    final preferences = await SharedPreferences.getInstance();
      await preferences.setString('accepted_terms_version', '1.0');

    final storage = CylinderStartTimeStorage(preferences);
      await storage.save(fixedRestoredTimestamp);

      await tester.pumpWidget(
        MyApp(
          preferences: preferences,
          startTimeStorage: storage,
          initialCylinderStartedAt: storage.restore(),
          now: () => fixedNewTimestamp,
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('welcome-setup-button')),
      );
      await tester.pumpAndSettle();

      await openDurationInputs(tester);

    final durationScreen = tester.widget<DurationAndQuantityInputScreen>(
      find.byType(DurationAndQuantityInputScreen),
    );
    expect(durationScreen.cylinderStartedAt, fixedRestoredTimestamp.toUtc());

    await tester.pump();

    final rebuiltScreen = tester.widget<DurationAndQuantityInputScreen>(
      find.byType(DurationAndQuantityInputScreen),
    );
    expect(rebuiltScreen.cylinderStartedAt, fixedRestoredTimestamp.toUtc());
    expect(storage.restore(), fixedRestoredTimestamp.toUtc());
  });

  testWidgets('legacy timestamp-only onboarding reuses the stored timestamp', (tester) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('accepted_terms_version', '1.0');

    final storage = CylinderStartTimeStorage(preferences);
    await storage.save(fixedRestoredTimestamp);

    await tester.pumpWidget(
      MyApp(
        preferences: preferences,
        startTimeStorage: storage,
        initialCylinderStartedAt: storage.restore(),
        now: () => fixedNewTimestamp,
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('welcome-setup-button')),
    );
    await tester.pumpAndSettle();

    await openDurationInputs(tester);

    await tester.enterText(find.byKey(const ValueKey('Breakfast_Tea/Coffee_quantity')), '2');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('Breakfast_Tea/Coffee_minutes')), '5');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(storage.restore(), fixedRestoredTimestamp.toUtc());
  });

  testWidgets('initial setup without a timestamp captures one timestamp', (tester) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('accepted_terms_version', '1.0');

    final storage = CylinderStartTimeStorage(preferences);

    await tester.pumpWidget(
      MyApp(
        preferences: preferences,
        startTimeStorage: storage,
        configurationStorage: ActiveCylinderConfigurationStorage(preferences),
        now: () => fixedNewTimestamp,
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('welcome-setup-button')),
    );
    await tester.pumpAndSettle();

    await openDurationInputs(tester);

    await tester.enterText(find.byKey(const ValueKey('Breakfast_Tea/Coffee_quantity')), '2');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('Breakfast_Tea/Coffee_minutes')), '5');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(storage.restore(), fixedNewTimestamp.toUtc());
  });

    testWidgets(
      'restored timestamp alone stays in onboarding and does not calculate',
      (tester) async {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString('accepted_terms_version', '1.0');

        final storage = CylinderStartTimeStorage(preferences);
        await storage.save(fixedRestoredTimestamp);

        await tester.pumpWidget(
          MyApp(
            preferences: preferences,
            startTimeStorage: storage,
            initialCylinderStartedAt: storage.restore(),
            now: () => fixedNewTimestamp,
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Welcome to LP Gauge'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('welcome-setup-button')),
          findsOneWidget,
        );
        expect(find.byType(DashboardScreen), findsNothing);
        expect(storage.restore(), fixedRestoredTimestamp.toUtc());
      },
    );
}
