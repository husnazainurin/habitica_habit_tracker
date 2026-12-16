import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_log.dart';
import '../models/goal.dart';

class ItemStorage {
  static const _key = 'items';

  Future<List<DailyLog>> loadLog() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];

    return (jsonDecode(raw) as List)
        .map((j) => DailyLog.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<Goal>> loadGoal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];

    return (jsonDecode(raw) as List)
        .map((j) => Goal.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveLog(List<DailyLog> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }

  Future<void> saveGoal(List<Goal> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }
}
