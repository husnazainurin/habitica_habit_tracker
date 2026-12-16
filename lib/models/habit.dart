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
}