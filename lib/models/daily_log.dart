class DailyLog {
  final DateTime date;
  final List<String> completedHabitID;
  bool achieved;

  DailyLog({
    required this.date,
    List<String>? completedHabitID,
    List<bool>? habitHistory,
    this.achieved = false,
  }) : completedHabitID = completedHabitID ?? [];

  // Convert DailyLog object into JSON Map
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'completedHabitID': completedHabitID,
      'achieved': achieved,
    };
  }

  // Convert JSON Map into DailyLog object
  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      date: DateTime.parse(json['date']),
      completedHabitID: json['completedHabitID'] != null
      ? List<String>.from(json['completedHabitID'])
      : [],
      achieved: json['achieved'] ?? false,
    );
  }
}