import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/setup': (context) => const SetupScreen(),
        '/cooking-periods': (context) => const CookingPeriodSelectionScreen(),
        '/cooking-activities': (context) => const CookingActivitySelectionScreen(),
        '/dashboard': (context) => const DashboardScreen(),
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
                onPressed: canContinue ? () {} : null,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: const Center(
        child: Text('Dashboard placeholder'),
      ),
    );
  }
}
