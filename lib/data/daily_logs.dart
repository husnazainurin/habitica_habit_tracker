import 'package:habitica_habit_tracker/models/daily_log.dart';
import 'package:flutter/material.dart';



final List<DailyLog> sampleDailyLogs = [
  
  // Friday
  DailyLog(DateTime(2026, 11, 27), 3, 8.5, true, true, false),

  // Thursday 
  DailyLog(DateTime(2026, 11, 26), 7, 8.6, true, false, false),

  // Wednesday (Exercise Day)
  DailyLog(DateTime(2026, 11, 25), 8, 8.0, true, false, false),

  // Tuesday
  DailyLog(DateTime(2026, 11, 24), 7, 7.5, true, false, true),

  // Monday (Exercise Day)
  DailyLog(DateTime(2026, 11, 23), 7, 8.0, true, true, true),

  // Cheat Day (Sunday)
  DailyLog(DateTime(2026, 11, 22), 3, 10.5, false, false, true),

  // Saturday
  DailyLog(DateTime(2026, 11, 21), 3, 9.0, false, false, false),

  // Friday
  DailyLog(DateTime(2026, 11, 20), 3, 8.5, true, true, false),

  // Thursday 
  DailyLog(DateTime(2026, 11, 19), 7, 8.6, true, false, false),

  // Wednesday (Exercise Day)
  DailyLog(DateTime(2026, 11, 18), 8, 8.0, true, false, false),

  // Tuesday
  DailyLog(DateTime(2026, 11, 17), 7, 7.5, true, false, true),

  // Monday (Exercise Day)
  DailyLog(DateTime(2026, 11, 16), 7, 8.0, true, true, true),

  // Cheat Day (Sunday)
  DailyLog(DateTime(2026, 11, 15), 3, 10.5, false, false, true),

  // Saturday
  DailyLog(DateTime(2026, 11, 14), 3, 9.0, false, false, false),

  // Friday
  DailyLog(DateTime(2026, 11, 13), 3, 8.5, true, true, false),

  // Thursday 
  DailyLog(DateTime(2026, 11, 12), 7, 8.6, true, false, false),

  // Wednesday (Exercise Day)
  DailyLog(DateTime(2026, 11, 11), 8, 8.0, true, false, false),

  // Tuesday
  DailyLog(DateTime(2026, 11, 10), 7, 7.5, true, false, true),

  // Monday (Exercise Day)
  DailyLog(DateTime(2026, 11, 9), 7, 8.0, true, true, true),

  // Cheat Day (Sunday)
  DailyLog(DateTime(2026, 11, 8), 3, 10.5, false, false, true),

  // Saturday
  DailyLog(DateTime(2026, 11, 7), 3, 9.0, false, false, false),

  // Friday
  DailyLog(DateTime(2026, 11, 6), 3, 8.5, true, true, false),

  // Thursday 
  DailyLog(DateTime(2026, 11, 5), 7, 8.6, true, false, false),

  // Wednesday (Exercise Day)
  DailyLog(DateTime(2026, 11, 4), 8, 8.0, true, false, false),

  // Tuesday
  DailyLog(DateTime(2026, 11, 3), 7, 7.5, true, false, true),

  // Monday (Exercise Day)
  DailyLog(DateTime(2026, 11, 2), 7, 8.0, true, true, true),

  // Cheat Day (Sunday)
  DailyLog(DateTime(2026, 11, 1), 3, 10.5, false, false, true),

  // Saturday
  DailyLog(DateTime(2026, 10, 31), 3, 9.0, false, false, false),

  // Friday
  DailyLog(DateTime(2026, 10, 29), 3, 8.5, true, true, false),

  // Thursday 
  DailyLog(DateTime(2026, 10, 28), 7, 8.6, true, false, false),

  // Wednesday (Exercise Day)
  DailyLog(DateTime(2026, 10, 27), 8, 8.0, true, false, false),

  // Tuesday
  DailyLog(DateTime(2026, 10, 26), 7, 7.5, true, false, true),

  // Monday (Exercise Day)
  DailyLog(DateTime(2026, 10, 25), 7, 8.0, true, true, true),

  // Cheat Day (Sunday)
  DailyLog(DateTime(2026, 10, 24), 3, 10.5, false, false, true),

  // Saturday
  DailyLog(DateTime(2026, 10, 23), 3, 9.0, false, false, false),

  // Friday
  DailyLog(DateTime(2026, 10, 22), 3, 8.5, true, true, false),

  // Thursday 
  DailyLog(DateTime(2026, 10, 21), 7, 8.6, true, false, false),

  // Wednesday (Exercise Day)
  DailyLog(DateTime(2026, 10, 20), 8, 8.0, true, false, false),

  // Tuesday
  DailyLog(DateTime(2026, 10, 19), 7, 7.5, true, false, true),

  // Monday (Exercise Day)
  DailyLog(DateTime(2026, 10, 18), 7, 8.0, true, true, true),

  // Cheat Day (Sunday)
  DailyLog(DateTime(2026, 10, 17), 3, 10.5, false, false, true),

  // Saturday
  DailyLog(DateTime(2026, 10, 16), 3, 9.0, false, false, false),

  
];
