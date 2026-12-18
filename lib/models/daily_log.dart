class DailyLog {
  final DateTime date;
  //final int numHabit;
  final List<String> completedHabitID;
  //final List<bool> habitHistory;
  bool achieved;

  DailyLog({
    required this.date,
    //required this.numHabit,
    List<String>? completedHabitID,
    List<bool>? habitHistory,
    this.achieved = false,
  }) : completedHabitID = completedHabitID ?? [];

  // Convert DailyLog object into JSON Map
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      //'numHabit': numHabit,
      'completedHabitID': completedHabitID,
      //'habitHistory': habitHistory,
      'achieved': achieved,
    };
  }

  // Convert JSON Map into DailyLog object
  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      date: DateTime.parse(json['date']),
      //numHabit: json['numHabit'],
      completedHabitID: json['completedHabitID'] != null
      ? List<String>.from(json['completedHabitID'])
      : [],
      achieved: json['achieved'] ?? false,
    );
  }
}