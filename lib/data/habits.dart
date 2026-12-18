import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/habit.dart';

final List<Habit> sampleHabits = [
  Habit(
    name: 'Water',
    icon: Icons.water_drop_rounded,
    color: Colors.blue,
  ),
  Habit(
    name: 'Sleep Early',
    icon: Icons.bed_rounded,
    color: Colors.deepPurple,
  ),
  Habit(
    name: 'Exercise',
    icon: Icons.fitness_center_rounded,
    color: Colors.orange,
  ),
  Habit(name: 'No Sugar', icon: Icons.no_food_rounded, color: Colors.green),
];
