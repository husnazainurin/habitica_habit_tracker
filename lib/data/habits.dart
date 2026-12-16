import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/habit.dart';

final List<Habit> sampleHabits = [
  Habit(
    name: 'Water',
    icon: Icons.water_drop_rounded,
    color: Colors.blue,
    reminder: [TimeOfDay(hour: 8, minute: 0), TimeOfDay(hour: 10, minute: 0)],
  ),
  Habit(
    name: 'Sleep Early',
    icon: Icons.bed_rounded,
    color: Colors.deepPurple,
    reminder: [TimeOfDay(hour: 22, minute: 0)],
  ),
  Habit(
    name: 'Exercise',
    icon: Icons.fitness_center_rounded,
    color: Colors.orange,
    reminder: [TimeOfDay(hour: 17, minute: 0)],
  ),
  Habit(name: 'No Sugar', icon: Icons.no_food_rounded, color: Colors.green),
];
