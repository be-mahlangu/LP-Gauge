import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lpg_cylinder_estimator/active_cylinder_configuration.dart';
import 'package:lpg_cylinder_estimator/active_cylinder_configuration_storage.dart';
import 'package:lpg_cylinder_estimator/cylinder_start_time_storage.dart';
import 'package:lpg_cylinder_estimator/daily_usage_formatter.dart';
import 'package:lpg_cylinder_estimator/estimated_cooking_time_formatter.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_engine.dart';
import 'package:lpg_cylinder_estimator/lpg_calculation_integration.dart';
import 'package:lpg_cylinder_estimator/lpg_elapsed_time_calculator.dart';
import 'package:lpg_cylinder_estimator/lpg_error_handling.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_coordinator.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_service_factory.dart';
import 'package:lpg_cylinder_estimator/lpg_notification_state_storage.dart';
import 'widgets/lpg_custom_cylinder.dart';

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
      preferences: preferences,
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
    throw ArgumentError.value(
      value,
      'value',
      'Unsupported cylinder size value.',
    );
  }

  final parsed = double.tryParse(numericText);
  if (parsed == null) {
    throw ArgumentError.value(
      value,
      'value',
      'Unsupported cylinder size value.',
    );
  }

  return parsed;
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.preferences,
    this.startTimeStorage,
    this.configurationStorage,
    this.notificationCoordinator,
    this.initialCylinderStartedAt,
    this.initialConfiguration,
    this.initialCalculation,
    this.now = DateTime.now,
  });

  final SharedPreferences? preferences;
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
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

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
    _calculationResultNotifier.dispose();
    super.dispose();
  }

  late DateTime? _cylinderStartedAt = widget.initialCylinderStartedAt;
  late ActiveCylinderConfiguration? _configuration =
      widget.initialConfiguration;
  late LpgCalculationResult? _calculationResult = widget.initialCalculation;
  late final ValueNotifier<LpgCalculationResult?> _calculationResultNotifier =
      ValueNotifier(widget.initialCalculation);
  bool _refillInProgress = false;

  static const String _termsAcceptedVersionKey = 'accepted_terms_version';
  static const String _currentTermsVersion = '1.0';

  bool get _hasAcceptedCurrentTerms {
    return widget.preferences?.getString(_termsAcceptedVersionKey) ==
        _currentTermsVersion;
  }

  String get _startupRoute {
    if (!_hasAcceptedCurrentTerms) {
      return '/terms';
    }

    if (_calculationResult == null) {
      return '/welcome';
    }

    return '/dashboard';
  }

  Future<void> _acceptTerms(BuildContext context) async {
    await widget.preferences?.setString(
      _termsAcceptedVersionKey,
      _currentTermsVersion,
    );

    if (!context.mounted) {
      return;
    }

    Navigator.pushReplacementNamed(
      context,
      _calculationResult == null ? '/welcome' : '/dashboard',
    );
  }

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
    if (cylinderStartedAt == null ||
        configuration == null ||
        widget.notificationCoordinator == null) {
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
        _calculationResultNotifier.value = calculation;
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

  Future<DateTime> _saveConfiguration(
    ActiveCylinderConfiguration configuration,
  ) async {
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
            _calculationResultNotifier.value = calculation;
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
      LpgErrorLogger.logTechnicalError(
        '_saveConfiguration',
        e.technicalMessage,
      );
      rethrow;
    } catch (e) {
      if (mounted) {
        _showErrorDialog('An unexpected error occurred. Please try again.');
      }
      LpgErrorLogger.logException('_saveConfiguration', e as Exception);
      rethrow;
    }
  }

  Future<void> _refillCylinder() async {
    if (_refillInProgress) {
      return;
    }

    _refillInProgress = true;
    try {
      final configuration = _configuration;
      final startTimeStorage = widget.startTimeStorage;
      if (configuration == null || startTimeStorage == null) {
        throw StorageException(
          userMessage: 'Could not refill the cylinder. Please try again.',
          technicalMessage:
              'Refill requires a saved cylinder configuration and start-time storage.',
        );
      }

      final cylinderStartedAt = widget.now();
      await startTimeStorage.save(cylinderStartedAt);

      final calculation = _restoreCalculation(
        cylinderStartedAt: cylinderStartedAt,
        configuration: configuration,
        now: () => cylinderStartedAt,
      );
      if (calculation == null) {
        throw StateError('Could not calculate the refilled cylinder state.');
      }

      await widget.notificationCoordinator?.clearPreviousCycleNotifications();

      if (!mounted) {
        return;
      }
      setState(() {
        _cylinderStartedAt = cylinderStartedAt;
        _calculationResult = calculation;
        _calculationResultNotifier.value = calculation;
      });
    } on StorageException catch (e) {
      if (mounted) {
        _showErrorDialog(e.userMessage);
      }
      LpgErrorLogger.logTechnicalError('_refillCylinder', e.technicalMessage);
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Could not refill the cylinder. Please try again.');
      }
      LpgErrorLogger.logTechnicalError('_refillCylinder', e.toString());
    } finally {
      _refillInProgress = false;
    }
  }

  void _showErrorDialog(String message) {
    final dialogContext = _navigatorKey.currentContext;
    if (dialogContext == null) {
      LpgErrorLogger.logTechnicalError(
        '_showErrorDialog',
        'Could not display error because the navigator is unavailable: $message',
      );
      return;
    }

    showDialog(
      context: dialogContext,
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

  // Navigate to setup flow to edit existing configuration

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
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
          bodyLarge: TextStyle(fontSize: 16, color: Color(0xFF3D485E)),
          bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF7B8493)),
        ),
      ),
      initialRoute: _startupRoute,
      routes: {
        '/terms': (context) =>
            TermsScreen(onAccept: () => _acceptTerms(context)),
        '/welcome': (context) => const WelcomeScreen(),
        '/tips': (context) => const TipsScreen(),
        '/setup': (context) => const SetupScreen(),
        '/cooking-periods': (context) => const CookingPeriodSelectionScreen(),
        '/cooking-activities': (context) =>
            const CookingActivitySelectionScreen(),
        '/duration-quantity-inputs': (context) =>
            DurationAndQuantityInputScreen(
              cylinderStartedAt: _cylinderStartedAt,
              onConfigurationSaved: _saveConfiguration,
              now: widget.now,
            ),
        '/dashboard': (context) => DashboardScreen(
          initialCalculationResult: _calculationResult,
          initialCylinderSizeKg: _configuration?.cylinderSizeKg,
          cylinderStartedAt: _cylinderStartedAt,
          currentConfiguration: _configuration,
          calculationResultListenable: _calculationResultNotifier,
          onRefill: _refillCylinder,
          onEditSetup: () {
            Navigator.pushNamed(
              context,
              '/setup',
              arguments: {'editingConfiguration': _configuration},
            );
          },
        ),
      },
    );
  }
}

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key, required this.onAccept});

  final Future<void> Function() onAccept;

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  bool _accepted = false;
  bool _isSaving = false;

  static final Uri _termsUri = Uri.parse(
    'https://be-mahlangu.github.io/lp-gauge-legal/terms.html',
  );

  Future<void> _openTerms() async {
    await launchUrl(_termsUri, mode: LaunchMode.externalApplication);
  }

  Future<void> _continue() async {
    if (!_accepted || _isSaving) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    await widget.onAccept();

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms & Conditions')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms & Conditions',
                style: Theme.of(context).textTheme.headlineMedium,
              ),

              const SizedBox(height: 16),

              Text(
                'LP Gauge provides estimates based on the information you enter and does not physically measure your gas cylinder.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),

              const SizedBox(height: 12),

              Text(
                'Please read the full Terms & Conditions and understand the app’s limitations before continuing.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 24),

              TextButton.icon(
                key: const ValueKey('view-terms-button'),
                onPressed: _openTerms,
                icon: const Icon(Icons.open_in_new),
                label: const Text('View full Terms & Conditions'),
              ),

              const Spacer(),

              CheckboxListTile(
                key: const ValueKey('accept-terms-checkbox'),
                value: _accepted,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'I have read and accept the Terms & Conditions.',
                ),
                onChanged: (value) {
                  setState(() {
                    _accepted = value ?? false;
                  });
                },
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const ValueKey('accept-terms-button'),
                  onPressed: _accepted && !_isSaving ? _continue : null,
                  child: Text(_isSaving ? 'Saving...' : 'Accept and continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const tips = [
      (
        Icons.propane_tank_outlined,
        'Choose the correct cylinder size',
        'Select the cylinder size that matches the cylinder you are actually using.',
      ),
      (
        Icons.schedule_outlined,
        'Use your normal cooking routine',
        'Base your setup on a typical day rather than an unusually busy or quiet day.',
      ),
      (
        Icons.timer_outlined,
        'Use realistic cooking times',
        'Enter average times that closely reflect how long you normally cook or heat each item.',
      ),
      (
        Icons.local_cafe_outlined,
        'Count Tea / Coffee accurately',
        'If Tea / Coffee happens several times during a cooking period, enter a realistic quantity and average minutes for each occurrence.',
      ),
      (
        Icons.groups_outlined,
        'Remember shared household use',
        'If other people use the same cylinder, include their usual cooking habits when setting up LP Gauge.',
      ),
      (
        Icons.edit_calendar_outlined,
        'Update your setup when habits change',
        'Edit your setup if your cooking routine, household usage or cylinder size changes significantly.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Tips')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          children: [
            Text(
              'Improve your estimate',
              style: Theme.of(context).textTheme.headlineMedium,
            ),

            const SizedBox(height: 8),

            Text(
              'A more realistic setup helps LP Gauge produce a more useful estimate.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const SizedBox(height: 24),

            ...tips.map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F5F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(tip.$1, color: const Color(0xFF0B2347)),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tip.$2,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0B2347),
                                  ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              tip.$3,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD9DDE3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Remember: LP Gauge estimates LPG usage from your setup information. It does not physically measure the gas inside your cylinder.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _openFeedbackEmail(BuildContext context) async {
  final subject = Uri.encodeComponent('LP Gauge Feedback');

  final body = Uri.encodeComponent(
    'Hi LP Gauge,\n\n'
    'Feedback type: Bug / Suggestion / General feedback\n\n'
    'Please describe your feedback below:\n\n',
  );

  final feedbackUri = Uri.parse(
    'mailto:lpgmeter.app@gmail.com'
    '?subject=$subject'
    '&body=$body',
  );

  final launched = await launchUrl(
    feedbackUri,
    mode: LaunchMode.externalApplication,
  );

  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Could not open your email app. Please email lpgmeter.app@gmail.com directly.',
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/branding/lp_gauge_logo.png',
                      width: double.infinity,
                      height: 140,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 40),

                    Text(
                      'Welcome to LP Gauge',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Estimate how much gas you have left based on your usual cooking routine.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Set up your cylinder and typical usage to get started.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const ValueKey('welcome-setup-button'),
                  onPressed: () {
                    Navigator.pushNamed(context, '/setup');
                  },
                  child: const Text('Set up my cylinder'),
                ),
              ),

              const SizedBox(height: 12),

              TextButton.icon(
                key: const ValueKey('welcome-tips-button'),
                onPressed: () {
                  Navigator.pushNamed(context, '/tips');
                },
                icon: const Icon(Icons.lightbulb_outline),
                label: const Text('Tips'),
              ),

              const SizedBox(height: 8),

              TextButton.icon(
                key: const ValueKey('welcome-feedback-button'),
                onPressed: () {
                  _openFeedbackEmail(context);
                },
                icon: const Icon(Icons.feedback_outlined),
                label: const Text('Send feedback'),
              ),

              const SizedBox(height: 8),
            ],
          ),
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
  final List<String> cylinderSizes = [
    '2 kg',
    '3 kg',
    '5 kg',
    '9 kg',
    '14 kg',
    '19 kg',
  ];
  String? selectedSize;
  bool _restoredEditingConfiguration = false;
  final Set<String> selectedPeriods = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_restoredEditingConfiguration) {
      return;
    }

    _restoredEditingConfiguration = true;

    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final editingConfiguration =
        arguments?['editingConfiguration'] as ActiveCylinderConfiguration?;

    if (editingConfiguration == null) {
      return;
    }

    final cylinderSizeKg = editingConfiguration.cylinderSizeKg;

    selectedSize = cylinderSizeKg % 1 == 0
        ? '${cylinderSizeKg.toInt()} kg'
        : '$cylinderSizeKg kg';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            Text(
              'Step 1 of 4',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF7B8493)),
            ),
            const SizedBox(height: 16),
            Text(
              'What size is your gas cylinder?',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: cylinderSizes.map((size) {
                  final isSelected = selectedSize == size;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedSize = size;
                      });
                    },
                    child: Card(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outline,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSelected)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            Text(
                              size,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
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
                onPressed: selectedSize == null
                    ? null
                    : () {
                        final routeArguments =
                            ModalRoute.of(context)?.settings.arguments
                                as Map<String, dynamic>?;

                        Navigator.pushNamed(
                          context,
                          '/cooking-periods',
                          arguments: {
                            'selectedCylinderSize': selectedSize,
                            'editingConfiguration':
                                routeArguments?['editingConfiguration'],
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

class CookingPeriodSelectionScreen extends StatefulWidget {
  const CookingPeriodSelectionScreen({super.key});

  @override
  State<CookingPeriodSelectionScreen> createState() =>
      _CookingPeriodSelectionScreenState();
}

class _CookingPeriodSelectionScreenState
    extends State<CookingPeriodSelectionScreen> {
  final List<String> cookingPeriods = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Supper',
  ];
  final Set<String> selectedPeriods = {};
  bool _restoredEditingConfiguration = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_restoredEditingConfiguration) {
      return;
    }

    _restoredEditingConfiguration = true;

    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final editingConfiguration =
        arguments?['editingConfiguration'] as ActiveCylinderConfiguration?;

    if (editingConfiguration == null) {
      return;
    }

    selectedPeriods.addAll(editingConfiguration.periods.keys);
  }

  @override
  Widget build(BuildContext context) {
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};

    final selectedCylinderSize =
        arguments['selectedCylinderSize'] as String? ?? 'No cylinder selected';

    final editingConfiguration =
        arguments['editingConfiguration'] as ActiveCylinderConfiguration?;

    return Scaffold(
      appBar: AppBar(title: const Text('Setup')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            Text(
              'Step 2 of 4',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF7B8493)),
            ),
            const SizedBox(height: 16),
            Text(
              'When do you normally use your stove?',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: cookingPeriods.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final period = cookingPeriods[index];
                  final isSelected = selectedPeriods.contains(period);

                  return Card(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.white,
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
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface,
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
                onPressed: selectedPeriods.isEmpty
                    ? null
                    : () {
                        final selectedPeriodsList = selectedPeriods.toList();
                        Navigator.pushNamed(
                          context,
                          '/cooking-activities',
                          arguments: {
                            'selectedCylinderSize': selectedCylinderSize,
                            'selectedCookingPeriods': selectedPeriodsList,
                            'editingConfiguration': editingConfiguration,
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
  State<CookingActivitySelectionScreen> createState() =>
      _CookingActivitySelectionScreenState();
}

class _CookingActivitySelectionScreenState
    extends State<CookingActivitySelectionScreen> {
  final List<String> activities = ['Tea/Coffee', 'Meal', 'Water'];
  final Map<String, Set<String>> activitySelections = {};
  bool _restoredEditingConfiguration = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_restoredEditingConfiguration) {
      return;
    }

    _restoredEditingConfiguration = true;

    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};

    final selectedPeriods =
        (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
            .map((period) => period.toString())
            .toList();

    final editingConfiguration =
        arguments['editingConfiguration'] as ActiveCylinderConfiguration?;

    for (final period in selectedPeriods) {
      final selectedSet = activitySelections.putIfAbsent(
        period,
        () => <String>{},
      );

      final savedActivities = editingConfiguration?.periods[period];

      if (savedActivities == null) {
        continue;
      }

      selectedSet.addAll(
        savedActivities.map((activity) => activity.activityName),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};
    final selectedCylinderSize =
        arguments['selectedCylinderSize'] as String? ?? 'No cylinder selected';
    final selectedPeriods =
        (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
            .map((period) => period.toString())
            .toList();

    final editingConfiguration =
        arguments['editingConfiguration'] as ActiveCylinderConfiguration?;

    for (final period in selectedPeriods) {
      activitySelections.putIfAbsent(period, () => <String>{});
    }

    final canContinue =
        selectedPeriods.isNotEmpty &&
        selectedPeriods.every(
          (period) => (activitySelections[period]?.isNotEmpty ?? false),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Setup')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            Text(
              'Step 3 of 4',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF7B8493)),
            ),
            const SizedBox(height: 16),
            Text(
              'What do you normally cook or heat?',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: selectedPeriods.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 24),
                itemBuilder: (context, index) {
                  final period = selectedPeriods[index];
                  final selectedActivities =
                      activitySelections[period] ?? <String>{};

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...activities.map((activity) {
                        final isSelected = selectedActivities.contains(
                          activity,
                        );

                        return Padding(
                          padding: const EdgeInsets.only(left: 8, bottom: 12),
                          child: CheckboxListTile(
                            value: isSelected,
                            title: Text(activity),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (bool? value) {
                              setState(() {
                                final selectedSet = activitySelections
                                    .putIfAbsent(period, () => <String>{});

                                if (value == true) {
                                  selectedSet.add(activity);
                                } else {
                                  selectedSet.remove(activity);
                                }
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  );
                },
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
                              for (final period in selectedPeriods)
                                period:
                                    (activitySelections[period] ?? <String>{})
                                        .toList(),
                            },
                            'editingConfiguration': editingConfiguration,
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
  final Future<DateTime> Function(ActiveCylinderConfiguration configuration)
  onConfigurationSaved;
  final DateTime Function() now;

  @override
  State<DurationAndQuantityInputScreen> createState() =>
      _DurationAndQuantityInputScreenState();
}

class _DurationAndQuantityInputScreenState
    extends State<DurationAndQuantityInputScreen> {
  final Map<String, Map<String, Map<String, TextEditingController>>>
  _controllers = {};
  LpgCalculationResult? _calculationResult;

  LpgCalculationResult? get calculationResult => _calculationResult;

  Map<String, List<String>> _selectedActivitiesFromArguments(
    Map<String, dynamic>? arguments,
  ) {
    final selectedActivities =
        arguments?['selectedActivities'] as Map<String, dynamic>? ??
        <String, dynamic>{};
    final mapped = <String, List<String>>{};

    for (final entry in selectedActivities.entries) {
      mapped[entry.key] = (entry.value as List<dynamic>? ?? <dynamic>[])
          .map((value) => value.toString())
          .toList();
    }

    return mapped;
  }

  void _ensureControllersForArguments() {
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};
    final selectedActivities = _selectedActivitiesFromArguments(arguments);
    final editingConfiguration =
        arguments['editingConfiguration'] as ActiveCylinderConfiguration?;

    final periodsToRemove = _controllers.keys
        .where((period) => !selectedActivities.containsKey(period))
        .toList();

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
      final periodControllers = _controllers.putIfAbsent(
        period,
        () => <String, Map<String, TextEditingController>>{},
      );

      for (final activity in activities) {
        if (!periodControllers.containsKey(activity)) {
          final activityControllers = <String, TextEditingController>{};

          LpgActivityInput? savedActivity;

          final savedActivities =
              editingConfiguration?.periods[period] ??
              const <LpgActivityInput>[];

          for (final saved in savedActivities) {
            if (saved.activityName == activity) {
              savedActivity = saved;
              break;
            }
          }

          if (activity == 'Tea/Coffee') {
            activityControllers['quantity'] = TextEditingController(
              text: savedActivity?.quantity?.toString() ?? '',
            );

            activityControllers['minutes'] = TextEditingController(
              text: _formatRestoredNumber(savedActivity?.minutesPerOccurrence),
            );
          } else {
            activityControllers['duration'] = TextEditingController(
              text: _formatRestoredNumber(savedActivity?.durationMinutes),
            );
          }

          periodControllers[activity] = activityControllers;
        }
      }
    }
  }

  bool get _canContinue {
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};
    final selectedPeriods =
        (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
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
      final arguments =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
          {};
      final selectedCylinderSize =
          arguments['selectedCylinderSize'] as String? ??
          'No cylinder selected';
      final selectedPeriods =
          (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
              .map((period) => period.toString())
              .toList();
      final selectedActivities = _selectedActivitiesFromArguments(arguments);

      // Validate that periods and activities are properly configured
      LpgInputValidator.validatePeriodsSelected(selectedPeriods);
      for (final period in selectedPeriods) {
        LpgInputValidator.validateActivitiesConfigured(
          period,
          selectedActivities,
        );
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
            final quantity = LpgInputValidator.validateQuantity(
              quantityText,
              'Tea/Coffee quantity',
            );
            final minutes = LpgInputValidator.validateDuration(
              minutesText,
              'Tea/Coffee minutes',
            );

            mappedActivities.add(
              LpgActivityInput.teaCoffee(
                quantity: quantity,
                minutesPerOccurrence: minutes,
              ),
            );
          } else if (activity == 'Meal' || activity == 'Water') {
            final durationText = activityControllers?['duration']?.text;

            // Validate using the validator
            final duration = LpgInputValidator.validateDuration(
              durationText,
              activity,
            );

            if (activity == 'Meal') {
              mappedActivities.add(
                LpgActivityInput.meal(durationMinutes: duration),
              );
            } else {
              mappedActivities.add(
                LpgActivityInput.water(durationMinutes: duration),
              );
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
      final cylinderStartedAt = await widget.onConfigurationSaved(
        configuration,
      );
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

      await Navigator.pushNamedAndRemoveUntil(
        context,
        '/dashboard',
        (route) => false,
        arguments: {
          'selectedCylinderSizeKg': selectedCylinderSizeKg,
          'calculationResult': result,
        },
      );
    } on InvalidCookingTimeException catch (e) {
      if (mounted) {
        _showErrorDialog(e.userMessage);
      }
      LpgErrorLogger.logTechnicalError(
        '_runCalculationIntegration',
        e.technicalMessage,
      );
    } on MissingInputException catch (e) {
      if (mounted) {
        _showErrorDialog(e.userMessage);
      }
      LpgErrorLogger.logTechnicalError(
        '_runCalculationIntegration',
        e.technicalMessage,
      );
    } on StorageException catch (e) {
      if (mounted) {
        _showErrorDialog(e.userMessage);
      }
      LpgErrorLogger.logTechnicalError(
        '_runCalculationIntegration',
        e.technicalMessage,
      );
    } catch (e) {
      if (mounted) {
        _showErrorDialog(
          'An unexpected error occurred. Please check your input and try again.',
        );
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

  String _formatRestoredNumber(double? value) {
    if (value == null) {
      return '';
    }

    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};

    final selectedPeriods =
        (arguments['selectedCookingPeriods'] as List<dynamic>? ?? <dynamic>[])
            .map((period) => period.toString())
            .toList();
    final selectedActivities = _selectedActivitiesFromArguments(arguments);
    final calculationState = calculationResult;

    if (calculationState != null) {
      // Keep the calculation result in memory for future features without displaying it.
    }

    _ensureControllersForArguments();

    return Scaffold(
      appBar: AppBar(title: const Text('Setup')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            Text(
              'Step 4 of 4',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF7B8493)),
            ),
            const SizedBox(height: 16),
            Text(
              'How long does each activity normally take?',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 28),
                itemCount: selectedPeriods.length,
                itemBuilder: (context, periodIndex) {
                  final period = selectedPeriods[periodIndex];
                  final activities =
                      selectedActivities[period] ?? const <String>[];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...activities.map((activity) {
                        final activityControllers =
                            _controllers[period]?[activity] ??
                            const <String, TextEditingController>{};

                        if (activity == 'Tea/Coffee') {
                          final quantityController =
                              activityControllers['quantity'];
                          final minutesController =
                              activityControllers['minutes'];

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tea / Coffee',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 12),
                              _buildTextField(
                                keyName: '${period}_Tea/Coffee_quantity',
                                labelText: 'Quantity',
                                controller: quantityController,
                              ),

                              const SizedBox(height: 16),

                              _buildTextField(
                                keyName: '${period}_Tea/Coffee_minutes',
                                labelText: 'Minutes each',
                                controller: minutesController,
                              ),

                              const SizedBox(height: 16),
                            ],
                          );
                        }

                        final durationController =
                            activityControllers['duration'];

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activity,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 12),
                            _buildTextField(
                              keyName: '${period}_${activity}_duration',
                              labelText: 'Duration (minutes)',
                              controller: durationController,
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      }),
                    ],
                  );
                },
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

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.initialCalculationResult,
    this.initialCylinderSizeKg,
    this.cylinderStartedAt,
    this.currentConfiguration,
    this.onEditSetup,
    this.calculationResultListenable,
    this.onRefill,
  });

  final LpgCalculationResult? initialCalculationResult;
  final double? initialCylinderSizeKg;
  final DateTime? cylinderStartedAt;
  final ActiveCylinderConfiguration? currentConfiguration;
  final VoidCallback? onEditSetup;
  final ValueListenable<LpgCalculationResult?>? calculationResultListenable;
  final Future<void> Function()? onRefill;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late PageController _pageController;
  bool _isRefilling = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    widget.calculationResultListenable?.addListener(_calculationChanged);
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.calculationResultListenable !=
        widget.calculationResultListenable) {
      oldWidget.calculationResultListenable?.removeListener(
        _calculationChanged,
      );
      widget.calculationResultListenable?.addListener(_calculationChanged);
    }
  }

  void _calculationChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _refill() async {
    if (_isRefilling || widget.onRefill == null) {
      return;
    }

    setState(() {
      _isRefilling = true;
    });
    try {
      await widget.onRefill!();
    } finally {
      if (mounted) {
        setState(() {
          _isRefilling = false;
        });
      }
    }
  }

  @override
  void dispose() {
    widget.calculationResultListenable?.removeListener(_calculationChanged);
    _pageController.dispose();
    super.dispose();
  }

  String _formatCylinderSizeLabel(double cylinderSizeKg) {
    final formatted = cylinderSizeKg % 1 == 0
        ? cylinderSizeKg.toInt().toString()
        : cylinderSizeKg.toString();
    return '$formatted kg';
  }

  String _getWarningText(double percentage) {
    if (percentage <= 5.0) return 'Critical';
    if (percentage <= 15.0) return 'Low';
    if (percentage <= 25.0) return 'Getting low';

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        const {};
    final selectedCylinderSizeKg =
        (arguments['selectedCylinderSizeKg'] as num?)?.toDouble() ??
        widget.initialCylinderSizeKg ??
        0.0;
    final calculationResult =
        widget.calculationResultListenable?.value ??
        widget.initialCalculationResult ??
        arguments['calculationResult'] as LpgCalculationResult?;

    if (calculationResult == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('LP Gauge')),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 48,
                    color: Color(0xFF0B2347),
                  ),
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

    final selectedCylinderLabel = _formatCylinderSizeLabel(
      selectedCylinderSizeKg,
    );
    final dailyUsageMinutes = calculationResult.totalDailyUsageMinutes;
    final remainingMinutes = calculationResult.remainingMinutes;
    final remainingPercentage = calculationResult.remainingPercentage;
    final warningText = _getWarningText(remainingPercentage);

    final remainingDays = dailyUsageMinutes > 0
        ? remainingMinutes / dailyUsageMinutes
        : 0.0;
    final remainingDaysText = remainingDays < 1 && remainingDays > 0
        ? 'Less than 1 day left'
        : 'Approximately ${remainingDays.round()} days left';
    final remainingCookingTimeText = formatEstimatedCookingTimeRemaining(
      calculationResult,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('LP Gauge')),
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          children: [
            // Page 1: Gas Level Display
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          const cylinderAspectRatio = 1.42;

                          final widthFromScreen = constraints.maxWidth * 0.60;

                          final widthFromHeight =
                              (constraints.maxHeight * 0.88) /
                              cylinderAspectRatio;

                          final responsiveWidth =
                              widthFromScreen < widthFromHeight
                              ? widthFromScreen
                              : widthFromHeight;

                          final cylinderWidth = responsiveWidth
                              .clamp(80.0, 260.0)
                              .toDouble();

                          final cylinderHeight =
                              cylinderWidth * cylinderAspectRatio;

                          return Center(
                            child: Transform.scale(
                              scale: 1.27,
                              alignment: Alignment.topCenter,
                              child: LpgCustomCylinder(
                                fillPercentage: remainingPercentage,
                                width: cylinderWidth,
                                height: cylinderHeight,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      '${remainingPercentage.toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      remainingDaysText,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3D485E),
                      ),
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton(
                      key: const ValueKey('dashboard-refill-button'),
                      onPressed: _isRefilling || widget.onRefill == null
                          ? null
                          : _refill,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0B2347),
                        foregroundColor: const Color(0xFFFFFFFF),
                        minimumSize: const Size(144, 48),
                      ),
                      child: _isRefilling
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFFFFFFF),
                              ),
                            )
                          : const Text('Refill'),
                    ),

                    if (warningText.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        warningText,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: remainingPercentage <= 5.0
                              ? const Color(0xFFDC2626)
                              : remainingPercentage <= 15.0
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFFEEC033),
                        ),
                      ),
                    ],

                    const SizedBox(height: 40),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 48),

                        // Page 1 — active
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).colorScheme.primary,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Page 2 — inactive
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.transparent,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Navigate to Page 2
                        IconButton(
                          key: const ValueKey('dashboard-next-page'),
                          onPressed: () {
                            _pageController.animateToPage(
                              1,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                          icon: Icon(
                            Icons.chevron_right,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          tooltip: 'Usage details',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Page 2: Usage Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Usage details',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 28),

                    // Gas remaining
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F5F7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Gas remaining',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: const Color(0xFF7B8493)),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${remainingPercentage.toStringAsFixed(0)}%',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontSize: 24),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Cylinder size
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F5F7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Cylinder size',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: const Color(0xFF7B8493)),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              selectedCylinderLabel,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontSize: 24),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Cooking time remaining
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F5F7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Estimated cooking time remaining',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: const Color(0xFF7B8493)),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              remainingCookingTimeText,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontSize: 22),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Daily usage
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F5F7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Daily usage',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: const Color(0xFF7B8493)),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${formatDailyUsageDuration(dailyUsageMinutes)}/day',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontSize: 24),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    TextButton(
                      onPressed: widget.onEditSetup,
                      child: const Text('Edit setup'),
                    ),

                    const SizedBox(height: 8),

                    TextButton.icon(
                      key: const ValueKey('dashboard-tips-button'),
                      onPressed: () {
                        Navigator.pushNamed(context, '/tips');
                      },
                      icon: const Icon(Icons.lightbulb_outline),
                      label: const Text('Tips'),
                    ),

                    const SizedBox(height: 8),

                    TextButton.icon(
                      key: const ValueKey('dashboard-feedback-button'),
                      onPressed: () {
                        _openFeedbackEmail(context);
                      },
                      icon: const Icon(Icons.feedback_outlined),
                      label: const Text('Send feedback'),
                    ),

                    const SizedBox(height: 28),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Navigate to Page 1
                        IconButton(
                          key: const ValueKey('dashboard-previous-page'),
                          onPressed: () {
                            _pageController.animateToPage(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                          icon: Icon(
                            Icons.chevron_left,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          tooltip: 'Gas status',
                        ),

                        const SizedBox(width: 8),

                        // Page 1 — inactive
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.transparent,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Page 2 — active
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).colorScheme.primary,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(width: 48),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
