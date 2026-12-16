import 'package:flutter/material.dart';

class Habit {
  final String name;
  final Icon icon;
  final String color;
  final String? reminder;
  bool completed = false;

  Habit({
    required this.name,
    required this.icon,
    required this.color,
    required this.reminder,
    required this.completed,
  });
}
