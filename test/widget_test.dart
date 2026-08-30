import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';
import 'package:lpg_cylinder_estimator/main.dart';

void main() {
  testWidgets('Cylinder size selection screen renders and supports one selection', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Go to Setup'));
    await tester.pumpAndSettle();

    expect(find.text('Select your cylinder size'), findsOneWidget);
    expect(find.text('2 kg'), findsOneWidget);
    expect(find.text('3 kg'), findsOneWidget);
    expect(find.text('5 kg'), findsOneWidget);
    expect(find.text('9 kg'), findsOneWidget);
    expect(find.text('14 kg'), findsOneWidget);
    expect(find.text('19 kg'), findsOneWidget);

    await tester.tap(find.text('9 kg'));
    await tester.pumpAndSettle();

    expect(find.text('9 kg'), findsOneWidget);
    expect(find.text('2 kg'), findsOneWidget);
  });

  testWidgets('Cooking activity selection requires one activity per selected period', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Go to Setup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9 kg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Breakfast'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Select activities for each cooking period'), findsOneWidget);
    expect(find.text('Tea/Coffee'), findsOneWidget);
    expect(find.text('Meal'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);

    final continueFinder = find.widgetWithText(ElevatedButton, 'Continue');
    expect(tester.widget<ElevatedButton>(continueFinder).onPressed, isNull);

    await tester.tap(find.text('Tea/Coffee'));
    await tester.pumpAndSettle();

    expect(tester.widget<ElevatedButton>(continueFinder).onPressed, isNotNull);
  });

  testWidgets('Duration and quantity inputs require valid values before continuing', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Go to Setup'));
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

    expect(find.text('Enter usage for each selected activity'), findsOneWidget);

    final continueFinder = find.widgetWithText(ElevatedButton, 'Continue');
    expect(tester.widget<ElevatedButton>(continueFinder).onPressed, isNull);

    await tester.enterText(find.byKey(const ValueKey('Breakfast_Tea/Coffee_quantity')), '2');
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(continueFinder).onPressed, isNull);

    await tester.enterText(find.byKey(const ValueKey('Breakfast_Tea/Coffee_minutes')), '10');
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(continueFinder).onPressed, isNotNull);
  });

  testWidgets('Continue on the inputs screen runs the calculator without navigating away', (WidgetTester tester) async {
    final routeArgs = {
      'selectedCylinderSize': '9 kg',
      'selectedCookingPeriods': ['Breakfast'],
      'selectedActivities': {
        'Breakfast': ['Tea/Coffee', 'Meal'],
      },
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  settings: RouteSettings(arguments: routeArgs),
                  builder: (_) => const DurationAndQuantityInputScreen(),
                ),
              );
            },
            child: const Text('Open input screen'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open input screen'));
    await tester.pumpAndSettle();

    final textFields = find.byType(TextFormField);
    expect(textFields, findsNWidgets(3));

    await tester.enterText(textFields.at(0), '2');
    await tester.pumpAndSettle();
    await tester.enterText(textFields.at(1), '5');
    await tester.pumpAndSettle();
    await tester.enterText(textFields.at(2), '15');
    await tester.pumpAndSettle();

    final continueFinder = find.widgetWithText(ElevatedButton, 'Continue');
    expect(tester.widget<ElevatedButton>(continueFinder).onPressed, isNotNull);

    await tester.tap(continueFinder);
    await tester.pumpAndSettle();

    expect(find.text('Enter usage for each selected activity'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });

  test('integration helper builds the 9kg / 60-minute calculation result', () {
    final result = LpgCalculationIntegration.fromOnboarding(
      cylinderSizeLabel: '9 kg',
      periods: {
        'Breakfast': [
          const LpgActivityInput.teaCoffee(quantity: 2, minutesPerOccurrence: 5.0),
          const LpgActivityInput.meal(durationMinutes: 15.0),
        ],
        'Supper': [
          const LpgActivityInput.meal(durationMinutes: 25.0),
          const LpgActivityInput.water(durationMinutes: 10.0),
        ],
      },
    );

    expect(result.availableCylinderMinutes, closeTo(1687.5, 0.0001));
    expect(result.totalDailyUsageMinutes, closeTo(60.0, 0.0001));
    expect(result.usageByPeriod['Breakfast'], closeTo(25.0, 0.0001));
    expect(result.usageByPeriod['Supper'], closeTo(35.0, 0.0001));
  });
}
