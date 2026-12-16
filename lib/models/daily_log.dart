enum Timerange { week, month, year }

class DailyLog {
  final DateTime date;
  final int waterGlasses;
  final double sleepHours;
  final bool isNoSugar;
  final bool didExercise;
  final bool achieve;

  const DailyLog({
    required this.date,
    required this.waterGlasses,
    required this.sleepHours,
    required this.isNoSugar,
    required this.didExercise,
    required this.achieve,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'waterGlasses': waterGlasses,
        'sleepHours': sleepHours,
        'isNoSugar': isNoSugar,
        'didExercise': didExercise,
        'achieve': achieve,
      };

  factory DailyLog.fromJson(Map<String, dynamic> json) => DailyLog(
        date: DateTime.parse(json['date'] as String),
        waterGlasses: (json['waterGlasses'] as num).toInt(),
        sleepHours: (json['sleepHours'] as num).toDouble(),
        isNoSugar: json['isNoSugar'] as bool,
        didExercise: json['didExercise'] as bool,
        achieve: json['achieve'] as bool,
      );
}
