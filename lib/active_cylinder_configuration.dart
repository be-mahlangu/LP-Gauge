import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';

class ActiveCylinderConfiguration {
  const ActiveCylinderConfiguration({
    required this.cylinderSizeKg,
    required this.periods,
  });

  final double cylinderSizeKg;
  final Map<String, List<LpgActivityInput>> periods;
}
