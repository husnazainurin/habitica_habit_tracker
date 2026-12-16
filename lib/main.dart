import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:habitica_habit_tracker/screens/goal_add_edit_screen.dart';
import 'package:habitica_habit_tracker/screens/dashboard_screen.dart';
import 'package:habitica_habit_tracker/screens/home.dart';
import 'package:habitica_habit_tracker/screens/profile_screen.dart';
import 'package:habitica_habit_tracker/shell_screen.dart';
import 'package:habitica_habit_tracker/services/app_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appProvider = AppProvider();
  await appProvider.loadData();

  runApp(
    ChangeNotifierProvider.value(
      value: appProvider,
      child: const Habitica(),
    ),
  );
}

class Habitica extends StatelessWidget {
  const Habitica({super.key});

  static const _textTheme = TextTheme(
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
    headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
    headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 16),
    bodyMedium: TextStyle(fontSize: 14),
    bodySmall: TextStyle(fontSize: 11, color: Colors.grey),
  );

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, child) {
        return MaterialApp(
          title: 'Habitica Habit Tracker',
          themeMode: app.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            fontFamily: 'Segoe UI',
            colorScheme: const ColorScheme.light(
              surface: Color(0xFFFAF2F3),
              onSurface: Color.fromARGB(255, 57, 23, 28),
              primary: Color(0xFF561C24),
              onPrimary: Colors.white,
              onPrimaryContainer: Color(0xFF6D2932),
              secondary: Color(0xFFC7B7A3),
              onSecondary: Colors.white,
              onSecondaryContainer: Color.fromARGB(255, 255, 245, 233),
              error: Colors.red,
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
          home: ShellScreen(
            isDarkMode: app.isDarkMode,
            onThemeChanged: app.updateDarkMode,
          ),
          routes: {
            '/profile': (context) => ProfileScreen(
                  isDarkMode: app.isDarkMode,
                  onThemeChanged: app.updateDarkMode,
                ),
            '/home': (context) => const HomeScreen(),
            '/add_edit': (context) => const GoalAddEditScreen(),
            '/detail': (context) => const DashboardScreen(),
          },
        );
      },
    );
  }
}
