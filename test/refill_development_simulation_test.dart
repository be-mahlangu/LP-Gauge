// Temporary development-only simulation. Uses in-memory preferences so it
// cannot read or overwrite a user's saved cylinder data.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lpg_cylinder_estimator/active_cylinder_configuration.dart';
import 'package:lpg_cylinder_estimator/active_cylinder_configuration_storage.dart';
import 'package:lpg_cylinder_estimator/cylinder_start_time_storage.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';
import 'package:lpg_cylinder_estimator/lpg_elapsed_time_calculator.dart';
import 'package:lpg_cylinder_estimator/main.dart';
import 'package:lpg_cylinder_estimator/widgets/lpg_custom_cylinder.dart';

void main() {
  testWidgets(
    'development simulation refills a historically depleted cylinder',
    (tester) async {
      const configuration = ActiveCylinderConfiguration(
        cylinderSizeKg: 2,
        periods: {
          'Breakfast': [
            LpgActivityInput.teaCoffee(quantity: 2, minutesPerOccurrence: 5),
          ],
        },
      );
      final simulatedNow = DateTime.utc(2026, 11, 15, 12);
      final historicalStart = simulatedNow.subtract(const Duration(days: 100));

      SharedPreferences.setMockInitialValues({'accepted_terms_version': '1.0'});
      final preferences = await SharedPreferences.getInstance();
      final startTimeStorage = CylinderStartTimeStorage(preferences);
      final configurationStorage = ActiveCylinderConfigurationStorage(
        preferences,
      );
      await startTimeStorage.save(historicalStart);
      await configurationStorage.save(configuration);

      final initialCalculation = LpgCalculationIntegration.fromOnboarding(
        cylinderSizeLabel: '${configuration.cylinderSizeKg} kg',
        periods: configuration.periods,
        elapsedDays: LpgElapsedTimeCalculator.elapsedDays(
          cylinderStartedAt: historicalStart,
          currentTime: simulatedNow,
        ),
      );
      expect(initialCalculation.remainingPercentage, 0);

      await tester.pumpWidget(
        MyApp(
          preferences: preferences,
          startTimeStorage: startTimeStorage,
          configurationStorage: configurationStorage,
          initialCylinderStartedAt: historicalStart,
          initialConfiguration: configuration,
          initialCalculation: initialCalculation,
          now: () => simulatedNow,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0%'), findsOneWidget);
      expect(
        tester
            .widget<LpgCustomCylinder>(find.byType(LpgCustomCylinder))
            .fillPercentage,
        0,
      );

      await tester.tap(find.byKey(const ValueKey('dashboard-refill-button')));
      await tester.pumpAndSettle();

      expect(find.text('100%'), findsOneWidget);
      expect(
        tester
            .widget<LpgCustomCylinder>(find.byType(LpgCustomCylinder))
            .fillPercentage,
        100,
      );
      expect(startTimeStorage.restore(), simulatedNow);

      final savedConfiguration = configurationStorage.restore()!;
      expect(savedConfiguration.cylinderSizeKg, configuration.cylinderSizeKg);
      expect(savedConfiguration.periods.keys, configuration.periods.keys);
      final savedActivity = savedConfiguration.periods['Breakfast']!.single;
      expect(savedActivity.activityName, 'Tea/Coffee');
      expect(savedActivity.quantity, 2);
      expect(savedActivity.minutesPerOccurrence, 5);
    },
  );
}
