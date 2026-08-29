import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
