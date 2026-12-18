import 'package:flutter/material.dart';

class Habit {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  int quantity;
  int count;
  final List<TimeOfDay>? reminder;
  bool completed;

  Habit({
    String? id,
    required this.name,
    required this.icon,
    required this.color,
    this.quantity = 1,
    this.count = 0,
    this.reminder,
    this.completed = false,
  }): id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  // Map icon names to Flutter's built-in icons
  static const Map<String, IconData> _iconMap = {
    'water_drop': Icons.water_drop_rounded,
    'bedtime': Icons.bed_rounded,
    'fitness_center': Icons.fitness_center_rounded,
    'no_food': Icons.no_food_rounded,
    'eco': Icons.eco_rounded,
    'local_cafe': Icons.local_cafe_rounded,
    'nightlight': Icons.nightlight_round,
    'menu_book': Icons.menu_book_rounded,
    'star': Icons.star_rounded,
    'directions_run': Icons.directions_run_rounded,
  };

  // Convert Habit object into JSON Map
  Map<String, dynamic> toJson() {
    final matchedEntry = _iconMap.entries
        .cast<MapEntry<String, IconData>?>()
        .firstWhere(
          (entry) => entry?.value.codePoint == icon.codePoint,
          orElse: () => null,
        );

    return {
      'id': id,
      'name': name,
      'icon': matchedEntry?.key ?? 'water_drop',
      'color': color.toARGB32(),
      'quantity': quantity,
      'count': count,
      'reminder': reminder
          ?.map((time) => {'hour': time.hour, 'minute': time.minute})
          .toList(),
      'completed': completed,
    };
  }

  // Convert JSON Map into Habit object
  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String?,
      name: json['name'],
      icon: _iconMap[json['icon']] ?? Icons.help_outline,
      color: Color(json['color']),
      quantity: json['quantity'] as int? ?? 1,
      count: json['count'] as int? ?? 0,
      reminder: json['reminder'] == null
          ? null
          : (json['reminder'] as List).map((time) {
              return TimeOfDay(hour: time['hour'], minute: time['minute']);
            }).toList(),
      completed: json['completed'],
    );
  }
}
