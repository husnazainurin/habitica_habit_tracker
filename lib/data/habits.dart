import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/habit.dart';

final List<Habit> sampleHabits = [
  Habit(
    id: 'sample_water',
    name: 'Drink Water',
    icon: Icons.water_drop_rounded,
    color: const Color(0xFF3F7BFF),
    quantity: 8,
    count: 8,
    completed: true,
  ),
  Habit(
    id: 'sample_read',
    name: 'Read Book',
    icon: Icons.menu_book_rounded,
    color: const Color(0xFF43A047),
    quantity: 1,
    count: 1,
    completed: true,
  ),
  Habit(
    id: 'sample_workout',
    name: 'Workout',
    icon: Icons.fitness_center_rounded,
    color: const Color(0xFFFF7043),
    quantity: 1,
    count: 0,
    completed: false,
  ),
];