import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';

class LocalStorage {
  static const _keyHabit = 'habits';

  Future<List<Habit>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyHabit);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .map((j) => Habit.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<Habit> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyHabit,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }
}
