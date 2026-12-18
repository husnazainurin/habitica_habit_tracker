import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/screens/goal_add_edit_screen.dart';
import 'package:habitica_habit_tracker/screens/dashboard_screen.dart';
import 'package:habitica_habit_tracker/screens/home.dart';
import 'package:habitica_habit_tracker/screens/profile_screen.dart';
import 'package:habitica_habit_tracker/shell_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('logs');
  await prefs.remove('habits');

  runApp(const Habitica());
}

class Habitica extends StatefulWidget {
  const Habitica({super.key});

  @override
  State<Habitica> createState() => _HabiticaState();
}

class _HabiticaState extends State<Habitica> {
  ThemeMode _themeMode = ThemeMode.light;

  void _setDarkMode(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  static const _textTheme = TextTheme(
    // HEADINGS
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
    headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
    headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),

    // TITLES
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),

    // BODY TEXT
    bodyLarge: TextStyle(fontSize: 16),
    bodyMedium: TextStyle(fontSize: 14),
    bodySmall: TextStyle(fontSize: 11, color: Colors.grey),
  );

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = _themeMode == ThemeMode.dark;

    return MaterialApp(
      title: 'Habitica Habit Tracker',
      themeMode: _themeMode,
      theme: ThemeData(
        fontFamily: 'Segoe UI',
        colorScheme: const ColorScheme.light(
          surface: Color(0xFFfaf2f3),
          onSurface: Color(0xFF4A3028),
          primary: Color(0xFF426B8F), // Primary colour
          onPrimary: Colors.white, // Text/icons on primary
          onPrimaryContainer: Color(0xFF6D2932),
          secondary: Color.fromARGB(255, 244, 194, 178), // Secondary colour // Cards and surfaces
          onSecondary: Colors.white, // Text/icons on secondary
          onSecondaryContainer: Color.fromARGB(255, 255, 245, 233),
          error: Colors.red, // Error colour
        ),
        textTheme: _textTheme,
      ),
      darkTheme: ThemeData(
        fontFamily: 'Segoe UI',
        colorScheme: const ColorScheme.dark(
          surface: Color.fromARGB(255, 39, 30, 32),
          onSurface: Color.fromARGB(255, 207, 197, 198),
          primary: Color.fromARGB(255, 172, 207, 235),
          onPrimary: Color(0xFF3A0D14),
          primaryContainer: Color.fromARGB(255, 172, 207, 235),
          onPrimaryContainer: Color.fromARGB(255, 241, 183, 193),
          secondary: Color.fromARGB(255, 82, 72, 59),
          onSecondary: Color(0xFF2B2218),
          onSecondaryContainer: Color(0xFFF2E6D8),
          error: Colors.redAccent,
        ),
        textTheme: _textTheme,
      ),

      home: ShellScreen(isDarkMode: isDarkMode, onThemeChanged: _setDarkMode),
      routes: {
        '/profile': (context) =>
            ProfileScreen(isDarkMode: isDarkMode, onThemeChanged: _setDarkMode),
        '/add_edit': (context) => const GoalAddEditScreen(),
        '/detail': (context) => const DashboardScreen(),
      },
    );
  }
}
