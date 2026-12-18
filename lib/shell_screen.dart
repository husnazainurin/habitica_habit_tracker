import 'package:habitica_habit_tracker/screens/home.dart';
import 'package:habitica_habit_tracker/screens/dashboard_screen.dart';
import 'package:habitica_habit_tracker/screens/profile_screen.dart';
import 'package:habitica_habit_tracker/screens/goal_add_edit_screen.dart';
import 'package:flutter/material.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<ShellScreen> createState() => ShellScreenState();
}

class ShellScreenState extends State<ShellScreen> {
  int _tab = 0;
  final _homeKey = GlobalKey<HomeScreenState>();
  final _dashboardKey = GlobalKey<DashboardScreenState>();
  final _editKey = GlobalKey<GoalAddEditScreenState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(key: _homeKey),
          GoalAddEditScreen(key: _editKey),
          DashboardScreen(key: _dashboardKey),
          ProfileScreen(
            isDarkMode: widget.isDarkMode,
            onThemeChanged: widget.onThemeChanged,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          setState(() => _tab = i);
          if (i == 0) {
            _homeKey.currentState?.refresh();
          }
          if (i == 1) {
            _editKey.currentState?.refresh();
          }
          if (i == 2) {
            _dashboardKey.currentState?.refresh();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_outlined),
            selectedIcon: Icon(Icons.edit),
            label: 'Add/Edit',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
