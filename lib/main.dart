import 'package:flutter/material.dart';
//import 'package:habitica_habit_tracker/screens/goal_add_edit_screen.dart';
import 'package:habitica_habit_tracker/screens/dashboard_screen.dart';
//import 'package:habitica_habit_tracker/screens/home.dart';
import 'package:habitica_habit_tracker/screens/profile_screen.dart';
//import 'package:habitica_habit_tracker/shell_screen.dart';

void main() {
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
          onSurface: Color.fromARGB(255, 57, 23, 28),
          primary: Color(0xFF561C24), // Primary colour
          onPrimary: Colors.white, // Text/icons on primary
          onPrimaryContainer: Color(0xFF6D2932),
          secondary: Color(0xFFC7B7A3), // Secondary colour // Cards and surfaces
          onSecondary: Colors.white, // Text/icons on secondary
          onSecondaryContainer: Color.fromARGB(255, 255, 245, 233),
          error: Colors.red, // Error colour
        ),
        textTheme: _textTheme,
      ),
      darkTheme: ThemeData(
        fontFamily: 'Segoe UI',
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF1A1113),
          onSurface: Color(0xFFF5E6E8),
          primary: Color(0xFFD98A95),
          onPrimary: Color(0xFF3A0D14),
          primaryContainer: Color(0xFF561C24),
          onPrimaryContainer: Color(0xFFFFD9DF),
          secondary: Color(0xFFC7B7A3),
          onSecondary: Color(0xFF2B2218),
          onSecondaryContainer: Color(0xFFF2E6D8),
          error: Colors.redAccent,
        ),
        textTheme: _textTheme,
      ),
      home: const DashboardScreen(),
      //home: ShellScreen(
       // isDarkMode: isDarkMode,
        //onThemeChanged: _setDarkMode,
      //),
      routes: {
        '/profile': (context) => ProfileScreen(
              isDarkMode: isDarkMode,
              onThemeChanged: _setDarkMode,
            ),
        //'/add_edit': (context) => const GoalAddEditScreen(),
        '/detail': (context) => const DashboardScreen(),
      },
    );
  }
}