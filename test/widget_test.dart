import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';
import 'package:lpg_cylinder_estimator/main.dart';

void main() {
  testWidgets(
    'Cylinder size selection screen renders and supports one selection',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
      await tester.pumpAndSettle();

      expect(find.text('What size is your gas cylinder?'), findsOneWidget);
      expect(find.text('2 kg'), findsOneWidget);
      expect(find.text('3 kg'), findsOneWidget);
      expect(find.text('5 kg'), findsOneWidget);
      expect(find.text('9 kg'), findsOneWidget);

      await tester.tap(find.text('9 kg'));
      await tester.pumpAndSettle();

      expect(find.text('9 kg'), findsOneWidget);
      expect(find.text('2 kg'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('14 kg'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('14 kg'), findsOneWidget);
      expect(find.text('19 kg'), findsOneWidget);
    },
  );

  testWidgets(
    'Cooking activity selection requires one activity per selected period',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'accepted_terms_version': '1.0'});

      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(MyApp(preferences: preferences));

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('welcome-setup-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('2 kg'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Breakfast'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('What do you normally cook or heat?'), findsOneWidget);
      expect(find.text('Tea/Coffee'), findsOneWidget);
      expect(find.text('Meal'), findsOneWidget);
      expect(find.text('Water'), findsOneWidget);

      final continueFinder = find.widgetWithText(ElevatedButton, 'Continue');
      expect(tester.widget<ElevatedButton>(continueFinder).onPressed, isNull);

      await tester.tap(find.text('Tea/Coffee'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<ElevatedButton>(continueFinder).onPressed,
        isNotNull,
      );
    },
  );

  testWidgets(
    'Duration and quantity inputs require valid values before continuing',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'accepted_terms_version': '1.0'});

      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(MyApp(preferences: preferences));

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('welcome-setup-button')));
      await tester.pumpAndSettle();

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

      expect(
        find.text('How long does each activity normally take?'),
        findsOneWidget,
      );

      // Button is now enabled when structure is valid (activities selected),
      // regardless of field values. Errors are shown when Continue is clicked.
      final continueFinder = find.widgetWithText(ElevatedButton, 'Continue');
      expect(
        tester.widget<ElevatedButton>(continueFinder).onPressed,
        isNotNull,
      );

      // Clicking Continue with empty values should show an error dialog
      await tester.tap(continueFinder);
      await tester.pumpAndSettle();

      // Verify error dialog appears
      expect(find.byType(AlertDialog), findsOneWidget);
      // The error message should be about missing quantity
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text && widget.data?.contains('quantity') == true,
        ),
        findsWidgets,
      );

      // Close the error dialog
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Enter valid values
      await tester.enterText(
        find.byKey(const ValueKey('Breakfast_Tea/Coffee_quantity')),
        '2',
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('Breakfast_Tea/Coffee_minutes')),
        '10',
      );
      await tester.pumpAndSettle();

      // Button should still be enabled
      expect(
        tester.widget<ElevatedButton>(continueFinder).onPressed,
        isNotNull,
      );
    },
  );

  testWidgets(
    'Continue on the inputs screen navigates to the dashboard with the calculated result',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({'accepted_terms_version': '1.0'});

      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(MyApp(preferences: preferences));

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('welcome-setup-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('9 kg'));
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

      final textFields = find.byType(TextFormField);
      expect(textFields, findsNWidgets(2));

      await tester.enterText(textFields.at(0), '2');
      await tester.pumpAndSettle();
      await tester.enterText(textFields.at(1), '5');
      await tester.pumpAndSettle();

      final continueFinder = find.widgetWithText(ElevatedButton, 'Continue');
      expect(
        tester.widget<ElevatedButton>(continueFinder).onPressed,
        isNotNull,
      );

      await tester.tap(continueFinder);
      await tester.pumpAndSettle();

      expect(find.text('LP Gauge'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(find.text('9 kg'), findsOneWidget);

      expect(
        find.byKey(const ValueKey('dashboard-feedback-button')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('dashboard-tips-button')));
      await tester.pumpAndSettle();

      expect(find.text('Tips'), findsOneWidget);
      expect(find.text('Improve your estimate'), findsOneWidget);
      expect(find.text('Choose the correct cylinder size'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Usage details'), findsOneWidget);

      await tester.tap(find.text('Edit setup'));
      await tester.pumpAndSettle();

      expect(find.text('What size is your gas cylinder?'), findsOneWidget);

      final editSetupStep1Continue = find.widgetWithText(
        ElevatedButton,
        'Continue',
      );

      expect(
        tester.widget<ElevatedButton>(editSetupStep1Continue).onPressed,
        isNotNull,
      );

      await tester.tap(editSetupStep1Continue);
      await tester.pumpAndSettle();

      expect(find.text('When do you normally use your stove?'), findsOneWidget);

      expect(find.text('Breakfast'), findsOneWidget);

      final editSetupStep2Continue = find.widgetWithText(
        ElevatedButton,
        'Continue',
      );

      expect(
        tester.widget<ElevatedButton>(editSetupStep2Continue).onPressed,
        isNotNull,
      );

      await tester.tap(editSetupStep2Continue);
      await tester.pumpAndSettle();

      expect(find.text('What do you normally cook or heat?'), findsOneWidget);

      final teaCoffeeCheckbox = find.widgetWithText(
        CheckboxListTile,
        'Tea/Coffee',
      );

      expect(teaCoffeeCheckbox, findsOneWidget);

      expect(tester.widget<CheckboxListTile>(teaCoffeeCheckbox).value, isTrue);

      final editSetupStep3Continue = find.widgetWithText(
        ElevatedButton,
        'Continue',
      );

      expect(
        tester.widget<ElevatedButton>(editSetupStep3Continue).onPressed,
        isNotNull,
      );

      await tester.tap(editSetupStep3Continue);
      await tester.pumpAndSettle();

      final restoredInputFields = find.byType(TextFormField);

      expect(restoredInputFields, findsNWidgets(2));

      expect(
        tester
            .widget<TextFormField>(restoredInputFields.at(0))
            .controller
            ?.text,
        '2',
      );

      expect(
        tester
            .widget<TextFormField>(restoredInputFields.at(1))
            .controller
            ?.text,
        '5',
      );

      await tester.enterText(restoredInputFields.at(0), '3');
      await tester.pumpAndSettle();

      final editSetupStep4Continue = find.widgetWithText(
        ElevatedButton,
        'Continue',
      );

      expect(
        tester.widget<ElevatedButton>(editSetupStep4Continue).onPressed,
        isNotNull,
      );

      await tester.tap(editSetupStep4Continue);
      await tester.pumpAndSettle();

      expect(find.text('LP Gauge'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Dashboard Page 1 remains usable on a compact screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'accepted_terms_version': '1.0'});

    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(MyApp(preferences: preferences));

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('welcome-setup-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('9 kg'));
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

    final textFields = find.byType(TextFormField);

    await tester.enterText(textFields.at(0), '2');
    await tester.enterText(textFields.at(1), '5');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();

    expect(find.text('LP Gauge'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard-next-page')), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Dashboard renders the 9kg reference summary from the existing calculation result',
    (WidgetTester tester) async {
      final result = LpgCalculationIntegration.fromOnboarding(
        cylinderSizeLabel: '9 kg',
        periods: {
          'Breakfast': [
            const LpgActivityInput.teaCoffee(
              quantity: 2,
              minutesPerOccurrence: 5.0,
            ),
            const LpgActivityInput.meal(durationMinutes: 15.0),
          ],
          'Supper': [
            const LpgActivityInput.meal(durationMinutes: 25.0),
            const LpgActivityInput.water(durationMinutes: 10.0),
          ],
        },
        elapsedDays: 0.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          routes: {
            '/dashboard': (context) =>
                DashboardScreen(key: const ValueKey('dashboard-screen')),
          },
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed(
                  '/dashboard',
                  arguments: {
                    'selectedCylinderSizeKg': 9.0,
                    'calculationResult': result,
                  },
                );
              },
              child: const Text('Open dashboard'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open dashboard'));
      await tester.pumpAndSettle();

      expect(find.text('LP Gauge'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(find.text('100%'), findsOneWidget);
      expect(find.text('9 kg'), findsOneWidget);
      expect(find.text('Approximately 28 days left'), findsOneWidget);
      expect(find.text('1 hour/day'), findsOneWidget);
    },
  );

  testWidgets('App opens Setup when no active cylinder is configured', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

    await tester.pumpAndSettle();

    expect(find.text('Setup'), findsOneWidget);
    expect(find.text('What size is your gas cylinder?'), findsOneWidget);
    expect(find.text('Step 1 of 4'), findsOneWidget);
  });

  testWidgets('Welcome Tips button opens the Tips screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: const WelcomeScreen(),
        routes: {'/tips': (context) => const TipsScreen()},
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('welcome-tips-button')), findsOneWidget);

    expect(
      find.byKey(const ValueKey('welcome-feedback-button')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('welcome-tips-button')));
    await tester.pumpAndSettle();

    expect(find.text('Tips'), findsOneWidget);
    expect(find.text('Improve your estimate'), findsOneWidget);
    expect(find.text('Choose the correct cylinder size'), findsOneWidget);
    expect(find.text('Update your setup when habits change'), findsOneWidget);
  });

  test('integration helper builds the 9kg / 60-minute calculation result', () {
    final result = LpgCalculationIntegration.fromOnboarding(
      cylinderSizeLabel: '9 kg',
      periods: {
        'Breakfast': [
          const LpgActivityInput.teaCoffee(
            quantity: 2,
            minutesPerOccurrence: 5.0,
          ),
          const LpgActivityInput.meal(durationMinutes: 15.0),
        ],
        'Supper': [
          const LpgActivityInput.meal(durationMinutes: 25.0),
          const LpgActivityInput.water(durationMinutes: 10.0),
        ],
      },
      elapsedDays: 0.0,
    );

    expect(result.availableCylinderMinutes, closeTo(1687.5, 0.0001));
    expect(result.totalDailyUsageMinutes, closeTo(60.0, 0.0001));
    expect(result.remainingPercentage, closeTo(100.0, 0.0001));
    expect(result.estimatedConsumedMinutes, closeTo(0.0, 0.0001));
    expect(result.usageByPeriod['Breakfast'], closeTo(25.0, 0.0001));
    expect(result.usageByPeriod['Supper'], closeTo(35.0, 0.0001));
  });
}
