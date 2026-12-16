class Goal {
  final int waterTarget;
  final double sleepTarget;
  final List<int> exerciseDay;
  final List<int> cheatDay;

  const Goal({
    required this.waterTarget,
    required this.sleepTarget,
    required this.exerciseDay,
    required this.cheatDay,
  });

  Map<String, dynamic> toJson() => {
    'waterTarget': waterTarget,
    'sleepTarget': sleepTarget,
    'exerciseDay': exerciseDay,
    'cheatDay': cheatDay,
  };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
    waterTarget: j['waterTarget'],
    sleepTarget: j['sleepTarget'],
    cheatDay: j['cheatDay'],
    exerciseDay: j['exerciseDay'],
  );
}
