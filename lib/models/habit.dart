import 'package:flutter/material.dart';

class Habit {
  final String name;
  final IconData icon;
  final Color color;
  final List<TimeOfDay>? reminder;
  bool completed;

  Habit({
    required this.name,
    required this.icon,
    required this.color,
    this.reminder,
    this.completed = false,
  });

  // Map icon names to Flutter's built-in icons
  static const Map<String, IconData> _iconMap = {
    'water_drop': Icons.water_drop,
    'bedtime': Icons.bedtime,
    'fitness_center': Icons.fitness_center,
    'no_food': Icons.no_food,
  };

  // Convert Habit object into JSON Map
  Map<String, dynamic> toJson() {
    final iconName = _iconMap.entries
        .firstWhere((entry) => entry.value == icon)
        .key;

    return {
      'name': name,
      'icon': iconName,
      'color': color.toARGB32(),
      'reminder': reminder?.map((time) => {
        'hour': time.hour,
        'minute': time.minute,
      }).toList(),
      'completed': completed,
    };
  }

  // Convert JSON Map into Habit object
  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      name: json['name'],
      icon: _iconMap[json['icon']] ?? Icons.help_outline,
      color: Color(json['color']),
      reminder: json['reminder'] == null
          ? null
          : (json['reminder'] as List).map((time) {
              return TimeOfDay(
                hour: time['hour'],
                minute: time['minute'],
              );
            }).toList(),
      completed: json['completed'],
    );
  }
}