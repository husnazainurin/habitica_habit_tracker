import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../models/daily_log.dart';

final List<Habit> sampleHabits = [
  Habit(
    id: 'sample_water',
    name: 'Drink Water',
    icon: Icons.water_drop_rounded,
    color: const Color(0xFF3F7BFF),
    quantity: 8,
    count: 8,
    completed: true,
  ),
  Habit(
    id: 'sample_read',
    name: 'Read Book',
    icon: Icons.menu_book_rounded,
    color: const Color(0xFF43A047),
    quantity: 1,
    count: 1,
    completed: true,
  ),
  Habit(
    id: 'sample_workout',
    name: 'Workout',
    icon: Icons.fitness_center_rounded,
    color: const Color(0xFFFF7043),
    quantity: 1,
    count: 0,
    completed: false,
  ),
];

List<DailyLog> buildSampleLogs() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final logs = <DailyLog>[];

  // Ordered newest-first (daysAgo = 0 is today) so HomeScreen streak & .take(7) work accurately
  for (int daysAgo = 0; daysAgo <= 20; daysAgo++) {
    final date = today.subtract(Duration(days: daysAgo));
    final completedIds = <String>[];

    if (daysAgo == 0) {
      // Matches sampleHabits' completed states for today
      completedIds.addAll(
        sampleHabits.where((h) => h.completed).map((h) => h.id),
      );
    } else {
      // Past 4 days have all habits completed -> 4-day overall streak on HomeScreen
      if (daysAgo <= 4 || daysAgo % 2 == 0) completedIds.add('sample_water');
      if (daysAgo <= 4 || daysAgo % 3 != 0) completedIds.add('sample_read');
      if (daysAgo <= 4 || daysAgo % 4 == 0) completedIds.add('sample_workout');
    }

    if (completedIds.isNotEmpty) {
      logs.add(
        DailyLog(
          date: date,
          completedHabitID: completedIds,
          achieved: completedIds.length == sampleHabits.length,
        ),
      );
    }
  }

  return logs;
}