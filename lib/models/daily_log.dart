class DailyLog {
  final DateTime date;
  final int numHabit;
  final List<bool> habitHistory;
  bool achieved;

  DailyLog({
    required this.date,
    required this.numHabit,
    List<bool>? habitHistory,
    this.achieved = false,
  }) : habitHistory = habitHistory ?? List.filled(numHabit, false);
}