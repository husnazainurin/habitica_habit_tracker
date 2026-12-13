import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/screens/daily_checklist_screen.dart';
import 'package:habitica_habit_tracker/screens/goal_add_edit_screen.dart';
import 'package:habitica_habit_tracker/screens/dashboard_screen.dart';
import 'package:habitica_habit_tracker/screens/home.dart';
import 'package:habitica_habit_tracker/screens/profile_screen.dart';
import 'package:habitica_habit_tracker/shell_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = _themeMode == ThemeMode.dark;

    return MaterialApp(
      title: 'Habitica Habit Tracker',
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      home: ShellScreen(
        isDarkMode: isDarkMode,
        onThemeChanged: _setDarkMode,
      ),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => ProfileScreen(
              isDarkMode: isDarkMode,
              onThemeChanged: _setDarkMode,
            ),
        '/daily_checklist': (context) => const DailyChecklistScreen(),
        '/add_edit': (context) => const GoalAddEditScreen(),
        '/detail': (context) => const DashboardScreen(),
      },
    );
  }
}