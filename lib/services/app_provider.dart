// import 'package:flutter/foundation.dart';

// import '../models/daily_log.dart';
// import '../models/goal.dart';
// import 'storage_service.dart';

// class AppProvider extends ChangeNotifier {
//   final ItemStorage _storage;

//   AppProvider({ItemStorage? storage}) : _storage = storage ?? ItemStorage();

//   List<DailyLog> _dailyLogs = [];
//   Goal _goal = const Goal(
//     waterTarget: 0,
//     sleepTarget: 0,
//     exerciseDay: [],
//     cheatDay: [],
//   );
//   bool _isDarkMode = false;
//   bool _isLoading = true;

//   List<DailyLog> get dailyLogs => List.unmodifiable(_dailyLogs);
//   Goal get goal => _goal;
//   bool get isDarkMode => _isDarkMode;
//   bool get isLoading => _isLoading;

//   Future<void> loadData() async {
//     _isLoading = true;
//     notifyListeners();

//     try {
//       // Load independently so one corrupt/missing value does not prevent
//       // the other saved settings from loading.
//       try {
//         _dailyLogs = await _storage.loadLogs();
//       } catch (error) {
//         debugPrint('Could not load daily logs: $error');
//       }

//       try {
//         final savedGoal = await _storage.loadGoal();
//         if (savedGoal != null) _goal = savedGoal;
//       } catch (error) {
//         debugPrint('Could not load goal: $error');
//       }

//       try {
//         _isDarkMode = await _storage.loadDarkMode();
//       } catch (error) {
//         debugPrint('Could not load dark mode preference: $error');
//       }
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }

//   Future<void> updateLogs(List<DailyLog> logs) async {
//     _dailyLogs = List<DailyLog>.of(logs)
//       ..sort((a, b) => a.date.compareTo(b.date));
//     notifyListeners();
//     await _storage.saveLogs(_dailyLogs);
//   }

//   Future<void> addLog(DailyLog log) async {
//     final date = DateTime(log.date.year, log.date.month, log.date.day);

//     _dailyLogs.removeWhere((item) =>
//         item.date.year == date.year &&
//         item.date.month == date.month &&
//         item.date.day == date.day);

//     _dailyLogs.add(log);
//     _dailyLogs.sort((a, b) => a.date.compareTo(b.date));

//     notifyListeners();
//     await _storage.saveLogs(_dailyLogs);
//   }

//   Future<void> updateGoal(Goal newGoal) async {
//     _goal = newGoal;
//     notifyListeners();
//     await _storage.saveGoal(newGoal);
//   }

//   Future<void> toggleDarkMode() => updateDarkMode(!_isDarkMode);

//   Future<void> updateDarkMode(bool value) async {
//     if (_isDarkMode == value) return;

//     _isDarkMode = value;
//     notifyListeners();
//     await _storage.saveDarkMode(value);
//   }
// }
