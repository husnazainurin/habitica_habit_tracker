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

  factory DailyLog.fromJson(Map<String, dynamic> j) => DailyLog(
    date : DateTime.parse(j['date']),
    waterGlasses: j['waterGlasses'],
    sleepHours: (j['sleepHours'] as num).toDouble(),
    isNoSugar: j['isNoSugar'],
    didExercise: j['didExercise'],
    achieve: j['achieve'],
  );
}
