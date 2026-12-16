// import 'dart:convert';

// import 'package:shared_preferences/shared_preferences.dart';

// import '../models/daily_log.dart';
// import '../models/goal.dart';

// class ItemStorage {
//   static const String _logKey = 'daily-log';
//   static const String _goalKey = 'goal';
//   static const String _darkModeKey = 'isDarkMode';

//   Future<List<DailyLog>> loadLogs() async {
//     final prefs = await SharedPreferences.getInstance();
//     final raw = prefs.getString(_logKey);

//     if (raw == null || raw.isEmpty) return [];

//     final decoded = jsonDecode(raw);
//     if (decoded is! List) {
//       throw const FormatException('Saved daily logs must be a JSON list.');
//     }

//     return decoded.map((item) {
//       if (item is! Map) {
//         throw const FormatException('A saved daily log is not a JSON object.');
//       }
//       return DailyLog.fromJson(Map<String, dynamic>.from(item));
//     }).toList();
//   }

//   Future<void> saveLogs(List<DailyLog> dailyLogs) async {
//     final prefs = await SharedPreferences.getInstance();
//     final encoded = jsonEncode(dailyLogs.map((log) => log.toJson()).toList());
//     await prefs.setString(_logKey, encoded);
//   }

//   // null means that the user has not saved a goal yet.
//   Future<Goal?> loadGoal() async {
//     final prefs = await SharedPreferences.getInstance();
//     final raw = prefs.getString(_goalKey);

//     if (raw == null || raw.isEmpty) return null;

//     final decoded = jsonDecode(raw);
//     if (decoded is! Map) {
//       throw const FormatException('Saved goal must be a JSON object.');
//     }

//     return Goal.fromJson(Map<String, dynamic>.from(decoded));
//   }

//   Future<void> saveGoal(Goal goal) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_goalKey, jsonEncode(goal.toJson()));
//   }

//   Future<bool> loadDarkMode() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getBool(_darkModeKey) ?? false;
//   }

//   Future<void> saveDarkMode(bool isDarkMode) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(_darkModeKey, isDarkMode);
//   }

//   Future<void> clearAll() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_logKey);
//     await prefs.remove(_goalKey);
//     await prefs.remove(_darkModeKey);
//   }
// }
