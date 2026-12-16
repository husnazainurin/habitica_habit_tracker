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

  // Convert Dart Goal object into JSON
  Map<String, dynamic> toJson() => {
        'waterTarget': waterTarget,
        'sleepTarget': sleepTarget,
        'exerciseDay': exerciseDay,
        'cheatDay': cheatDay,
      };

  // Convert JSON back into Dart Goal object
  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        waterTarget: (json['waterTarget'] as num).toInt(),
        sleepTarget: (json['sleepTarget'] as num).toDouble(),
        exerciseDay: List<int>.from(
          (json['exerciseDay'] as List).map((day) => (day as num).toInt()),
        ),
        cheatDay: List<int>.from(
          (json['cheatDay'] as List).map((day) => (day as num).toInt()),
        ),
      );
}
