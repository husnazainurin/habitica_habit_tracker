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

  // Convert DailyLog object into JSON Map
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'numHabit': numHabit,
      'habitHistory': habitHistory,
      'achieved': achieved,
    };
  }

  // Convert JSON Map into DailyLog object
  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      date: DateTime.parse(json['date']),
      numHabit: json['numHabit'],
      habitHistory: List<bool>.from(json['habitHistory']),
      achieved: json['achieved'],
    );
  }
}