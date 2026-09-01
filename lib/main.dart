import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lpg_cylinder_estimator/active_cylinder_configuration.dart';
import 'package:lpg_cylinder_estimator/active_cylinder_configuration_storage.dart';
import 'package:lpg_cylinder_estimator/cylinder_start_time_storage.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';
import 'package:lpg_cylinder_estimator/lpg_elapsed_time_calculator.dart';
import 'package:lpg_cylinder_estimator/lpg_error_handling.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_coordinator.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_service_factory.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_state_storage.dart';
import 'widgets/lpg_cylinder_gauge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final startTimeStorage = CylinderStartTimeStorage(preferences);
  final configurationStorage = ActiveCylinderConfigurationStorage(preferences);
  final notificationStateStorage = LpgNotificationStateStorage(preferences);
  final notificationService = createLpgLocalNotificationService();
  final restoredCylinderStartedAt = startTimeStorage.restore();
  final restoredConfiguration = configurationStorage.restore();
  final restoredCalculation = _restoreCalculation(
    cylinderStartedAt: restoredCylinderStartedAt,
    configuration: restoredConfiguration,
    now: DateTime.now,
  );
  await notificationService.initialize();

  runApp(
    MyApp(
      startTimeStorage: startTimeStorage,
      configurationStorage: configurationStorage,
      notificationCoordinator: LpgNotificationCoordinator(
        stateStorage: notificationStateStorage,
        notificationService: notificationService,
      ),
      initialCylinderStartedAt: restoredCylinderStartedAt,
      initialConfiguration: restoredConfiguration,
      initialCalculation: restoredCalculation,
    ),
  );
}

LpgCalculationResult? _restoreCalculation({
  required DateTime? cylinderStartedAt,
  required ActiveCylinderConfiguration? configuration,
  required DateTime Function() now,
}) {
  if (cylinderStartedAt == null || configuration == null) {
    return null;
  }

  final elapsedDays = LpgElapsedTimeCalculator.elapsedDays(
    cylinderStartedAt: cylinderStartedAt,
    currentTime: now(),
  );

  return LpgCalculationIntegration.fromOnboarding(
    cylinderSizeLabel: '${configuration.cylinderSizeKg} kg',
    periods: configuration.periods,
    elapsedDays: elapsedDays,
  );
}

double _parseCylinderSizeKg(String value) {
  final cleaned = value.trim();
  final numericText = cleaned.replaceAll(RegExp(r'[^0-9.]'), '');

  if (numericText.isEmpty) {
    throw ArgumentError.value(value, 'value', 'Unsupported cylinder size value.');
  }

  final parsed = double.tryParse(numericText);
  if (parsed == null) {
    throw ArgumentError.value(value, 'value', 'Unsupported cylinder size value.');
  }

  return parsed;
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.startTimeStorage,
    this.configurationStorage,
    this.notificationCoordinator,
    this.initialCylinderStartedAt,
    this.initialConfiguration,
    this.initialCalculation,
    this.now = DateTime.now,
  });

  final CylinderStartTimeStorage? startTimeStorage;
  final ActiveCylinderConfigurationStorage? configurationStorage;
  final LpgNotificationCoordinator? notificationCoordinator;
  final DateTime? initialCylinderStartedAt;
  final ActiveCylinderConfiguration? initialConfiguration;
  final LpgCalculationResult? initialCalculation;
  final DateTime Function() now;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialCalculation != null && _cylinderStartedAt != null) {
        widget.notificationCoordinator?.evaluate(
          cylinderStartedAt: _cylinderStartedAt!,
          remainingPercentage: widget.initialCalculation!.remainingPercentage,
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  late DateTime? _cylinderStartedAt = widget.initialCylinderStartedAt;
  late ActiveCylinderConfiguration? _configuration = widget.initialConfiguration;
  late LpgCalculationResult? _calculationResult = widget.initialCalculation;

  Future<DateTime> _ensureCylinderStarted() async {
    if (_cylinderStartedAt != null) {
      return _cylinderStartedAt!;
    }

    final cylinderStartedAt = widget.now();
    await widget.startTimeStorage?.save(cylinderStartedAt);

    if (mounted) {
      setState(() {
        _cylinderStartedAt = cylinderStartedAt;
      });
    }

    return cylinderStartedAt;
  }

  Future<void> _evaluateCurrentCalculation() async {
    final cylinderStartedAt = _cylinderStartedAt;
    final configuration = _configuration;
    if (cylinderStartedAt == null || configuration == null || widget.notificationCoordinator == null) {
      return;
    }

    final calculation = _restoreCalculation(
      cylinderStartedAt: cylinderStartedAt,
      configuration: configuration,
      now: widget.now,
    );
    if (calculation == null) {
      return;
    }

    if (mounted) {
      setState(() {
        _calculationResult = calculation;
      });
    }
    await widget.notificationCoordinator!.evaluate(
      cylinderStartedAt: cylinderStartedAt,
      remainingPercentage: calculation.remainingPercentage,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _evaluateCurrentCalculation();
    }
  }

  Future<DateTime> _saveConfiguration(ActiveCylinderConfiguration configuration) async {
    try {
      final cylinderStartedAt = await _ensureCylinderStarted();
      await widget.configurationStorage?.save(configuration);

      if (mounted) {
        setState(() {
          _configuration = configuration;
        });
      }

      final calculation = _restoreCalculation(
        cylinderStartedAt: cylinderStartedAt,
        configuration: configuration,
        now: widget.now,
      );
      if (calculation != null) {
        if (mounted) {
          setState(() {
            _calculationResult = calculation;
          });
        }
        await widget.notificationCoordinator?.evaluate(
          cylinderStartedAt: cylinderStartedAt,
          remainingPercentage: calculation.remainingPercentage,
        );
      }

      return cylinderStartedAt;
    } on StorageException catch (e) {
      if (mounted) {
        _showErrorDialog(e.userMessage);
      }
      LpgErrorLogger.logTechnicalError('_saveConfiguration', e.technicalMessage);
      rethrow;
    } catch (e) {
      if (mounted) {
        _showErrorDialog('An unexpected error occurred. Please try again.');
      }
      LpgErrorLogger.logException('_saveConfiguration', e as Exception);
      rethrow;
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LP Gauge',
      theme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF0B2347),
          onPrimary: Color(0xFFFFFFFF),
          secondary: Color(0xFFEEC033),
          onSecondary: Color(0xFF0B2347),
          surface: Color(0xFFF4F5F7),
          onSurface: Color(0xFF3D485E),
          outline: Color(0xFFD9DDE3),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B2347),
          foregroundColor: Color(0xFFFFFFFF),
          elevation: 0,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0B2347),
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0B2347),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: Color(0xFF3D485E),
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Color(0xFF7B8493),
          ),
        ),
      ),
      initialRoute: _calculationResult == null ? '/' : '/dashboard',
      routes: {
        '/': (context) => const HomeScreen(),
        '/setup': (context) => const SetupScreen(),
        '/cooking-periods': (context) => const CookingPeriodSelectionScreen(),
        '/cooking-activities': (context) => const CookingActivitySelectionScreen(),
        '/duration-quantity-inputs': (context) => DurationAndQuantityInputScreen(
              cylinderStartedAt: _cylinderStartedAt,
              onConfigurationSaved: _saveConfiguration,
            now: widget.now,
            ),
        '/dashboard': (context) => DashboardScreen(
            initialCalculationResult: _calculationResult,
              initialCylinderSizeKg: _configuration?.cylinderSizeKg,
            ),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LP Gauge'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'LP Gauge',
              style: textTheme.displayLarge,
            ),
            const SizedBox(height: 16),
            Text(
              'Home placeholder',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/setup'),
              child: const Text('Go to Setup'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/dashboard'),
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final List<String> cylinderSizes = ['2 kg', '3 kg', '5 kg', '9 kg', '14 kg', '19 kg'];
  String? selectedSize;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Select your cylinder size',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: cylinderSizes.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final size = cylinderSizes[index];
                  final isSelected = selectedSize == size;

                  return Card(
                    color: isSelected ? Theme.of(context).colorScheme.primary : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                        width: 1,
                      ),
                    ),
                    child: ListTile(
                      title: Text(
                        size,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Colors.white)
                          : null,
                      onTap: () {
                        setState(() {
                          selectedSize = size;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedSize == null
                    ? null
                    : () {
                        Navigator.pushNamed(
                          context,
                          '/cooking-periods',
                          arguments: selectedSize,
                        );
                      },
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CookingPeriodSelectionScreen extends StatefulWidget {
  const CookingPeriodSelectionScreen({super.key});

  @override
  State<CookingPeriodSelectionScreen> createState() => _CookingPeriodSelectionScreenState();
}

class _CookingPeriodSelectionScreenState extends State<CookingPeriodSelectionScreen> {
  final List<String> cookingPeriods = ['Breakfast', 'Lunch', 'Dinner', 'Supper'];
  final Set<String> selectedPeriods = {};

  @override
  Widget build(BuildContext context) {
    final selectedCylinderSize = ModalRoute.of(context)?.settings.arguments as String? ?? 'No cylinder selected';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cooking Periods'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'When do you normally use your gas stove?',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Selected cylinder: $selectedCylinderSize',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: cookingPeriods.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final period = cookingPeriods[index];
                  final isSelected = selectedPeriods.contains(period);

                  return Card(
                    color: isSelected ? Theme.of(context).colorScheme.primary : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                        width: 1,
                      ),
                    ),
                    child: ListTile(
                      title: Text(
                        period,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Colors.white)
                          : null,
                      onTap: () {
                        setState(() {
                          if (selectedPeriods.contains(period)) {
                            selectedPeriods.remove(period);
                          } else {
                            selectedPeriods.add(period);
                          }
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedPeriods.isEmpty ? null : () {
                  final selectedPeriodsList = selectedPeriods.toList();
                  Navigator.pushNamed(
                    context,
                    '/cooking-activities',
                    arguments: {
                      'selectedCylinderSize': selectedCylinderSize,
                      'selectedCookingPeriods': selectedPeriodsList,
                    },
                  );
                },
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CookingActivitySelectionScreen extends StatefulWidget {
  const CookingActivitySelectionScreen({super.key});

  @override
  State<CookingActivitySelectionScreen> createState() => _CookingActivitySelectionScreenState();
}

class _CookingActivitySelectionScreenState extends State<CookingActivitySelectionScreen> {
  final List<String> activities = ['Tea/Coffee', 'Meal', 'Water'];
  final Map<String, Set<String>> activitySelections = {};

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final selectedCylinderSize = arguments['selectedCylinderSize'] as String? ?? 'No cylinder selected';
    final selectedPeriods = (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
        .map((period) => period.toString())
        .toList();

    for (final period in selectedPeriods) {
      activitySelections.putIfAbsent(period, () => <String>{});
    }

    final canContinue = selectedPeriods.isNotEmpty &&
        selectedPeriods.every((period) => (activitySelections[period]?.isNotEmpty ?? false));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cooking Activities'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Select activities for each cooking period',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Selected cylinder: $selectedCylinderSize',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: selectedPeriods.map((period) {
                  final selectedActivities = activitySelections[period] ?? <String>{};

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              period,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            ...activities.map((activity) {
                              final isSelected = selectedActivities.contains(activity);

                              return CheckboxListTile(
                                value: isSelected,
                                title: Text(activity),
                                controlAffinity: ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                                onChanged: (bool? value) {
                                  setState(() {
                                    final selectedSet = activitySelections.putIfAbsent(period, () => <String>{});
                                    if (value == true) {
                                      selectedSet.add(activity);
                                    } else {
                                      selectedSet.remove(activity);
                                    }
                                  });
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canContinue
                    ? () {
                        Navigator.pushNamed(
                          context,
                          '/duration-quantity-inputs',
                          arguments: {
                            'selectedCylinderSize': selectedCylinderSize,
                            'selectedCookingPeriods': selectedPeriods,
                            'selectedActivities': {
                              for (final period in selectedPeriods) period: (activitySelections[period] ?? <String>{}).toList(),
                            },
                          },
                        );
                      }
                    : null,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DurationAndQuantityInputScreen extends StatefulWidget {
  const DurationAndQuantityInputScreen({
    super.key,
    required this.cylinderStartedAt,
    required this.onConfigurationSaved,
    required this.now,
  });

  final DateTime? cylinderStartedAt;
  final Future<DateTime> Function(ActiveCylinderConfiguration configuration) onConfigurationSaved;
  final DateTime Function() now;

  @override
  State<DurationAndQuantityInputScreen> createState() => _DurationAndQuantityInputScreenState();
}

class _DurationAndQuantityInputScreenState extends State<DurationAndQuantityInputScreen> {
  final Map<String, Map<String, Map<String, TextEditingController>>> _controllers = {};
  LpgCalculationResult? _calculationResult;

  LpgCalculationResult? get calculationResult => _calculationResult;

  Map<String, List<String>> _selectedActivitiesFromArguments(Map<String, dynamic>? arguments) {
    final selectedActivities = arguments?['selectedActivities'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final mapped = <String, List<String>>{};

    for (final entry in selectedActivities.entries) {
      mapped[entry.key] = (entry.value as List<dynamic>? ?? <dynamic>[])
          .map((value) => value.toString())
          .toList();
    }

    return mapped;
  }

  void _ensureControllersForArguments() {
    final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final selectedActivities = _selectedActivitiesFromArguments(arguments);
    final periodsToRemove = _controllers.keys.where((period) => !selectedActivities.containsKey(period)).toList();

    for (final period in periodsToRemove) {
      final controllers = _controllers.remove(period);
      if (controllers != null) {
        for (final activityControllers in controllers.values) {
          for (final controller in activityControllers.values) {
            controller.dispose();
          }
        }
      }
    }

    for (final entry in selectedActivities.entries) {
      final period = entry.key;
      final activities = entry.value;
      final periodControllers = _controllers.putIfAbsent(period, () => <String, Map<String, TextEditingController>>{});

      for (final activity in activities) {
        if (!periodControllers.containsKey(activity)) {
          final activityControllers = <String, TextEditingController>{};

          if (activity == 'Tea/Coffee') {
            activityControllers['quantity'] = TextEditingController();
            activityControllers['minutes'] = TextEditingController();
          } else {
            activityControllers['duration'] = TextEditingController();
          }

          periodControllers[activity] = activityControllers;
        }
      }
    }
  }

  bool get _canContinue {
    final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final selectedPeriods = (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
        .map((period) => period.toString())
        .toList();
    final selectedActivities = _selectedActivitiesFromArguments(arguments);

    // Only check that required structure is present.
    // Field value validation happens in _runCalculationIntegration().
    if (selectedPeriods.isEmpty) {
      return false;
    }

    for (final period in selectedPeriods) {
      final activities = selectedActivities[period] ?? const <String>[];
      if (activities.isEmpty) {
        return false;
      }
    }

    return true;
  }

  Future<void> _runCalculationIntegration() async {
    try {
      final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
      final selectedCylinderSize = arguments['selectedCylinderSize'] as String? ?? 'No cylinder selected';
      final selectedPeriods = (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
          .map((period) => period.toString())
          .toList();
      final selectedActivities = _selectedActivitiesFromArguments(arguments);

      // Validate that periods and activities are properly configured
      LpgInputValidator.validatePeriodsSelected(selectedPeriods);
      for (final period in selectedPeriods) {
        LpgInputValidator.validateActivitiesConfigured(period, selectedActivities);
      }

      final periods = <String, List<LpgActivityInput>>{};

      for (final period in selectedPeriods) {
        final activities = selectedActivities[period] ?? const <String>[];
        final mappedActivities = <LpgActivityInput>[];

        for (final activity in activities) {
          final activityControllers = _controllers[period]?[activity];

          if (activity == 'Tea/Coffee') {
            final quantityText = activityControllers?['quantity']?.text;
            final minutesText = activityControllers?['minutes']?.text;

            // Validate using the validator
            final quantity = LpgInputValidator.validateQuantity(quantityText, 'Tea/Coffee quantity');
            final minutes = LpgInputValidator.validateDuration(minutesText, 'Tea/Coffee minutes');

            mappedActivities.add(
              LpgActivityInput.teaCoffee(
                quantity: quantity,
                minutesPerOccurrence: minutes,
              ),
            );
          } else if (activity == 'Meal' || activity == 'Water') {
            final durationText = activityControllers?['duration']?.text;

            // Validate using the validator
            final duration = LpgInputValidator.validateDuration(durationText, activity);

            if (activity == 'Meal') {
              mappedActivities.add(LpgActivityInput.meal(durationMinutes: duration));
            } else {
              mappedActivities.add(LpgActivityInput.water(durationMinutes: duration));
            }
          }
        }

        if (mappedActivities.isNotEmpty) {
          periods[period] = mappedActivities;
        }
      }

      final configuration = ActiveCylinderConfiguration(
        cylinderSizeKg: _parseCylinderSizeKg(selectedCylinderSize),
        periods: periods,
      );
      final cylinderStartedAt = await widget.onConfigurationSaved(configuration);
      final now = widget.now();
      final elapsedDays = LpgElapsedTimeCalculator.elapsedDays(
        cylinderStartedAt: cylinderStartedAt,
        currentTime: now,
      );

      final result = LpgCalculationIntegration.fromOnboarding(
        cylinderSizeLabel: selectedCylinderSize,
        periods: periods,
        elapsedDays: elapsedDays,
      );

      final selectedCylinderSizeKg = configuration.cylinderSizeKg;

      setState(() {
        _calculationResult = result;
      });

      if (!mounted) {
        return;
      }

      await Navigator.pushReplacementNamed(
        context,
        '/dashboard',
        arguments: {
          'selectedCylinderSizeKg': selectedCylinderSizeKg,
          'calculationResult': result,
        },
      );
    } on InvalidCookingTimeException catch (e) {
      if (mounted) {
        _showErrorDialog(e.userMessage);
      }
      LpgErrorLogger.logTechnicalError('_runCalculationIntegration', e.technicalMessage);
    } on MissingInputException catch (e) {
      if (mounted) {
        _showErrorDialog(e.userMessage);
      }
      LpgErrorLogger.logTechnicalError('_runCalculationIntegration', e.technicalMessage);
    } on StorageException catch (e) {
      if (mounted) {
        _showErrorDialog(e.userMessage);
      }
      LpgErrorLogger.logTechnicalError('_runCalculationIntegration', e.technicalMessage);
    } catch (e) {
      if (mounted) {
        _showErrorDialog('An unexpected error occurred. Please check your input and try again.');
      }
      LpgErrorLogger.logException('_runCalculationIntegration', e as Exception);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String keyName,
    required String labelText,
    required TextEditingController? controller,
  }) {
    return TextFormField(
      key: ValueKey(keyName),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: labelText,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final selectedCylinderSize = arguments['selectedCylinderSize'] as String? ?? 'No cylinder selected';
    final selectedPeriods = (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
        .map((period) => period.toString())
        .toList();
    final selectedActivities = _selectedActivitiesFromArguments(arguments);
    final calculationState = calculationResult;

    if (calculationState != null) {
      // Keep the calculation result in memory for future features without displaying it.
    }

    _ensureControllersForArguments();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Duration & Quantity'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Enter usage for each selected activity',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Selected cylinder: $selectedCylinderSize',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: selectedPeriods.map((period) {
                  final activities = selectedActivities[period] ?? const <String>[];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              period,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            ...activities.map((activity) {
                              final activityControllers = _controllers[period]?[activity] ?? const <String, TextEditingController>{};

                              if (activity == 'Tea/Coffee') {
                                final quantityController = activityControllers['quantity'];
                                final minutesController = activityControllers['minutes'];

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        activity,
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      _buildTextField(
                                        keyName: '${period}_Tea/Coffee_quantity',
                                        labelText: 'Quantity (cups/uses)',
                                        controller: quantityController,
                                      ),
                                      const SizedBox(height: 8),
                                      _buildTextField(
                                        keyName: '${period}_Tea/Coffee_minutes',
                                        labelText: 'Minutes per occurrence',
                                        controller: minutesController,
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final durationController = activityControllers['duration'];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      activity,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    _buildTextField(
                                      keyName: '${period}_${activity}_duration',
                                      labelText: 'Duration (minutes)',
                                      controller: durationController,
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canContinue
                    ? () {
                        _runCalculationIntegration();
                      }
                    : null,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final periodControllers in _controllers.values) {
      for (final activityControllers in periodControllers.values) {
        for (final controller in activityControllers.values) {
          controller.dispose();
        }
      }
    }
    super.dispose();
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.initialCalculationResult,
    this.initialCylinderSizeKg,
  });

  final LpgCalculationResult? initialCalculationResult;
  final double? initialCylinderSizeKg;

  String _formatCylinderSizeLabel(double cylinderSizeKg) {
    final formatted = cylinderSizeKg % 1 == 0
        ? cylinderSizeKg.toInt().toString()
        : cylinderSizeKg.toString();

    return '$formatted kg';
  }

  String _formatMinutes(double minutes) {
    final formatted = minutes % 1 == 0
        ? minutes.toInt().toString()
        : minutes.toString();

    return '$formatted minutes';
  }

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? const {};
    final selectedCylinderSizeKg = (arguments['selectedCylinderSizeKg'] as num?)?.toDouble() ?? initialCylinderSizeKg ?? 0.0;
    final calculationResult = arguments['calculationResult'] as LpgCalculationResult? ?? initialCalculationResult;

    final selectedCylinderLabel = _formatCylinderSizeLabel(selectedCylinderSizeKg);
    final availableMinutes = calculationResult?.availableCylinderMinutes ?? 0.0;
    final dailyUsageMinutes = calculationResult?.totalDailyUsageMinutes ?? 0.0;
    final remainingPercentage = calculationResult?.remainingPercentage ?? 0.0;

    if (calculationResult == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, size: 48, color: Color(0xFF0B2347)),
                  const SizedBox(height: 16),
                  Text(
                    'No calculation data available',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Complete setup to see your remaining gas estimate.',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/setup'),
                    child: const Text('Go to Setup'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gaugeWidth = (constraints.maxWidth * 0.42).clamp(120.0, 180.0).toDouble();
        final gaugeHeight = (gaugeWidth * 1.42).clamp(180.0, 260.0).toDouble();

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F7),
          appBar: AppBar(
            title: const Text('Dashboard'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: LpgCylinderGauge(
                        fillPercentage: remainingPercentage,
                        width: gaugeWidth,
                        height: gaugeHeight,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cylinder Size',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              selectedCylinderLabel,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: const Color(0xFF0B2347),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available cylinder runtime',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatMinutes(availableMinutes),
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: const Color(0xFF0B2347),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily usage',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatMinutes(dailyUsageMinutes),
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: const Color(0xFF0B2347),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                      Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Remaining gas',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${remainingPercentage.toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: const Color(0xFF0B2347),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
