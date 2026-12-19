import '../models/daily_log.dart';
import '../data/habits.dart';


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