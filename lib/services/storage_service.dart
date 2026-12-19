import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../models/daily_log.dart';
import '../models/profile_update.dart';

import 'package:habitica_habit_tracker/data/daily_logs.dart';
import 'package:habitica_habit_tracker/data/habits.dart';

class LocalStorage {
  static const _keyHabit = 'habits';
  static const _keyLog = 'logs';
  static const _keyProfile = 'profile';

  //Seed sample data if storage is empty
  Future<void> seedSampleDataIfEmpty() async {
    final existingHabits = await loadHabit();
    final existingLogs = await loadLog();
    if (existingHabits.isNotEmpty || existingLogs.isNotEmpty) return;

    await saveHabit(sampleHabits);
    await saveLog(buildSampleLogs());
  }

  // Habits
  Future<List<Habit>> loadHabit() async {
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

  Future<void> saveHabit(List<Habit> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyHabit,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }

  // Daily Logs
  Future<List<DailyLog>> loadLog() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLog);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .map((j) => DailyLog.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveLog(List<DailyLog> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyLog,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }

  Future<ProfileUpdate> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyProfile);
    if (raw == null || raw.isEmpty) return const ProfileUpdate();

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return ProfileUpdate.fromJson(decoded);
    } catch (_) {
      return const ProfileUpdate();
    }
  }

  Future<void> saveProfile(ProfileUpdate items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProfile, jsonEncode(items.toJson()));
  }
}
