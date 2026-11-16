import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lpg_cylinder_estimator/widgets/lpg_custom_cylinder.dart';
import 'package:lpg_cylinder_estimator/main.dart';
import 'package:lpg_cylinder_estimator/widgets/lpg_cylinder_gauge.dart';

void main() {
  test('gauge clamps values below zero and above 100', () {
    expect(LpgCylinderGauge.clampFillPercentage(-10), 0.0);
    expect(LpgCylinderGauge.clampFillPercentage(0), 0.0);
    expect(LpgCylinderGauge.clampFillPercentage(50), 50.0);
    expect(LpgCylinderGauge.clampFillPercentage(100), 100.0);
    expect(LpgCylinderGauge.clampFillPercentage(120), 100.0);
  });

  test('gauge maps clamped percentages to warning states', () {
    expect(LpgCylinderGauge.stateForPercentage(100), LpgGaugeState.normal);
    expect(LpgCylinderGauge.stateForPercentage(50), LpgGaugeState.normal);
    expect(LpgCylinderGauge.stateForPercentage(15.1), LpgGaugeState.normal);
    expect(LpgCylinderGauge.stateForPercentage(15), LpgGaugeState.caution);
    expect(LpgCylinderGauge.stateForPercentage(10), LpgGaugeState.caution);
    expect(LpgCylinderGauge.stateForPercentage(5.1), LpgGaugeState.caution);
    expect(LpgCylinderGauge.stateForPercentage(5), LpgGaugeState.critical);
    expect(LpgCylinderGauge.stateForPercentage(0), LpgGaugeState.critical);
    expect(LpgCylinderGauge.stateForPercentage(-10), LpgGaugeState.critical);
    expect(LpgCylinderGauge.stateForPercentage(120), LpgGaugeState.normal);
  });

  test('gauge maps warning states to the approved fill colors', () {
    expect(
      LpgCylinderGauge.fillColorForState(LpgGaugeState.normal),
      const Color(0xFFEEC033),
    );
    expect(
      LpgCylinderGauge.fillColorForState(LpgGaugeState.caution),
      const Color(0xFFF59E0B),
    );
    expect(
      LpgCylinderGauge.fillColorForState(LpgGaugeState.critical),
      const Color(0xFFDC2626),
    );
  });

  testWidgets(
    'dashboard displays the correct warning text and colour at each threshold',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      LpgCalculationResult resultFor(double percentage) {
        return LpgCalculationResult(
          availableCylinderMinutes: 100.0,
          totalDailyUsageMinutes: 10.0,
          usageByPeriod: const {'Breakfast': 10.0},
          remainingPercentage: percentage,
          estimatedConsumedMinutes: 100.0 - percentage,
          remainingMinutes: percentage,
          elapsedDays: 0.0,
        );
      }

      Future<void> pumpDashboard(double percentage) async {
        await tester.pumpWidget(
          MaterialApp(
            home: DashboardScreen(
              initialCalculationResult: resultFor(percentage),
              initialCylinderSizeKg: 9.0,
            ),
          ),
        );

        await tester.pumpAndSettle();
      }

      await pumpDashboard(25.0);

      expect(find.text('Getting low'), findsOneWidget);

      Text warningText = tester.widget<Text>(find.text('Getting low'));

      expect(warningText.style?.color, const Color(0xFFEEC033));

      await pumpDashboard(15.0);

      expect(find.text('Low'), findsOneWidget);

      warningText = tester.widget<Text>(find.text('Low'));

      expect(warningText.style?.color, const Color(0xFFF59E0B));

      await pumpDashboard(5.0);

      expect(find.text('Critical'), findsOneWidget);

      warningText = tester.widget<Text>(find.text('Critical'));

      expect(warningText.style?.color, const Color(0xFFDC2626));

      await pumpDashboard(25.1);

      expect(find.text('Getting low'), findsNothing);
      expect(find.text('Low'), findsNothing);
      expect(find.text('Critical'), findsNothing);
    },
  );

  testWidgets('gauge renders full, half, and empty states', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                LpgCylinderGauge(fillPercentage: 0),
                LpgCylinderGauge(fillPercentage: 50),
                LpgCylinderGauge(fillPercentage: 100),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byType(LpgCylinderGauge), findsNWidgets(3));
  });

  testWidgets(
    'dashboard still renders the foundation summary values with the gauge',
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

      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
      await tester.pumpAndSettle();

      expect(find.text('LP Gauge'), findsOneWidget);
      expect(find.byType(LpgCustomCylinder), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(find.text('100%'), findsOneWidget);
      expect(find.text('9 kg'), findsOneWidget);
      expect(find.text('Estimated cooking time remaining'), findsOneWidget);
      expect(find.text('Approximately 169 days left'), findsOneWidget);
      expect(find.text('10 minutes/day'), findsOneWidget);
    },
  );
}
