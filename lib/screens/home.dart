import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/data/habits.dart';
import 'package:habitica_habit_tracker/data/daily_logs.dart';
import 'package:habitica_habit_tracker/models/habit.dart';
import 'package:habitica_habit_tracker/models/daily_log.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreen();
}

class _StreakHero extends StatelessWidget {
  final int streakCount;
  const _StreakHero(this.streakCount);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.local_fire_department_sharp,
            color: Theme.of(context).colorScheme.onSurface,
            size: 52,
          ),
          Text(
            '$streakCount',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 40,
            ),
          ),
          Text(
            'Current Streak',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              streakCount == 0
                  ? 'Start accomplishing now to create your momentum!'
                  : 'Keep it up!',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _HomeScreen extends State<HomeScreen> {
  late List<Habit> _habits;
  late List<DailyLog> _dailyLogs;

  @override
  void initState() {
    super.initState();

    _habits = List.of(sampleHabits);
    _dailyLogs = List.of(sampleLogs);
  }

  @override
  Widget build(BuildContext context) {
    int streakCounter = 0;
    for (final log in _dailyLogs) {
      if (log.achieved) {
        streakCounter++;
      } else {
        break;
      }
    }

    final shown = _dailyLogs.take(7).toList();

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Widget
              _StreakHero(streakCounter),

              ListView.separated(
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: shown.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      child: Text(DateFormat('E').format(shown[index].date)),
                    ),
                    tileColor: Colors.white,
                    title: Text(
                      DateFormat('EEEE, dd MMM').format(shown[index].date),
                    ),
                    subtitle: const Text('Daily progress'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
