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

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup'),
      ),
      body: const Center(
        child: Text('Setup placeholder'),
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
